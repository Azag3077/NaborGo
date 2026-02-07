import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/spinner.dart';
import '../../../../constants/color_constants.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/documents.dart';
import '../../../../data/models/orders.dart';
import '../../../../data/models/vendor_profile.dart';
import '../../../../data/network/api_services/dispute.dart';
import '../../../../data/network/api_services/documents.dart';
import '../../../../data/network/api_services/orders.dart';
import '../../../../data/network/api_services/services.dart';
import '../../../../routers/app_routes.dart';
import '../../../../screens/navigation_bar_screen/provider.dart';
import '../../../../utils/providers.dart';
import '../../../../utils/snack_bar.dart';
import '../../../customer_identity_verification/page.dart';
import '../../../order_details/regular/components/modals.dart';
import '../../../orders/vendor/provider.dart';
import '../../../vendor_profile/components/bottom_sheet.dart';
import '../../providers.dart';
import 'abs_provider.dart';

final vendorRegularOrderDetailsAsyncNotifierProvider =
    AsyncNotifierProviderFamily<
        VendorRegularOrderDetailsNotifier,
        VendorOrderDetails,
        RegularOrderProviderArg>(VendorRegularOrderDetailsNotifier.new);

class VendorRegularOrderDetailsNotifier extends VendorRegularOrderNotifier<
    VendorOrderDetails, RegularOrderProviderArg> {
  final _stateProvider = vendorOrdersPageProvider;
  late final OrderDetailsPageNotifier _mainNotifier =
      ref.read(orderDetailsPageStateProvider(arg.orderId).notifier);

  RegularOrder? _order;

  @override
  Future<VendorOrderDetails> fetchData(RegularOrderProviderArg arg,
      {bool forceFresh = false}) async {
    // Force fresh data if explicitly requested (e.g., from SignalR update)
    final shouldFetchFull = forceFresh || (arg.fetchFull && !state.hasValue);

    final result = await OrdersController.getVendorOrderDetails(
        arg.orderId, shouldFetchFull);

    if (result.order != null) _order = result.order;

    return result.copyWith(order: _order);
  }

  Future<void> onCancelOrder(
    BuildContext context, [
    String? message,
    DateTime? statusDateChanged,
  ]) async {
    statusDateChanged ??= await _mainNotifier.cancelOrder(context, message);

    if (statusDateChanged == null) return;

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
    final details = state.value;
    
    // Show confirmation modal with requireMaterialCost if:
    // 1. Order has price items
    // 2. Vendor hasn't negotiated yet (lastNegotiatedByUserId is null or empty)
    // 3. Service may require material cost
    final shouldShowMaterialCostOption = details != null &&
        details.priceItems != null &&
        details.priceItems!.isNotEmpty &&
        (details.lastNegotiatedByUserId == null || details.lastNegotiatedByUserId!.isEmpty) &&
        (details.serviceMayRequireMaterialCost ?? false);

    print('DEBUG onAcceptOrder:');
    print('  details != null: ${details != null}');
    print('  priceItems != null: ${details?.priceItems != null}');
    print('  priceItems!.isNotEmpty: ${details?.priceItems?.isNotEmpty}');
    print('  lastNegotiatedByUserId: ${details?.lastNegotiatedByUserId}');
    print('  serviceMayRequireMaterialCost: ${details?.serviceMayRequireMaterialCost}');
    print('  shouldShowMaterialCostOption: $shouldShowMaterialCostOption');

    DateTime? statusDateChanged;
    
    if (shouldShowMaterialCostOption) {
      // Show confirmation modal with requireMaterialCost checkbox
      final requireMaterialCost = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AcceptPriceWithMaterialCostModal(
          serviceMayRequireMaterialCost: details.serviceMayRequireMaterialCost ?? false,
          initialRequireMaterialCost: details.requiresMaterialCost ?? false,
          onAccept: (requireMaterialCost) {
            Navigator.pop(context, requireMaterialCost);
          },
        ),
      );
      
      // User cancelled
      if (requireMaterialCost == null) return;
      
      // Use acceptOrder with requireMaterialCost
      _mainNotifier.updateLoadingButton(BtnLoadingStates.accept, true);
      final response = await OrdersController.acceptOrder(
        arg.orderId,
        requireMaterialCost: requireMaterialCost,
      );
      _mainNotifier.updateLoadingButton(BtnLoadingStates.accept, false);

      if (!context.mounted) return;

      if (response.hasError) {
        showSnackBar(
          response.error!.message,
          SnackBarType.error,
        );
        return;
      }

      showSnackBar(
        'Order accepted successfully!',
        SnackBarType.success,
      );
      
      statusDateChanged = response.data;
    } else {
      // No price items or already negotiated - use regular accept
      statusDateChanged = await acceptOrder(context);
      if (statusDateChanged == null) return;
    }

    // Give backend a moment to process then fetch fresh data
    await Future.delayed(const Duration(milliseconds: 300));

    // Fetch fresh data from backend with all updated fields
    _mainNotifier.updateSilentlyReloading(true);
    state = await AsyncValue.guard(
        () async => await fetchData(arg, forceFresh: true));
    _mainNotifier.updateSilentlyReloading(false);

    if (ref.exists(_stateProvider) && state.hasValue) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatus(arg.orderId, state.value!.status);
    }

    // Invalidate pending actions to refresh home screen
    ref.invalidate(pendingActionsProvider);
  }

  Future<void> onAcceptOrderPrice(BuildContext context) async {
    final result = await acceptOrderPrice(context, 'vendor');

    if (result == null) return;

    /// Update the state of the orderDetails tied to this page.
    final value = state.value!.copyWith(priceAgreed: true);
    state = AsyncData(value);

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

  Future<void> onMarkAsInProgress(BuildContext context) async {
    final result = await markOrderAsInProgress(context);

    if (result == null) return;

    /// Update the state of the orderDetails tied to this page.
    const status = RegularOrderStatus.$PendingStartConfirmation;
    final currentStartAgreed = state.value!.startAgreed;
    final value = state.value!.copyWith(
      status: status,
      startAgreed: null, // Reset to null (waiting for customer confirmation)
      startAgreementReinitiated:
          currentStartAgreed == false, // true if customer previously said no
    );
    state = AsyncData(value);

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatus(arg.orderId, status);
    }

    // Invalidate pending actions to refresh the banner with updated status
    ref.invalidate(pendingActionsProvider);
  }

  Future<void> onMarkAsComplete(BuildContext context) async {
    final result = await markAsComplete(context);

    if (result == null) return;

    /// Update the state of the orderDetails tied to this page.
    const status = RegularOrderStatus.$AwaitingPayment;
    final value = state.value!.copyWith(status: status);
    state = AsyncData(value);

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatus(arg.orderId, status);
    }

    ref.invalidate(pendingActionsProvider);
  }

  Future<void> onRequestMaterialCost(BuildContext context) async {
    final notifier = ValueNotifier<bool>(false);
    final details = state.value;

    num? requestedAmount;
    await showDialog<bool?>(
      context: context,
      builder: (_) => RequestMaterialCostDialog(
        notifier: notifier,
        maximumAmount: details?.maximumMaterialCostValue,
        callback: (context, amount) async {
          final response = await OrdersController.requestMaterialCost(
            orderId: arg.orderId,
            amount: amount,
          );

          if (!context.mounted) return;

          if (response.hasError) {
            showSnackBar(
              response.error!.message,
              SnackBarType.error,
            );
            return;
          }

          requestedAmount = amount;
          showSnackBar(
            'Material cost request sent successfully',
            SnackBarType.success,
          );
          pop(context);
        },
      ),
    );

    // Update local state if request was successful
    if (requestedAmount != null && details != null) {
      final value = details.copyWith(
        materialCostRequestedAmount: requestedAmount,
      );
      state = AsyncData(value);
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

    if (ref.exists(_stateProvider)) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateOnHold(arg.orderId, true);
    }
  }

  Future<void> onPostOffer(BuildContext context) async {
    // Check if user needs to verify identity
    final needsVerification = await _checkIfVerificationNeeded(context);
    if (needsVerification) {
      _showVerificationDialog(context);
      return;
    }

    // If verified, show the offer bottom sheet
    ref
        .read(navigationScreenProvider.notifier)
        .showOfferBottomSheet(context, _order!.postId!, false);
  }

  Future<bool> _checkIfVerificationNeeded(BuildContext context) async {
    final userProfile = ref.read(userProfileProvider);

    // First check the cached value from login
    if (userProfile?.isDocumentVerified == true) {
      return false;
    }

    // Then check the API to get the latest status
    try {
      final document = await DocumentsService.getDocuments();

      // Check if document exists and is approved
      if (document != null && document.status.isApproved) {
        return false;
      }
    } catch (e) {
      // If there's an error, require verification
      debugPrint('Error checking document verification: $e');
    }

    return true;
  }

  void _showVerificationDialog(BuildContext context) async {
    // Fetch document status to pass to verification page
    Document? document;
    try {
      document = await DocumentsService.getDocuments();
    } catch (e) {
      debugPrint('Error fetching document: $e');
    }

    if (!context.mounted) return;

    // Check if all documents are uploaded but status is not approved
    final allDocsUploaded = document != null &&
        document.isIdDocUploaded &&
        document.isPhotoFileUploaded &&
        document.isBvnUploaded &&
        document.isBankUpdated;

    String title;
    String content;
    String primaryButtonText;
    IconData icon;
    bool showVerifyButton;

    if (allDocsUploaded && document!.status.isRejected) {
      // Documents rejected - allow retry
      title = 'Verification Rejected';
      content =
          'Your identity verification was rejected. Please review your documents and try again with accurate information.';
      primaryButtonText = 'Start Again';
      icon = Icons.error_outline;
      showVerifyButton = true;
    } else if (allDocsUploaded && !document!.status.isApproved) {
      // Documents submitted, pending review
      title = 'Under Review';
      content =
          'Your identity verification documents are currently being reviewed. This usually takes 30 minutes or less.\n\nYou\'ll receive a notification once your documents are approved.';
      primaryButtonText = 'OK';
      icon = Icons.schedule;
      showVerifyButton = false;
    } else {
      // No documents or incomplete - start verification
      title = 'Verify Your Identity';
      content =
          'To help neighbors and receive payments, we need to confirm your identity.\n\n'
          'This keeps the community safe and ensures your earnings go directly to you.\n\n'
          'Takes less than 2 minutes.';
      primaryButtonText = 'Verify Now';
      icon = Icons.verified_user;
      showVerifyButton = true;
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Row(
          children: [
            Icon(icon, color: epicBlue, size: 28.sp),
            12.0.horizontalSpace,
            Expanded(
              child: Text(
                title,
                style: TextStyle(fontSize: 18.spMin),
              ),
            ),
          ],
        ),
        content: Text(
          content,
          style: TextStyle(fontSize: 14.spMin, height: 1.5),
        ),
        actions: [
          if (showVerifyButton)
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Not Now'),
            ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              if (showVerifyButton) {
                pushNamed(
                  context,
                  CustomerIdentityVerificationPage.routeName,
                  arguments: document,
                );
              }
            },
            style: FilledButton.styleFrom(
              backgroundColor: epicBlue,
            ),
            child: Text(primaryButtonText),
          ),
        ],
      ),
    );
  }

  Future<void> onNegotiatePriceItems(BuildContext context) async {
    final orderDetails = state.value;
    if (orderDetails == null) return;

    // Check if we have price items to negotiate
    if (orderDetails.priceItems == null || orderDetails.priceItems!.isEmpty) {
      showSnackBar(
        'No price items to negotiate',
        SnackBarType.error,
      );
      return;
    }

    // Get vendor service ID from order details
    final vendorServiceId = orderDetails.vendorServiceId;

    if (vendorServiceId == null) {
      showSnackBar(
        'Unable to load service information. Please contact support.',
        SnackBarType.error,
      );
      return;
    }

    // Fetch vendor service pricing information
    VendorPricing? vendorPricing;
    try {
      vendorPricing = await ServicesController.getVendorServicePricing(
        vendorServiceId,
      );
    } catch (e) {
      debugPrint('Error fetching vendor service pricing: $e');
      if (!context.mounted) return;
      showSnackBar(
        'Unable to load pricing information',
        SnackBarType.error,
      );
      return;
    }

    if (!context.mounted) return;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => BookADateBottomSheet(
        data: (null, null, <String>[], null), // No existing data needed
        vendorPricing: vendorPricing,
        existingOrderData: orderDetails.priceItems,
        isNegotiationMode: true,
        isEditingExistingOrder: true,
        serviceMayRequireMaterialCost: orderDetails.serviceMayRequireMaterialCost ?? false,
        initialRequireMaterialCost: orderDetails.requiresMaterialCost ?? false,
        onConfirmOrder: (
          DateTime? startDate,
          String? requestMessage,
          List<String> fileUris,
          String? customerAddress,
          List<Map<String, dynamic>>? priceItems,
          double? totalDistanceInKm,
          bool? requireMaterialCost,
        ) {
          pop(context);
          if (priceItems != null && priceItems.isNotEmpty) {
            _handleNegotiation(context, priceItems, requireMaterialCost);
          }
        },
      ),
    );
  }

  Future<void> _handleNegotiation(
    BuildContext context,
    List<Map<String, dynamic>> priceItems,
    bool? requireMaterialCost,
  ) async {
    await onProposePriceItems(context, priceItems, requireMaterialCost);
  }

  Future<void> onProposePriceItems(
    BuildContext context,
    List<Map<String, dynamic>> priceItems,
    bool? requireMaterialCost,
  ) async {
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

    showSnackBar(
      'Counter offer sent successfully',
      SnackBarType.success,
    );

    // Refresh order details to get updated data from backend
    ref.invalidateSelf();
  }

  Future<void> onAcceptPriceItems(BuildContext context) async {
    final details = state.value;
    
    // Show confirmation modal with requireMaterialCost if:
    // 1. Order has price items
    // 2. Vendor hasn't negotiated yet (lastNegotiatedByUserId is null or empty)
    // 3. Service may require material cost
    final shouldShowMaterialCostOption = details != null &&
        details.priceItems != null &&
        details.priceItems!.isNotEmpty &&
        (details.lastNegotiatedByUserId == null || details.lastNegotiatedByUserId!.isEmpty) &&
        (details.serviceMayRequireMaterialCost ?? false);

    print('DEBUG onAcceptPriceItems:');
    print('  details != null: ${details != null}');
    print('  priceItems != null: ${details?.priceItems != null}');
    print('  priceItems!.isNotEmpty: ${details?.priceItems?.isNotEmpty}');
    print('  lastNegotiatedByUserId: ${details?.lastNegotiatedByUserId}');
    print('  serviceMayRequireMaterialCost: ${details?.serviceMayRequireMaterialCost}');
    print('  shouldShowMaterialCostOption: $shouldShowMaterialCostOption');

    bool? requireMaterialCost;
    
    if (shouldShowMaterialCostOption) {
      // Show confirmation modal with requireMaterialCost checkbox
      requireMaterialCost = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        builder: (_) => AcceptPriceWithMaterialCostModal(
          serviceMayRequireMaterialCost: details.serviceMayRequireMaterialCost ?? false,
          initialRequireMaterialCost: details.requiresMaterialCost ?? false,
          onAccept: (requireMaterialCost) {
            Navigator.pop(context, requireMaterialCost);
          },
        ),
      );
      
      // User cancelled
      if (requireMaterialCost == null) return;
    }
    
    // Use acceptOrderPrice endpoint specifically for price acceptance
    _mainNotifier.updateLoadingButton(BtnLoadingStates.accept, true);
    final response = await OrdersController.acceptOrderPrice(
      arg.orderId,
      requireMaterialCost: requireMaterialCost,
    );
    _mainNotifier.updateLoadingButton(BtnLoadingStates.accept, false);

    if (!context.mounted) return;

    if (response.hasError) {
      showSnackBar(
        response.error!.message,
        SnackBarType.error,
      );
      return;
    }

    showSnackBar(
      'Price accepted successfully!',
      SnackBarType.success,
    );

    // Give backend a moment to process then fetch fresh data
    await Future.delayed(const Duration(milliseconds: 300));

    // Fetch fresh data from backend with all updated fields
    _mainNotifier.updateSilentlyReloading(true);
    state = await AsyncValue.guard(
        () async => await fetchData(arg, forceFresh: true));
    _mainNotifier.updateSilentlyReloading(false);

    if (ref.exists(_stateProvider) && state.hasValue) {
      final notifier = ref.read(_stateProvider.notifier);
      notifier.updateStatus(arg.orderId, state.value!.status);
    }

    // Invalidate pending actions to refresh home screen
    ref.invalidate(pendingActionsProvider);
  }

  Future<void> onRejectPriceItems(BuildContext context) async {
    // Use the same rejection endpoint as regular order rejection
    final didReject = await declineOrder(context);

    if (didReject != true) return;

    showSnackBar(
      'Price offer rejected',
      SnackBarType.success,
    );

    // Refresh order details to get updated data from backend
    ref.invalidateSelf();

    // Invalidate pending actions to refresh home screen
    ref.invalidate(pendingActionsProvider);
  }
}
