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

class MainCustomerRegularOrderPage extends StatelessWidget {
  const MainCustomerRegularOrderPage({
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
    this.isLatestOrder = true,
  });

  final CustomerOrderDetails? details;
  final String currentUserId;
  final bool isLoading;
  final int? unreadChatCount;
  final OrderDetailsPageState mainState;
  final RegularOrder order;
  final OrderDetailsPageNotifier mainNotifier;
  final CustomerRegularOrderDetailsNotifier pageNotifier;
  final RefreshCallback onRefresh;
  final bool isLatestOrder;

  @override
  Widget build(BuildContext context) {
    final price = details?.price ?? order.price;
    final status = details?.status ?? order.status;
    final username = order.otherPartyName;
    final profileImage = order.otherPartyPhotoFileUri;
    final isOnHold = details?.dispute != null || order.onHold;
    final service = details?.serviceName ?? order.serviceAction;
    final statusDateChanged = order.statusDateChanged;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) =>
          pageNotifier.onPopInvokedWithResult(context, didPop),
      child: Scaffold(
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
                    // if (!mainState.isSilentlyReloading)
                    // if (!isLoading)
                    CustomerOrderStatusLayout(
                      details: details,
                      order: order,
                      username: username.split(' ').first,
                      currentUserId: currentUserId,
                      isAccepting: mainState.isAccepting,
                      isCanceling: mainState.isCanceling,
                      isConfirmingProgress: mainState.isConfirmingProgress,
                      isReportingNotStarted: mainState.isReportingNotStarted,
                      isLatestOrder: isLatestOrder,
                      onAcceptPrice: () =>
                          pageNotifier.onAcceptOrderPrice(context),
                      onCancelOrder: () => pageNotifier.onCancelOrder(context),
                      onProposePrice: () =>
                          pageNotifier.onSetOrderPrice(context, price),
                      onChatUser: () => mainNotifier.enterUserChatPage(context,
                          username, profileImage, false, details?.phoneNumber),
                      onViewDisputeThread: () =>
                          mainNotifier.enterDisputeThreadPage(context, false),
                      onConfirmInProgress: () =>
                          pageNotifier.onConfirmInProgress(context),
                      onServiceHasStarted: () =>
                          pageNotifier.onServiceHasStarted(context),
                    ),
                    PosterProfileAndContactLayout(
                      userType: details?.serviceAgentNoun ?? 'Vendor',
                      imageUrl: profileImage,
                      username: username,
                      showStatus: !isLoading,
                      showContactIcons: !isOnHold,
                      status: status,
                      isCurrentUserCustomer: order.isCurrentUserCustomer,
                      isOnHold: isOnHold,
                      statusDateChanged: statusDateChanged,
                      chatCount: unreadChatCount,
                      averageRating: details?.vendorAverageRating,
                      onChatUser: () => mainNotifier.enterUserChatPage(context,
                          username, profileImage, false, details?.phoneNumber),
                      onCallUser: () => mainNotifier.showCallUserModal(
                          context, username, details?.phoneNumber),
                      onTapProfile: () =>
                          pageNotifier.onTapVendorProfile(context),
                    ),
                    if (status.isCompleted && !(details?.hasReviewed ?? true))
                      ReviewLayout(
                        onReviewOrder: () =>
                            pageNotifier.onReviewOrder(context),
                      ),
                    TaskDescriptionLayout(
                      title: details?.requestMessage ??
                          (isLoading ? null : 'No description'),
                      onEdit: status.isPending || status.isCreated
                          ? () => pageNotifier.onEditOrder(context)
                          : null,
                    ),
                    TaskDateAndTimeLayout(order.createdOn),
                    TaskLocationLayout(
                      title: 'My Location',
                      address: details?.customerAddress,
                      onOpenMaps: () => mainNotifier
                          .openUserAddressOnMap(details!.customerAddress),
                    ),
                    // Show price items
                    if (details?.priceItems != null &&
                        details!.priceItems!.isNotEmpty)
                      PriceItemsLayout(priceItems: details?.priceItems),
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
                      ),

                    if ((details?.fileUris ?? []).isNotEmpty)
                      AttachedImagesLayout(
                        imagesUrl: details!.fileUris,
                        imageGridIsExpanded: mainState.imageGridIsExpanded,
                        toggleImageGridExpansion:
                            mainNotifier.toggleImageGridExpansion,
                      ),
                    CancelEditAndReportAProblemLayout(
                      isCanceling: mainState.isCanceling,
                      isVendorPossiblyAwol:
                          details?.isVendorPossiblyAwol ?? false,
                      isOnHold: isOnHold,
                      status: status,
                      onEdit: status.isPending || status.isCreated
                          ? () => pageNotifier.onEditOrder(context)
                          : null,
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
            // Show info when customer indicated they will need material cost (only for Accepted or PendingStartConfirmation status)
            if (details != null &&
                details!.requiresMaterialCost == true &&
                (details!.status == RegularOrderStatus.$Accepted ||
                    details!.status == RegularOrderStatus.$PendingStartConfirmation))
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
                    color: epicBlueSecondary,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: epicBlue.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: epicBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(
                          Icons.info_outline_rounded,
                          color: epicBlue,
                          size: 20.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'You indicated that materials will be needed during the process of this work',
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: Colors.black.withOpacity(0.7),
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            // Show material cost info banner when vendor has requested material cost
            if (details != null &&
                details!.status == RegularOrderStatus.$Started &&
                details!.materialCostRequestedAmount != null &&
                details!.materialCostRequestedAmount! > 0 &&
                (details!.materialCostDisbursedAmount == null ||
                    details!.materialCostDisbursedAmount == 0))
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
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: Colors.orange.shade200,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade100,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(
                          Icons.build_circle,
                          color: Colors.orange.shade700,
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
                              'Material Cost Payment Required',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0E0E0E),
                              ),
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Your vendor needs ₦${details!.materialCostRequestedAmount!.toStringAsFixed(0)} for materials',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: Colors.black.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            CustomerActionButtonsLayout(
              details: details,
              isLoading: mainState.isMarking,
              onMakePayment: () => pageNotifier.onMakePayment(context),
              onWhereIsMyVendor: () =>
                  pageNotifier.onWhereIsMyVendor(context, username),
              onProposeCounterOffer: () => pageNotifier.onNegotiatePriceItems(context),
              onAcceptOffer: () => pageNotifier.onAcceptPriceItems(context),
              onPayMaterialCost: () {
                print('🟢 Pay Material Cost callback invoked from page');
                pageNotifier.onPayMaterialCost(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
