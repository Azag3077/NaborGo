import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../constants/color_constants.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/orders.dart';
import '../../components/progress_indicator.dart';
import '../../layouts/layouts.dart';
import '../../providers.dart';
import 'components/action_buttons_layout.dart';
import 'components/status_layout.dart';
import 'provider.dart';

class MainVendorRegularOrderDetailsPage extends StatelessWidget {
  MainVendorRegularOrderDetailsPage({
    super.key,
    required this.order,
    required this.details,
    required this.currentUserId,
    required this.isLoading,
    required this.unreadChatCount,
    required this.mainState,
    required this.mainNotifier,
    required this.pageNotifier,
    required this.onRefresh,
  });

  final GlobalKey priceItemsKey = GlobalKey();

  final VendorOrderDetails? details;
  final String currentUserId;
  final bool isLoading;
  final int? unreadChatCount;
  final OrderDetailsPageState mainState;
  final RegularOrder order;
  final OrderDetailsPageNotifier mainNotifier;
  final VendorRegularOrderDetailsNotifier pageNotifier;
  final RefreshCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final price = details?.price ?? order.price;
    final status = details?.status ?? order.status;
    final username = order.otherPartyName;
    final profileImage = order.otherPartyPhotoFileUri;
    final isOnHold = details?.dispute != null || order.onHold;
    final service = details?.serviceName ?? order.serviceAction;
    final statusDateChanged = order.statusDateChanged;

    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: Column(
        children: <Widget>[
          SilentlyReloadingProgressIndicator(mainState.isSilentlyReloading),
          Expanded(
            child: RefreshIndicator(
              onRefresh: onRefresh,
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.0.w, 16.0.h, 16.0.w, 32.0.h),
                children: <Widget>[
                  ServiceAndReferenceLayout(
                    service: service,
                    reference: details?.reference,
                  ),

                  if (details != null)
                    VendorOrderStatusLayout(
                      details: details!,
                      username: username,
                      currentUserId: currentUserId,
                      isAccepting: mainState.isAccepting,
                      isDeclining: mainState.isDeclining,
                      isMarkingInProgress: mainState.isMarking,
                      priceItemsKey: priceItemsKey,
                      onDeclineOrder: () =>
                          pageNotifier.onDeclineOrder(context),
                      onAcceptPrice: () =>
                          pageNotifier.onAcceptOrderPrice(context),
                      onAcceptOrder: () => pageNotifier.onAcceptOrder(context),
                      onProposePrice: () =>
                          pageNotifier.onSetOrderPrice(context, price),
                      onChatUser: () => mainNotifier.enterUserChatPage(context,
                          username, profileImage, false, details?.phoneNumber),
                      onMarkInProgress: () =>
                          pageNotifier.onMarkAsInProgress(context),
                      onViewDisputeThread: () =>
                          mainNotifier.enterDisputeThreadPage(context, false),
                    ),
                  PosterProfileAndContactLayout(
                    userType: 'Customer',
                    imageUrl: profileImage,
                    username: username,
                    showStatus: !isLoading,
                    showContactIcons: !isOnHold,
                    status: status,
                    isOnHold: isOnHold,
                    statusDateChanged: statusDateChanged,
                    isCurrentUserCustomer: order.isCurrentUserCustomer,
                    chatCount: unreadChatCount,
                    // TODO: Add customer rating when available from backend
                    averageRating: null,
                    // TODO: Replace with real value
                    distance: 23,
                    onChatUser: () => mainNotifier.enterUserChatPage(context,
                        username, profileImage, false, details?.phoneNumber),
                    onCallUser: () => mainNotifier.showCallUserModal(
                        context, username, details?.phoneNumber),
                  ),
                  TaskDescriptionLayout(
                    title: details?.requestMessage ??
                        (isLoading ? null : 'No description'),
                  ),
                  TaskDateAndTimeLayout(order.createdOn),
                  TaskLocationLayout(
                    title: 'Job Location',
                    address: details?.customerAddress,
                    onOpenMaps: () => mainNotifier
                        .openUserAddressOnMap(details!.customerAddress),
                  ),
                  // Show price items
                  if (details?.priceItems != null &&
                      details!.priceItems!.isNotEmpty)
                    PriceItemsLayout(
                      key: priceItemsKey,
                      priceItems: details?.priceItems,
                    ),
                  if ((details?.priceItems != null &&
                          details!.priceItems!.isNotEmpty) ||
                      details?.priceAgreed == true)
                    PriceLayout(
                      price ?? 
                      // Calculate total from price items if price is null
                      (details?.priceItems?.fold<num>(
                        0,
                        (sum, item) => sum + ((item['total'] as num?) ?? 0),
                      )),
                      materialCostDisbursed: details?.materialCostDisbursedAmount,
                      status: status,
                      commissionAmount: details?.commissionAmount,
                      transactionFee: details?.transactionFee,
                      isVendor: true,
                    ),

                  if ((details?.fileUris ?? []).isNotEmpty)
                    AttachedImagesLayout(
                      imagesUrl: details!.fileUris,
                      imageGridIsExpanded: mainState.imageGridIsExpanded,
                      toggleImageGridExpansion:
                          mainNotifier.toggleImageGridExpansion,
                    ),
                  // InterestedHelpersLayout(
                  //   isLoading: false,
                  //   onRefresh: () async {},
                  //   interestedUsers: const [],
                  //   selectedOfferId: null,
                  //   isAcceptingOffer: false,
                  //   onAcceptOffer: (_) {},
                  //   onIgnoreOffer: (_) {},
                  //   onOfferProfile: (_) {},
                  // ),
                  CancelEditAndReportAProblemLayout(
                    isCanceling: mainState.isCanceling,
                    // Can never be true for this user.
                    isVendorPossiblyAwol: false,
                    isOnHold: isOnHold,
                    status: status,
                    onCancelOrder: () => pageNotifier.onCancelOrder(context),
                    onReportIssue: () => pageNotifier.onReportIssue(context),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Show material cost banner when service requires it and order has started
          if (details != null &&
              details!.status == RegularOrderStatus.$Started &&
              details!.requiresMaterialCost == true)
            Container(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: Offset(0, -2.h),
                    blurRadius: 8.r,
                  ),
                ],
              ),
              child: Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: (details!.materialCostRequestedAmount != null &&
                          details!.materialCostRequestedAmount! > 0)
                      ? Colors.orange.shade50
                      : epicBlueSecondary,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: (details!.materialCostRequestedAmount != null &&
                            details!.materialCostRequestedAmount! > 0)
                        ? Colors.orange.shade200
                        : epicBlue.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(8.r),
                      decoration: BoxDecoration(
                        color: (details!.materialCostRequestedAmount != null &&
                                details!.materialCostRequestedAmount! > 0)
                            ? Colors.orange.shade100
                            : epicBlue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        (details!.materialCostRequestedAmount != null &&
                                details!.materialCostRequestedAmount! > 0)
                            ? Icons.pending_actions
                            : Icons.construction,
                        color: (details!.materialCostRequestedAmount != null &&
                                details!.materialCostRequestedAmount! > 0)
                            ? Colors.orange.shade700
                            : epicBlue,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            (details!.materialCostDisbursedAmount != null &&
                                    details!.materialCostDisbursedAmount! > 0)
                                ? 'Material Cost Disbursed'
                                : (details!.materialCostRequestedAmount != null &&
                                        details!.materialCostRequestedAmount! > 0)
                                    ? 'Material Cost Requested'
                                    : 'Material Cost Required',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0E0E0E),
                            ),
                          ),
                          SizedBox(height: 2.h),
                          Text(
                            (details!.materialCostRequestedAmount != null &&
                                    details!.materialCostRequestedAmount! > 0)
                                ? (details!.materialCostDisbursedAmount != null &&
                                        details!.materialCostDisbursedAmount! > 0)
                                    ? '₦${details!.materialCostDisbursedAmount!.toStringAsFixed(0)} disbursed'
                                    : '₦${details!.materialCostRequestedAmount!.toStringAsFixed(0)} - Awaiting customer payment'
                                : 'Request upfront material costs',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.black.withOpacity(0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Only show Request button if not yet requested
                    if (details!.materialCostRequestedAmount == null ||
                        details!.materialCostRequestedAmount == 0) ...[
                      SizedBox(width: 8.w),
                      OutlinedButton(
                        onPressed: () => pageNotifier.onRequestMaterialCost(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: epicBlue,
                          side: BorderSide(color: epicBlue, width: 1.5),
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 10.h,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                        child: Text(
                          'Request',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ActionButtonsLayout(
            details: details,
            isLoading: mainState.isMarking,
            onPostOffer: () => pageNotifier.onPostOffer(context),
            onMarkAsComplete: () => pageNotifier.onMarkAsComplete(context),
            onMarkInProgress: () => pageNotifier.onMarkAsInProgress(context),
            onProposeCounterOffer: () => pageNotifier.onNegotiatePriceItems(context),
            onAcceptOffer: () => pageNotifier.onAcceptPriceItems(context),
            onReject: () => pageNotifier.onRejectPriceItems(context),
          ),
        ],
      ),
    );
  }
}
