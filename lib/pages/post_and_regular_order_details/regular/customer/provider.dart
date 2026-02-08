import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/spinner.dart';
import '../../../../components/webview.dart';
import '../../../../core/extensions/list.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/orders.dart';
import '../../../../data/models/vendor_profile.dart';
import '../../../../data/network/api_services/dispute.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../data/network/api_services/services.dart';
import '../../../../routers/router.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/snack_bar.dart';
import '../../../../utils/terms_checker.dart';
import '../../../order_details/regular/components/modals.dart';
import '../../../orders/customer/provider.dart';
import '../../../rate_vendor/page.dart';
import '../../../vendor_profile/page.dart';
import '../../../vendor_profile/components/bottom_sheet.dart';
import '../../../../data/models/vendor_service.dart';
import '../../providers.dart';
import 'abs_provider.dart';

final customerRegularOrderDetailsAsyncNotifierProvider =
    AsyncNotifierProviderFamily<
        CustomerRegularOrderDetailsNotifier,
        CustomerOrderDetails,
        RegularOrderProviderArg>(CustomerRegularOrderDetailsNotifier.new);

class CustomerRegularOrderDetailsNotifier extends CustomerRegularOrderNotifier<
    CustomerOrderDetails, RegularOrderProviderArg> {
  final _stateProvider = customerOrdersPageProvider;
  late final OrderDetailsPageNotifier _mainNotifier =
      ref.read(orderDetailsPageStateProvider(arg.orderId).notifier);

  RegularOrder? _order;
  bool? _wasCanceled;

  @override
  Future<CustomerOrderDetails> fetchData(RegularOrderProviderArg arg,
      {bool forceFresh = false}) async {
    // Force fresh data if explicitly requested (e.g., from SignalR update)
    final shouldFetchFull = forceFresh || (arg.fetchFull && !state.hasValue);

    final result = await OrdersController.getCustomerOrderDetails(
        arg.orderId, shouldFetchFull, false);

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

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatus(arg.orderId, value.status);
      notifier.updateStatusDateChanged(arg.orderId, statusDateChanged);
    }
  }

  Future<void> onEditOrder(BuildContext context) async {
    final orderDetails = state.value;
    if (orderDetails == null) return;

    // Fetch vendor service pricing information
    VendorPricing? vendorPricing;
    if (orderDetails.vendorServiceId != null) {
      try {
        vendorPricing = await ServicesController.getVendorServicePricing(
          orderDetails.vendorServiceId!,
        );
      } catch (e) {
        debugPrint('Error fetching vendor service pricing: $e');
      }
    }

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
          state.value!.customerAddress,
        ),
        vendorPricing: vendorPricing,
        existingOrderData: orderDetails.priceItems,
        isEditingExistingOrder: true,
        onConfirmOrder: (selectedDate, text, filePaths, address, priceItems,
                negotiableAmount, requireMaterialCost) =>
            _handleRequest(context, selectedDate, text, filePaths, address,
                priceItems, negotiableAmount, requireMaterialCost),
      ),
    );
  }

  Future<void> _handleRequest(
    BuildContext context,
    DateTime? scheduledDate,
    String? comment,
    List<String> filePaths,
    String? address,
    List<Map<String, dynamic>>? priceItems,
    double? negotiableAmount,
    bool? requireMaterialCost,
  ) async {
    String? comment_;
    DateTime? scheduledDate_;
    List<String>? filePaths_;
    String? address_;
    List<Map<String, dynamic>>? priceItems_;

    final v = state.value!;
    if (comment != v.requestMessage) comment_ = comment;
    if (scheduledDate != v.startDate) scheduledDate_ = scheduledDate;
    if (filePaths.differentFrom(v.fileUris)) filePaths_ = filePaths;
    if (address != v.customerAddress) address_ = address;

    // Check if price items changed
    if (priceItems != null && priceItems.isNotEmpty) {
      priceItems_ = priceItems;
    }

    showSpinnerDialog(context, canPop: false);

    final response = await OrdersController.updateOrder(
      id: arg.orderId,
      comment: comment_,
      scheduledDate: scheduledDate_,
      filePaths: filePaths_,
      priceItems: priceItems_,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }
    pop(context);

    showSnackBar(
      'Update was successful',
      SnackBarType.success,
    );

    // Refresh order details to get updated data from backend
    ref.invalidateSelf();
  }

  Future<void> onMakePayment(BuildContext context) async {
    showSpinnerDialog(context);
    final result =
        await OrdersController.generateRegularOrderPaymentLink(arg.orderId);

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      // Check if payment already exists (NeedsFurtherAction means payment was already made)
      if (result.error!.errorType?.toLowerCase() == 'needsfurtheraction') {
        // Refresh order data to show latest state
        ref.invalidateSelf();
        ref.invalidate(pendingActionsProvider);
        return;
      }
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    final queryParams = await pushNamed(
      context,
      WebViewPage.routeName,
      arguments: result.data!,
    );

    if (queryParams is! Map) return;

    if (!context.mounted) return;
    showSpinnerDialog(context);
    final response = await OrdersController.verifyTransactions(
      uniqueReference: queryParams['paymentReference'],
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    final data = response.data!;

    if (!data.status.isSuccessful) {
      showSnackBar(
        'Your transaction is ${data.status.label}',
        SnackBarType.success,
      );
      return;
    }

    showSnackBar(
      'Payment successful!',
      SnackBarType.success,
    );

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      status: RegularOrderStatus.$Completed,
    );
    state = AsyncData(value);

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatusDateChanged(arg.orderId, data.statusDateChanged);
    }

    // Invalidate pending actions to refresh home screen
    ref.invalidate(pendingActionsProvider);
  }

  Future<void> onPayMaterialCost(BuildContext context) async {
    print('🔵 onPayMaterialCost called');
    showSpinnerDialog(context);
    final result =
        await OrdersController.disburseMaterialCost(orderId: arg.orderId);
    print('🔵 disburseMaterialCost result: hasError=${result.hasError}');

    if (!context.mounted) return;
    pop(context);

    if (result.hasError) {
      // Check if payment already exists (NeedsFurtherAction means payment was already made)
      if (result.error!.errorType?.toLowerCase() == 'needsfurtheraction') {
        // Refresh order data to show latest state
        ref.invalidateSelf();
        ref.invalidate(pendingActionsProvider);
        return;
      }
      return showSnackBar(
        result.error!.message,
        SnackBarType.error,
      );
    }

    final data = result.data!;

    // Open payment link in WebView
    final queryParams = await pushNamed(
      context,
      WebViewPage.routeName,
      arguments: data.paymentLink,
    );

    if (queryParams is! Map) return;

    if (!context.mounted) return;
    showSpinnerDialog(context);
    final response = await OrdersController.verifyTransactions(
      uniqueReference: queryParams['paymentReference'],
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    final transactionData = response.data!;

    if (!transactionData.status.isSuccessful) {
      showSnackBar(
        'Your transaction is ${transactionData.status.label}',
        SnackBarType.success,
      );
      return;
    }

    showSnackBar(
      'Material cost payment successful!',
      SnackBarType.success,
    );

    /// Update the state of the orderDetails tied to this page.
    final details = state.value;
    if (details != null) {
      final value = details.copyWith(
        materialCostDisbursedAmount: data.materialCostAmount,
      );
      state = AsyncData(value);
    }

    // Invalidate pending actions to refresh home screen
    ref.invalidate(pendingActionsProvider);
  }

  Future<void> onReviewOrder(BuildContext context) async {
    final result = await pushNamed(
      context,
      RateVendorPage.routeName,
      arguments: (arg.orderId, true),
    );

    if (result == true && context.mounted) {
      showSnackBar(
        'Review sent successfully',
        SnackBarType.success,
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

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    if (!context.mounted) return;

    showSnackBar(
      'Service start confirmed successfully',
      SnackBarType.success,
    );

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      status: RegularOrderStatus.$Started,
      startAgreed: true,
    );
    state = AsyncData(value);

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatusDateChanged(arg.orderId, response.data!);
    }
  }

  Future<void> onServiceHasStarted(BuildContext context) async {
    _mainNotifier.updateLoadingButton(BtnLoadingStates.serviceNotStarted, true);
    final response =
        await OrdersController.confirmOrderInProgress(arg.orderId, false);
    _mainNotifier.updateLoadingButton(
        BtnLoadingStates.serviceNotStarted, false);

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      startAgreed: false,
      startAgreementReinitiated: false,
    );
    state = AsyncData(value);

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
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

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatus(arg.orderId, value.status);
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

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatus(arg.orderId, value.status);
    }
  }

  Future<void> onAcceptOrderPrice(BuildContext context) async {
    final result = await acceptOrderPrice(context, 'vendor');

    if (result == null) return;

    // Give backend a moment to process then fetch fresh data
    await Future.delayed(const Duration(milliseconds: 300));

    // Fetch fresh data from backend with all updated fields
    _mainNotifier.updateSilentlyReloading(true);
    state = await AsyncValue.guard(
        () async => await fetchData(arg, forceFresh: true));
    _mainNotifier.updateSilentlyReloading(false);

    // Invalidate order lists to reflect changes
    ref.invalidate(_stateProvider);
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

    // Invalidate order list to refresh with all updated fields (price, priceLastProposedByCurrentUser, etc.)
    ref.invalidate(_stateProvider);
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

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateOnHold(arg.orderId, true);
    }
  }

  Future<void> onTapVendorProfile(BuildContext context) async {
    final details = state.value;
    if (details == null) return;

    // Check if we have the required data to navigate to vendor profile
    final vendorServiceId = details.vendorServiceId;

    if (vendorServiceId == null) {
      showSnackBar(
        'Vendor profile not available',
        SnackBarType.info,
      );
      return;
    }

    // Show loading indicator
    showSpinnerDialog(context, canPop: false);

    try {
      // Fetch full vendor service details from the API
      final vendorProfile =
          await ServicesController.getVendorServiceFullDetails(vendorServiceId);

      if (!context.mounted) return;
      pop(context);

      // Create VendorService object from the fetched data
      final vendorService = VendorService(
        id: vendorServiceId,
        name: vendorProfile.name,
        minutesToArrive: null,
        rating: vendorProfile.rating,
        totalReviewCount: vendorProfile.totalReviewCount,
        photoUri: vendorProfile.photoUri,
        completedJobCount: vendorProfile.completedJobCount,
      );

      // Navigate to vendor profile with the vendor service data
      // The profile page expects (VendorService, serviceId, agentNoun)
      // Pass -1 for serviceId to indicate read-only mode (no 'Make a request' button)
      pushNamed(
        context,
        VendorProfilePage.routeName,
        arguments: (
          vendorService,
          -1, // Read-only mode - hides 'Make a request' button
          details.serviceAgentNoun ?? 'Vendor',
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      pop(context);

      showSnackBar(
        'Failed to load vendor profile',
        SnackBarType.error,
      );
    }
  }

  Future<void> onProposePriceItems(
    BuildContext context,
    List<Map<String, dynamic>> priceItems,
  ) async {
    showSpinnerDialog(context, canPop: false);

    final response = await OrdersController.negotiatePriceItems(
      orderId: arg.orderId,
      priceItems: priceItems,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    showSnackBar(
      'Counter offer sent successfully',
      SnackBarType.success,
    );

    // Refresh order details to get updated data from backend
    ref.invalidateSelf();
  }

  Future<void> onNegotiatePriceItems(BuildContext context) async {
    final orderDetails = state.value;
    if (orderDetails == null || orderDetails.priceItems == null) return;

    // Fetch vendor service pricing information
    VendorPricing? vendorPricing;
    if (orderDetails.vendorServiceId != null) {
      try {
        vendorPricing = await ServicesController.getVendorServicePricing(
          orderDetails.vendorServiceId!,
        );
      } catch (e) {
        debugPrint('Error fetching vendor service pricing: $e');
      }
    }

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
          state.value!.customerAddress,
        ),
        vendorPricing: vendorPricing,
        existingOrderData: orderDetails.priceItems,
        isNegotiationMode: true,
        serviceMayRequireMaterialCost: orderDetails.serviceMayRequireMaterialCost ?? false,
        initialRequireMaterialCost: orderDetails.requiresMaterialCost ?? false,
        isVendor: false,
        onConfirmOrder: (selectedDate, text, filePaths, address, priceItems,
                negotiableAmount, requireMaterialCost) =>
            _handleNegotiation(context, priceItems, requireMaterialCost),
      ),
    );
  }

  Future<void> _handleNegotiation(
    BuildContext context,
    List<Map<String, dynamic>>? priceItems,
    bool? requireMaterialCost,
  ) async {
    if (priceItems == null || priceItems.isEmpty) return;

    showSpinnerDialog(context, canPop: false);

    final response = await OrdersController.negotiatePriceItems(
      orderId: arg.orderId,
      priceItems: priceItems,
      requireMaterialCost: requireMaterialCost,
    );

    if (!context.mounted) return;
    pop(context);

    if (response.hasError) {
      return showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
    }

    pop(context);

    showSnackBar(
      'Counter offer sent successfully',
      SnackBarType.success,
    );

    // Refresh order details to get updated data from backend
    ref.invalidateSelf();
  }

  Future<void> onAcceptPriceItems(BuildContext context) async {
    // Use existing accept order logic which handles price acceptance
    final statusDateChanged = await acceptOrder(context);

    if (statusDateChanged == null) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(
      status: RegularOrderStatus.$Accepted,
    );
    state = AsyncData(value);

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatus(arg.orderId, value.status);
      notifier.updateStatusDateChanged(arg.orderId, statusDateChanged);
    }

    // Refresh order details to get updated price data from backend
    ref.invalidateSelf();

    // Invalidate pending actions to refresh home screen
    ref.invalidate(pendingActionsProvider);
  }
}
