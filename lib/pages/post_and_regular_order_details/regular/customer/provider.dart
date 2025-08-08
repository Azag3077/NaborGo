import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../components/webview.dart';
import '../../../../core/extensions/list.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/orders.dart';
import '../../../../data/network/api_services/dispute.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../data/network/constants.dart';
import '../../../../routers/router.dart';
import '../../../../screens/home_screen/customer/notifier.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/toast.dart';
import '../../../order_details/regular/components/modals.dart';
import '../../../orders/customer/provider.dart';
import '../../../rate_vendor/page.dart';
import '../../../vendor_profile/components/bottom_sheet.dart';
import '../../providers.dart';
import 'abs_provider.dart';

final customerRegularOrderDetailsAsyncNotifierProvider =
    AsyncNotifierProviderFamily<
        CustomerRegularOrderNotifier,
        CustomerOrderDetails,
        RegularOrderProviderArg>(CustomerRegularOrderNotifier.new);

final customerDetailsChatHubProvider =
    StateNotifierProvider<ChatHubNotifier, void>((ref) {
  return ChatHubNotifier(ref, '$baseUrl$orderStatusNotifierHub');
});

class CustomerRegularOrderNotifier extends VendorRegularOrderNotifier<
    CustomerOrderDetails, RegularOrderProviderArg> {
  final _stateProvider = customerOrdersPageProvider;
  late final OrderDetailsPageNotifier _mainNotifier =
      ref.read(orderDetailsPageStateProvider(arg.orderId).notifier);

  RegularOrder? _order;
  bool? _wasCanceled;

  @override
  Future<CustomerOrderDetails> fetchData(RegularOrderProviderArg arg) async {
    final result = await OrdersController.getCustomerOrderDetails(
        arg.orderId, arg.fetchFull && !state.hasValue, false);

    _order = result.order ?? _order;
    return result.copyWith(order: _order);
  }

  void onPopInvokedWithResult(BuildContext context, bool didPop) {
    if (!didPop) pop(context, _wasCanceled);
  }

  Future<void> onCancelOrder(
    BuildContext context, [
    String? message,
    DateTime? statusDateChanged,
  ]) async {
    statusDateChanged ??= await _mainNotifier.cancelOrder(context, message);

    if (statusDateChanged == null) return;
    _wasCanceled = true;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      status: RegularOrderStatus.$Cancelled,
      cancelledByCurrentUser: true,
    );
    state = AsyncData(value);

    /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
    /// In 'Cancelled' tab, replace with the update orderDetails instead.
    for (var tab in OrderTab.values) {
      final provider = _stateProvider(tab);
      if (!ref.exists(provider)) continue;
      final notifier = ref.read(provider.notifier);

      if (tab.isAll || tab.isCancelled) {
        /// Update order in the 'All' and 'Cancelled' tab if exits.
        notifier.updateStatus(arg.orderId, value.status);
        notifier.updateStatusDateChanged(arg.orderId, statusDateChanged);
      } else {
        /// Remove order from every other possible tabs if exits.
        notifier.removeSingle(arg.orderId);
      }
    }
  }

  Future<void> onEditOrder(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 800),
        reverseDuration: const Duration(milliseconds: 400),
      ),
      isScrollControlled: true,
      builder: (_) => BookADateBottomSheet(
        data: (
          state.value!.startDate,
          state.value!.requestMessage,
          state.value!.fileUris,
        ),
        onConfirmOrder: (selectedDate, text, filePaths) =>
            _handleRequest(context, selectedDate, text, filePaths),
      ),
    );
  }

  Future<void> _handleRequest(
    BuildContext context,
    DateTime? scheduledDate,
    String? comment,
    List<String> filePaths,
  ) async {
    String? comment_;
    DateTime? scheduledDate_;
    List<String>? filePaths_;

    final v = state.value!;
    if (comment != v.requestMessage) comment_ = comment;
    if (scheduledDate != v.startDate) scheduledDate_ = scheduledDate;
    if (filePaths.differentFrom(v.fileUris)) filePaths_ = filePaths;

    if (comment_ == null && scheduledDate_ == null && filePaths_ == null) {
      return showToast('No changes made');
    }

    showSpinnerDialog(context, canPop: false);

    final response = await OrdersController.updateOrder(
      id: arg.orderId,
      comment: comment_,
      scheduledDate: scheduledDate_,
      filePaths: filePaths_,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) return showToast(response.error!.message);
    pop(context);

    showToast('Update was successful');

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      fileUris: filePaths,
      requestMessage: comment,
      startDate: scheduledDate,
    );
    state = AsyncData(value);
  }

  Future<void> onMakePayment(BuildContext context) async {
    showSpinnerDialog(context);
    final result =
        await OrdersController.generateRegularOrderPaymentLink(arg.orderId);

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) return showToast(result.error!.message);

    final queryParams = await pushNamed(
      context,
      WebViewPage.routeName,
      arguments: result.data!,
    );

    if (queryParams is! Map) return;

    if (!context.mounted) return;
    showSpinnerDialog(context);
    final response = await OrdersController.verifyTransactions(
      transactionId: queryParams['transaction_id'],
      uniqueReference: queryParams['tx_ref'],
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) return showToast(response.error!.message);

    final data = response.data!;

    if (!data.status.isSuccessful) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Your transaction is ${data.status.label}')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Price proposed successfully!')),
    );

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      status: RegularOrderStatus.$Completed,
    );
    state = AsyncData(value);

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    for (var tab in [OrderTab.$All, OrderTab.$Active]) {
      if (!ref.exists(_stateProvider(tab))) continue;
      final notifier = ref.read(_stateProvider(tab).notifier);
      notifier.updateStatusDateChanged(arg.orderId, data.statusDateChanged);
    }
  }

  Future<void> onReviewOrder(BuildContext context) async {
    final result = await pushNamed(
      context,
      RateVendorPage.routeName,
      arguments: (arg.orderId, true),
    );

    if (result == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review sent successfully')),
      );

      /// Update the state of the orderDetails tied to this page.
      final value = state.value!.copyWith(hasReviewed: true);
      state = AsyncData(value);
    }
  }

  Future<void> onWhereIsMyVendor(
    BuildContext context,
    String vendorName,
  ) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 500),
      ),
      builder: (_) {
        return WhereIsMyVendorModal(
          id: arg.orderId,
          vendorName: vendorName,
        );
      },
    );
  }

  Future<void> onConfirmInProgress(BuildContext context) async {
    _mainNotifier.updateLoadingButton(BtnLoadingStates.confirmInProgress, true);
    final response =
        await OrdersController.confirmOrderInProgress(arg.orderId, true);
    _mainNotifier.updateLoadingButton(
        BtnLoadingStates.confirmInProgress, false);

    if (response.hasError) return showToast(response.error!.message);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Confirmation was success')),
    );

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      status: RegularOrderStatus.$Started,
      startAgreed: true,
    );
    state = AsyncData(value);

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    for (var tab in [OrderTab.$All, OrderTab.$Active]) {
      if (!ref.exists(_stateProvider(tab))) continue;
      final notifier = ref.read(_stateProvider(tab).notifier);
      notifier.updateStatusDateChanged(arg.orderId, response.data!);
    }
  }

  Future<void> onServiceHasStarted(BuildContext context) async {
    _mainNotifier.updateLoadingButton(BtnLoadingStates.serviceNotStarted, true);
    final response =
        await OrdersController.confirmOrderInProgress(arg.orderId, false);
    _mainNotifier.updateLoadingButton(
        BtnLoadingStates.serviceNotStarted, false);

    if (response.hasError) return showToast(response.error!.message);

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(startAgreed: false);
    state = AsyncData(value);

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    for (var tab in [OrderTab.$All, OrderTab.$Active]) {
      if (!ref.exists(_stateProvider(tab))) continue;
      final notifier = ref.read(_stateProvider(tab).notifier);
      notifier.updateStatusDateChanged(arg.orderId, response.data!);
    }

    if (!context.mounted) return;

    final canCancel = await showModalBottomSheet<bool?>(
      context: context,
      showDragHandle: true,
      builder: (_) => const OrderNotStartedModal(),
    );

    if (!context.mounted || canCancel != true) return;

    onCancelOrder(context, 'Are you sure you want to continue?');
  }

  Future<void> onDeclineOrder(BuildContext context) async {
    final didDecline = await declineOrder(context);

    if (didDecline != true) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      status: RegularOrderStatus.$Rejected,
      cancelledByCurrentUser: true,
    );
    state = AsyncData(value);

    /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
    /// In 'Cancelled' tab, replace with the update orderDetails instead.
    for (var tab in OrderTab.values) {
      final provider = _stateProvider(tab);
      if (!ref.exists(provider)) continue;
      final notifier = ref.read(provider.notifier);

      if (tab.isAll || tab.isCancelled) {
        /// Update order in the 'All' and 'Cancelled' tab if exits.
        notifier.updateStatus(arg.orderId, value.status);
      } else {
        /// Remove order from every other possible tabs if exits.
        notifier.removeSingle(arg.orderId);
      }
    }
  }

  Future<void> onAcceptOrder(BuildContext context) async {
    final statusDateChanged = await acceptOrder(context);

    if (statusDateChanged == null) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      status: RegularOrderStatus.$Accepted,
    );
    state = AsyncData(value);

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    for (var tab in [OrderTab.$All, OrderTab.$Active]) {
      final provider = _stateProvider(tab);
      if (!ref.exists(provider)) continue;
      final notifier = ref.read(provider.notifier);
      notifier.updateStatus(arg.orderId, value.status);
    }
  }

  Future<void> onAcceptOrderPrice(BuildContext context) async {
    final result = await acceptOrderPrice(context, 'vendor');

    if (result == null) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(priceAgreed: true);
    state = AsyncData(value);
  }

  Future<void> onSetOrderPrice(BuildContext context, num? price) async {
    final (setPriceResult, cancelResult) = await setOrderPrice(context, price);

    if (cancelResult != null) return onCancelOrder(context, null, cancelResult);

    if (setPriceResult == null) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      price: setPriceResult,
      priceLastProposedByCurrentUser: true,
    );
    state = AsyncData(value);

    /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
    /// In 'Cancelled' tab, replace with the update orderDetails instead.
    for (var tab in OrderTab.values) {
      final provider = _stateProvider(tab);
      if (!ref.exists(provider)) continue;
      final notifier = ref.read(provider.notifier);

      if (tab.isAll || tab.isActive) {
        /// Update order in the 'All' and 'Cancelled' tab if exits.
        notifier.updatePrice(arg.orderId, setPriceResult);
      }
    }
  }

  Future<void> onReportIssue(BuildContext context) async {
    final result = await _mainNotifier.reportIssue(context, false);
    if (result != true) return;

    /// Update the state of the orderDetails tied to this page.
    final userId = ref.read(userProfileProvider)!.id;
    final dispute = Dispute(
      createdById: userId,
      status: DisputeStatus.$Pending,
    );
    final value = state.value!.copyWith(dispute: dispute);
    state = AsyncData(value);

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    for (var tab in [OrderTab.$All, OrderTab.$Active]) {
      if (ref.exists(_stateProvider(tab))) {
        final notifier = ref.read(_stateProvider(tab).notifier);
        notifier.updateOnHold(arg.orderId, true);
      }
    }
  }
}
