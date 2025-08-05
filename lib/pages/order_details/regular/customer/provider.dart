import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/bottom_sheet_layout.dart';
import '../../../../components/spinner.dart';
import r'../../../../components/webview.dart';
import '../../../../constants/text_constants.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/orders.dart';
import '../../../../data/network/api_services/dispute.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../pages/orders/customer/provider.dart';
import '../../../../routers/router.dart';
import '../../../../screens/chat/chat_screen.dart';
import '../../../../screens/chat/chat_screen_args.dart';
import '../../../../utils/dail_contact.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/toast.dart';
import '../../../dispute/page.dart';
import '../../../issue_report/page.dart';
import '../../../rate_vendor/page.dart';
import '../components/modals.dart';

enum LoadableButton {
  accept,
  cancel,
  confirmInProgress,
  serviceNotStarted,
}

class OrderDetailsRequest {
  final String id;
  final bool isPost;

  const OrderDetailsRequest({required this.id, required this.isPost});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrderDetailsRequest &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          isPost == other.isPost;

  @override
  int get hashCode => id.hashCode ^ isPost.hashCode;
}

final loadingStateProvider =
    StateProvider.family<Set<LoadableButton>, String>((_, __) => {});

final isSilentlyReloadingStateProvider =
    StateProvider.family<bool, String>((_, __) => false);

final customerRegularOrderDetailsPageProvider =
    AsyncNotifierProviderFamily<_Notifier, RegularOrder, OrderDetailsRequest>(
        _Notifier.new);

/// This provider is needed just for retrieval ad
final orderDetailsStateProvider = StateProvider<RegularOrder?>((_) => null);

class _Notifier extends FamilyAsyncNotifier<RegularOrder, OrderDetailsRequest> {
  bool? _wasCanceled;

  @override
  Future<RegularOrder> build(OrderDetailsRequest args) async {
    ref.onResume(_onResume);
    var orderDetails = ref.read(orderDetailsStateProvider);

    orderDetails ??= await OrdersController.getFullOrderDetails(args);

    // if (orderDetails.hasExtra) return orderDetails;

    final hasValue = state.hasValue;
    final extraDetails =
        await OrdersController.getCustomerOrderDetails(args.id, hasValue, false);

    // if (!hasValue) {
    //   return orderDetails.copyWith(extraDetails: extraDetails);
    // }

    // final prevExtraDetails = state.value!.extraDetails!;
    // final newExtraDetails = prevExtraDetails.merge(extraDetails);
    // return state.value!.copyWith(extraDetails: newExtraDetails);
    return state.value!.copyWith();
  }

  void _onResume() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(isSilentlyReloadingStateProvider(arg.id).notifier).state = true;
      await ref
          .refresh(customerRegularOrderDetailsPageProvider(arg).future)
          .whenComplete(() {});

      ref.read(isSilentlyReloadingStateProvider(arg.id).notifier).state = false;
    });
  }

  void onPopInvokedWithResult(BuildContext context, bool didPop) {
    if (!didPop) pop(context, _wasCanceled);
  }

  Future<void> onAcceptPrice(BuildContext context) async {
    _updateLoadingButton(LoadableButton.accept, true);
    final response = await OrdersController.acceptOrderPrice(arg.id);
    _updateLoadingButton(LoadableButton.accept, false);

    if (response.hasError) return showToast(response.error!.message);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Price accepted!')),
    );

    /// Update the state of the orderDetails tied to this page.
    final orderDetails = state.value!;
    // final extraDetails = orderDetails.extraDetails!;
    final value = orderDetails.copyWith(
      // extraDetails: extraDetails.copyWith(priceAgreed: true),
    );
    state = AsyncData(value);

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    for (var tab in [OrderTab.$All, OrderTab.$Active]) {
      if (!ref.exists(customerOrdersPageProvider(tab))) continue;
      final notifier = ref.read(customerOrdersPageProvider(tab).notifier);
      notifier.updateSingle(value);
    }
  }

  Future<void> onCancelOrder(BuildContext context, [String? message]) async {
    final notifier = ValueNotifier<bool>(false);

    await showModalBottomSheet<bool?>(
      context: context,
      enableDrag: false,
      showDragHandle: true,
      builder: (_) => CancelAlertModal(
          message: message, notifier: notifier, callback: _cancelOrder),
    );

    notifier.dispose();
  }

  Future<void> _cancelOrder(BuildContext context, [String? orderId]) async {
    _updateLoadingButton(LoadableButton.cancel, true);
    final response = await OrdersController.cancelOrderPrice(arg.id);
    _updateLoadingButton(LoadableButton.cancel, false);

    if (!context.mounted) return;

    if (response.hasError) return showToast(response.error!.message);

    _wasCanceled = true;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order canceled successfully!')),
    );

    pop(context);

    /// Update the state of the orderDetails tied to this page.
    final orderDetails = state.value!;
    // final extraDetails = orderDetails.extraDetails!;
    final value = orderDetails.copyWith(
      status: RegularOrderStatus.$Cancelled,
      statusDateChanged: response.data?.statusDateChanged,
      // extraDetails: extraDetails.copyWith(
      //   status: RegularOrderStatus.$Cancelled,
      //   cancelledByCurrentUser: true,
      // ),
    );
    state = AsyncData(value);

    /// Find and remove orderDetails (if exists) from all the tabs but 'ALL'.
    /// In 'Cancelled' tab, replace with the update orderDetails instead.
    for (var tab in OrderTab.values) {
      final provider = customerOrdersPageProvider(tab);
      if (!ref.exists(provider)) continue;
      final notifier = ref.read(provider.notifier);

      if (tab.isAll) {
        /// Update order from the 'All' tab if exits.
        notifier.updateSingle(value);
      } else if (tab.isCancelled) {
        /// Remove order from the 'Cancelled' tab if exits.
        notifier.removeSingle(arg.id);

        /// Then append order to the top of the list in this tab
        notifier.addSingle(value);
      } else {
        /// Remove order from every other possible tabs if exits.
        notifier.removeSingle(arg.id);
      }
    }
  }

  Future<void> onProposePrice(BuildContext context) async {
    final notifier = ValueNotifier<bool>(false);

    await showDialog<bool?>(
      context: context,
      builder: (_) => RenegotiateDialog(
        price: state.value!.price!,
        onProposePrice: _onProposeNewPrice,
        onCancelOrder: onCancelOrder,
        notifier: notifier,
      ),
    );
  }

  Future<void> _onProposeNewPrice(BuildContext context, num price) async {
    final response = await OrdersController.setOrderPrice(arg.id, price);

    if (response.hasError) return showToast(response.error!.message);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Price proposed successfully!')),
    );

    pop(context);

    /// Update the state of the orderDetails tied to this page.
    final orderDetails = state.value!;
    // final extraDetails = orderDetails.extraDetails!;
    final value = orderDetails.copyWith(
      price: price,
      // extraDetails: extraDetails.copyWith(
      //   price: price,
      //   priceLastProposedByCurrentUser: true,
      // ),
    );
    state = AsyncData(value);

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    for (var tab in [OrderTab.$All, OrderTab.$Active]) {
      if (!ref.exists(customerOrdersPageProvider(tab))) continue;
      final notifier = ref.read(customerOrdersPageProvider(tab).notifier);
      notifier.updateSingle(value);
    }
  }

  void onChatUser(BuildContext context) {
    pushNamed(
      context,
      ChatScreen.routeName,
      arguments: ChatScreenArgs(
        isRegularOrder: true,
        orderId: arg.id,
        photoFileUri: null,
        username: state.value!.otherPartyName,
      ),
    );
  }

  void onCallUser(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return BottomSheetLayout(
          title: 'Call ${state.value!.otherPartyName}',
          pryButtonText: Work4MeText.inAppCall,
          secButtonText: Work4MeText.dialNumber,
          onPryButton: () {
            pop(context);
            showToast('Feature coming soon');
          },
          onSecButton: () {
            pop(context);
            dialContact('08143780745');
          },
        );
      },
    );
  }

  Future<void> onConfirmInProgress(BuildContext context) async {
    _updateLoadingButton(LoadableButton.confirmInProgress, true);
    final response =
        await OrdersController.confirmOrderInProgress(arg.id, true);
    _updateLoadingButton(LoadableButton.confirmInProgress, false);

    if (response.hasError) return showToast(response.error!.message);

    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Confirmation was success')),
    );

    /// Update the state of the orderDetails tied to this page.
    final orderDetails = state.value!;
    // final extraDetails = orderDetails.extraDetails!;
    final value = orderDetails.copyWith(
      status: RegularOrderStatus.$Started,
      statusDateChanged: response.data,
      // extraDetails: extraDetails.copyWith(
      //   startAgreed: true,
      //   status: RegularOrderStatus.$Started,
      // ),
    );
    state = AsyncData(value);

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    for (var tab in [OrderTab.$All, OrderTab.$Active]) {
      if (!ref.exists(customerOrdersPageProvider(tab))) continue;
      final notifier = ref.read(customerOrdersPageProvider(tab).notifier);
      notifier.updateSingle(value);
    }
  }

  Future<void> onServiceHasStarted(BuildContext context) async {
    _updateLoadingButton(LoadableButton.serviceNotStarted, true);
    final response =
        await OrdersController.confirmOrderInProgress(arg.id, false);
    _updateLoadingButton(LoadableButton.serviceNotStarted, false);

    if (response.hasError) return showToast(response.error!.message);

    /// Update the state of the orderDetails tied to this page.
    final orderDetails = state.value!;
    // final extraDetails = orderDetails.extraDetails!;
    final value = orderDetails.copyWith(
      statusDateChanged: response.data,
      // extraDetails: extraDetails.copyWith(
      //   startAgreed: false,
      // ),
    );
    state = AsyncData(value);

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    for (var tab in [OrderTab.$All, OrderTab.$Active]) {
      if (!ref.exists(customerOrdersPageProvider(tab))) continue;
      final notifier = ref.read(customerOrdersPageProvider(tab).notifier);
      notifier.updateSingle(value);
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

  void _updateLoadingButton(LoadableButton btn, bool append) =>
      ref.read(loadingStateProvider(arg.id).notifier).update((loadingButtons) {
        if (append) return {...loadingButtons, btn};

        loadingButtons.remove(btn);
        return {...loadingButtons};
      });

  void onEditOrderDetails(BuildContext context) {
    pushNamed(context, IssueReportPage.routeName);
  }

  Future<void> onReportIssue(BuildContext context) async {
    final currentUserId = ref.watch(userProfileProvider)!.id;
    final didReport =
        await pushNamed(context, IssueReportPage.routeName, arguments: arg);

    if (didReport == true) {
      /// Update the state of the orderDetails tied to this page.
      final orderDetails = state.value!;
      // final extraDetails = orderDetails.extraDetails!;
      final value = orderDetails.copyWith(
        // extraDetails: extraDetails.copyWith(
        //   dispute: Dispute(
        //     createdById: currentUserId,
        //     status: DisputeStatus.$Pending,
        //   ),
        // ),
      );
      state = AsyncData(value);

      /// Find and update orderDetails (if exists)
      /// from the 'ALL' and 'Active' tab.
      for (var tab in [OrderTab.$All, OrderTab.$Active]) {
        if (!ref.exists(customerOrdersPageProvider(tab))) continue;
        final notifier = ref.read(customerOrdersPageProvider(tab).notifier);
        notifier.updateSingle(value);
      }
    }
  }

  void onViewDisputeThread(BuildContext context) =>
      pushNamed(context, DisputePage.routeName, arguments: (arg.id, false));

  Future<void> onMakePayment(BuildContext context) async {
    showSpinnerDialog(context);
    final result =
        await OrdersController.generateRegularOrderPaymentLink(arg.id);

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
    final orderDetails = state.value!;
    // final extraDetails = orderDetails.extraDetails!;
    final value = orderDetails.copyWith(
      status: RegularOrderStatus.$Completed,
      statusDateChanged: data.statusDateChanged,
      // extraDetails: extraDetails.copyWith(
      //   status: RegularOrderStatus.$Completed,
      // ),
    );
    state = AsyncData(value);

    /// Find and update orderDetails (if exists)
    /// from the 'ALL' and 'Active' tab.
    for (var tab in [OrderTab.$All, OrderTab.$Active]) {
      if (!ref.exists(customerOrdersPageProvider(tab))) continue;
      final notifier = ref.read(customerOrdersPageProvider(tab).notifier);
      notifier.updateSingle(value);
    }
  }

  Future<void> onReviewOrder(BuildContext context) async {
    final result = await pushNamed(
      context,
      RateVendorPage.routeName,
      arguments: (arg, true),
    );

    if (result == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Review sent successfully')),
      );

      /// Update the state of the orderDetails tied to this page.
      final orderDetails = state.value!;
      // final extraDetails = orderDetails.extraDetails!;
      final value = orderDetails.copyWith(
        // extraDetails: extraDetails.copyWith(hasReviewed: true),
      );
      state = AsyncData(value);

      /// Find and update orderDetails (if exists)
      /// from the 'ALL' and 'Active' tab.
      for (var tab in [OrderTab.$All, OrderTab.$Completed]) {
        if (!ref.exists(customerOrdersPageProvider(tab))) continue;
        final notifier = ref.read(customerOrdersPageProvider(tab).notifier);
        notifier.updateSingle(value);
      }
    }
  }

  Future<void> onWhereIsMyVendor(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      sheetAnimationStyle: AnimationStyle(
        duration: const Duration(milliseconds: 500),
      ),
      builder: (_) {
        return WhereIsMyVendorModal(
          id: arg.id,
          vendorName: state.value!.otherPartyName,
        );
      },
    );
  }
}
