import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../components/chat_button.dart';
import '../../../../../../constants/color_constants.dart';
import '../../../../../../core/extensions/num.dart';
import '../../../../../../data/enums.dart';
import '../../../../../data/models/orders.dart';
import '../../../../order_details/components/animated_status_banner_wrapper.dart';

class VendorOrderStatusLayout extends StatelessWidget {
  const VendorOrderStatusLayout({
    super.key,
    required this.details,
    required this.username,
    required this.currentUserId,
    required this.isAccepting,
    required this.isDeclining,
    required this.isMarkingInProgress,
    required this.onAcceptPrice,
    required this.onDeclineOrder,
    required this.onAcceptOrder,
    required this.onProposePrice,
    required this.onChatUser,
    required this.onMarkInProgress,
    required this.onViewDisputeThread,
    this.priceItemsKey,
  });

  final VendorOrderDetails details;
  final String username;
  final String currentUserId;
  final bool isAccepting;
  final bool isDeclining;
  final bool isMarkingInProgress;
  final VoidCallback onAcceptPrice;
  final VoidCallback onAcceptOrder;
  final VoidCallback onDeclineOrder;
  final VoidCallback onProposePrice;
  final VoidCallback onChatUser;
  final VoidCallback onMarkInProgress;
  final VoidCallback onViewDisputeThread;
  final GlobalKey? priceItemsKey;

  @override
  Widget build(BuildContext context) {
    late final Text body;
    Color color = epicBlue;
    Color? bgColor;
    Widget base = 0.verticalSpace;
    IconData? icon;

    switch (details.status) {
      // switch (RegularOrderStatus.$Started) {
      case RegularOrderStatus.$Created:
        // If price items exist, show Accept/Decline in status banner
        if (details.priceItems != null && details.priceItems!.isNotEmpty) {
          // Calculate total from price items
          final total = details.priceItems!.fold<num>(
            0,
            (sum, item) => sum + ((item['total'] as num?) ?? 0),
          );
          
          // Only show Accept/Decline when customer proposed
          if (!details.priceLastProposedByCurrentUser) {
            return AnimatedStatusBannerWrapper(
              icon: Icons.handshake_rounded,
              color: epicBlue,
              bgColor: epicBlueSecondary,
              crossAxisAlignment: CrossAxisAlignment.start,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Price Negotiation',
                    style: TextStyle(
                      fontSize: 16.spMin,
                      fontWeight: FontWeight.w700,
                      color: epicBlue,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            children: <InlineSpan>[
                              TextSpan(
                                  text: details.lastNegotiatedByUserId != null
                                      ? 'The customer has proposed pricing. Review the details below.'
                                      : 'A pricing proposal has been made. Review the details below.'),
                            ],
                          ),
                          style: TextStyle(
                            fontSize: 14.spMin,
                            color: Colors.black.withValues(alpha: 0.7),
                            height: 1.3,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      // Compact total price with tap to view details
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            if (priceItemsKey?.currentContext != null) {
                              Scrollable.ensureVisible(
                                priceItemsKey!.currentContext!,
                                duration: const Duration(milliseconds: 400),
                                curve: Curves.easeInOutCubic,
                                alignment: 0.15,
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(8.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 10.w, vertical: 6.h),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8.r),
                              border: Border.all(
                                color: epicBlue.withValues(alpha: 0.3),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: epicBlue.withValues(alpha: 0.08),
                                  blurRadius: 4.r,
                                  offset: Offset(0, 2.h),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.visibility_outlined,
                                  size: 14.sp,
                                  color: epicBlue,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  total.toPrice(),
                                  style: TextStyle(
                                    fontSize: 14.spMin,
                                    fontWeight: FontWeight.w700,
                                    color: epicBlue,
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 16.sp,
                                  color: epicBlue.withValues(alpha: 0.6),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              action: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12.r),
                      gradient: LinearGradient(
                        colors: [epicBlue, const Color(0xFF0B5AB8)],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: epicBlue.withValues(alpha: 0.25),
                          offset: Offset(0, 3.h),
                          blurRadius: 8.r,
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: isDeclining ? null : onAcceptOrder,
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          alignment: Alignment.center,
                          child: isAccepting
                              ? SizedBox(
                                  height: 18.h,
                                  width: 18.w,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5.w,
                                    color: Colors.white,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      color: Colors.white,
                                      size: 18.sp,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      'Accept Offer',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 15.spMin,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  OutlinedButton.icon(
                    onPressed: isAccepting ? null : onDeclineOrder,
                    icon: isDeclining
                        ? SizedBox(
                            height: 14.h,
                            width: 14.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.w,
                              color: pryRed,
                            ),
                          )
                        : Icon(
                            Icons.close_rounded,
                            size: 17.sp,
                          ),
                    label: const Text('Decline'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: pryRed,
                      side: BorderSide(color: pryRed, width: 1.5),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else {
            // Vendor proposed, waiting for customer
            return AnimatedStatusBannerWrapper(
              icon: Icons.handshake_rounded,
              color: epicBlue,
              bgColor: epicBlueSecondary,
              crossAxisAlignment: CrossAxisAlignment.start,
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Price Negotiation',
                    style: TextStyle(
                      fontSize: 16.spMin,
                      fontWeight: FontWeight.w700,
                      color: epicBlue,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Waiting for the customer to respond to your pricing proposal.',
                    style: TextStyle(
                      fontSize: 14.spMin,
                      color: Colors.black.withValues(alpha: 0.7),
                      height: 1.3,
                    ),
                  ),
                ],
              ),
              action: null,
            );
          }
        }
        
        // No price items - show Accept/Decline for initial request
        return AnimatedStatusBannerWrapper(
          icon: Icons.notifications_active_rounded,
          color: epicBlue,
          bgColor: epicBlueSecondary,
          crossAxisAlignment: CrossAxisAlignment.start,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'New Service Request',
                style: TextStyle(
                  fontSize: 16.spMin,
                  fontWeight: FontWeight.w700,
                  color: epicBlue,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'The customer has requested your service.',
                style: TextStyle(
                  fontSize: 14.spMin,
                  color: Colors.black.withValues(alpha: 0.7),
                  height: 1.3,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'Accept to set your price or decline if not interested.',
                style: TextStyle(
                  fontSize: 13.5.spMin,
                  color: Colors.black.withValues(alpha: 0.65),
                  height: 1.3,
                ),
              ),
            ],
          ),
          action: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                  gradient: LinearGradient(
                    colors: [epicBlue, const Color(0xFF0B5AB8)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: epicBlue.withValues(alpha: 0.25),
                      offset: Offset(0, 3.h),
                      blurRadius: 8.r,
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: isDeclining ? null : onAcceptOrder,
                    borderRadius: BorderRadius.circular(12.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      alignment: Alignment.center,
                      child: isAccepting
                          ? SizedBox(
                              height: 18.h,
                              width: 18.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5.w,
                                color: Colors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.white,
                                  size: 18.sp,
                                ),
                                SizedBox(width: 6.w),
                                Text(
                                  'Accept Request',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15.spMin,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              OutlinedButton.icon(
                onPressed: isAccepting ? null : onDeclineOrder,
                icon: isDeclining
                    ? SizedBox(
                        height: 14.h,
                        width: 14.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.w,
                          color: pryRed,
                        ),
                      )
                    : Icon(
                        Icons.close_rounded,
                        size: 17.sp,
                      ),
                label: const Text('Decline'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: pryRed,
                  side: BorderSide(color: pryRed, width: 1.5),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ],
          ),
        );

      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Available:
        break;

      case RegularOrderStatus.$Accepted:

        /// Price has not been set by the vendor.
        if (details.price == null) {
          return AnimatedStatusBannerWrapper(
            icon: Icons.price_change_rounded,
            color: epicBlue,
            bgColor: epicBlueSecondary,
            crossAxisAlignment: CrossAxisAlignment.center,
            body: Column(
              children: <Widget>[
                SizedBox(height: 4.h),
                
                Text(
                  'Ready to Set Your Price',
                  style: TextStyle(
                    fontSize: 18.spMin,
                    fontWeight: FontWeight.w700,
                    color: epicBlue,
                  ),
                ),
                
                SizedBox(height: 8.h),
                
                Text(
                  'Set a price to begin the order. Chat with the customer if needed.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14.spMin,
                    color: Colors.black.withValues(alpha: 0.7),
                    height: 1.4,
                  ),
                ),
                
                SizedBox(height: 4.h),
              ],
            ),
            action: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    gradient: LinearGradient(
                      colors: [epicBlue, const Color(0xFF0B5AB8)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: epicBlue.withValues(alpha: 0.25),
                        offset: Offset(0, 3.h),
                        blurRadius: 8.r,
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onProposePrice,
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.price_change_rounded,
                              color: Colors.white,
                              size: 20.sp,
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              'Set Your Price',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 15.spMin,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                
                SizedBox(height: 8.h),
                
                OutlinedButton.icon(
                  onPressed: onChatUser,
                  icon: Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: 18.sp,
                  ),
                  label: Text('Chat with $username'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: epicBlue,
                    side: BorderSide(color: epicBlue, width: 1.5),
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        /// Price has been acknowledged by
        /// either the customer or the vendor.
        else if (details.priceAgreed || details.startAgreementReinitiated) {
          return AnimatedStatusBannerWrapper(
            icon: Icons.handshake_rounded,
            color: epicBlue,
            bgColor: epicBlueSecondary,
            crossAxisAlignment: CrossAxisAlignment.start,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Price Agreed',
                  style: TextStyle(
                    fontSize: 16.spMin,
                    fontWeight: FontWeight.w700,
                    color: epicBlue,
                  ),
                ),
                SizedBox(height: 4.h),
                if (details.priceLastProposedByCurrentUser)
                  Text.rich(
                    TextSpan(
                      text: 'Customer agreed: ',
                      children: <InlineSpan>[
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: epicBlue.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              details.price!.toPrice(),
                              style: TextStyle(
                                fontSize: 13.5.spMin,
                                fontWeight: FontWeight.w700,
                                color: epicBlue,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    style: TextStyle(
                      fontSize: 14.spMin,
                      color: Colors.black.withValues(alpha: 0.7),
                      height: 1.3,
                    ),
                  )
                else
                  Text.rich(
                    TextSpan(
                      text: 'You agreed: ',
                      children: <InlineSpan>[
                        WidgetSpan(
                          alignment: PlaceholderAlignment.middle,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: epicBlue.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              details.price!.toPrice(),
                              style: TextStyle(
                                fontSize: 13.5.spMin,
                                fontWeight: FontWeight.w700,
                                color: epicBlue,
                              ),
                            ),
                          ),
                        ),
                        const TextSpan(text: '.'),
                      ],
                    ),
                    style: TextStyle(
                      fontSize: 14.spMin,
                      color: Colors.black.withValues(alpha: 0.7),
                      height: 1.3,
                    ),
                  ),
                SizedBox(height: 2.h),
                Text(
                  'Start the order soon to avoid cancellation.',
                  style: TextStyle(
                    fontSize: 13.5.spMin,
                    color: Colors.black.withValues(alpha: 0.65),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          );
        }

        /// Vendor proposed a price of their choice,
        /// rejected the price previously set by the Customer.
        else if (details.priceLastProposedByCurrentUser) {
          return AnimatedStatusBannerWrapper(
            icon: Icons.hourglass_bottom_rounded,
            color: epicBlue,
            bgColor: epicBlueSecondary,
            crossAxisAlignment: CrossAxisAlignment.start,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Price Proposal Sent',
                  style: TextStyle(
                    fontSize: 16.spMin,
                    fontWeight: FontWeight.w700,
                    color: epicBlue,
                  ),
                ),
                SizedBox(height: 4.h),
                Text.rich(
                  TextSpan(
                    text: 'You proposed a new price of ',
                    children: <InlineSpan>[
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: epicBlue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            details.price!.toPrice(),
                            style: TextStyle(
                              fontSize: 13.5.spMin,
                              fontWeight: FontWeight.w700,
                              color: epicBlue,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 14.spMin,
                    color: Colors.black.withValues(alpha: 0.7),
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Waiting for the customer to review and respond.',
                  style: TextStyle(
                    fontSize: 13.5.spMin,
                    color: Colors.black.withValues(alpha: 0.65),
                    height: 1.3,
                  ),
                ),
              ],
            ),
            action: ChatButton(
              username: username,
              onPressed: onChatUser,
            ),
          );
        }

        /// Customer made final counter-offer (negotiation finalized), vendor must accept or decline
        else if (!details.priceLastProposedByCurrentUser && details.negotiationFinalized == true && details.price != null) {
          return AnimatedStatusBannerWrapper(
            icon: Icons.gavel_rounded,
            color: btnOutlineColor,
            bgColor: btnOutlineColor.withValues(alpha: 0.08),
            crossAxisAlignment: CrossAxisAlignment.start,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Final Price Proposal',
                  style: TextStyle(
                    fontSize: 16.spMin,
                    fontWeight: FontWeight.w700,
                    color: btnOutlineColor,
                  ),
                ),
                SizedBox(height: 4.h),
                Text.rich(
                  TextSpan(
                    text: 'Customer proposed a final price of ',
                    children: <InlineSpan>[
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: btnOutlineColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            details.price!.toPrice(),
                            style: TextStyle(
                              fontSize: 13.5.spMin,
                              fontWeight: FontWeight.w700,
                              color: btnOutlineColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 14.spMin,
                    color: Colors.black.withValues(alpha: 0.7),
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'This is the final negotiation round. Accept to proceed or decline the order.',
                  style: TextStyle(
                    fontSize: 13.5.spMin,
                    color: Colors.black.withValues(alpha: 0.65),
                    height: 1.3,
                  ),
                ),
              ],
            ),
            action: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    gradient: LinearGradient(
                      colors: [epicBlue, const Color(0xFF0B5AB8)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: epicBlue.withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isAccepting ? null : onAcceptPrice,
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                        child: isAccepting
                            ? SizedBox(
                                height: 18.h,
                                width: 18.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5.w,
                                  color: Colors.white,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: Colors.white,
                                    size: 18.sp,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'Accept Price',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.spMin,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                OutlinedButton.icon(
                  onPressed: isAccepting ? null : onDeclineOrder,
                  icon: isDeclining
                      ? SizedBox(
                          height: 14.h,
                          width: 14.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.w,
                            color: pryRed,
                          ),
                        )
                      : Icon(
                          Icons.close_rounded,
                          size: 17.sp,
                        ),
                  label: const Text('Decline Order'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: pryRed,
                    side: BorderSide(color: pryRed, width: 1.5),
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        /// Customer proposed a price and vendor needs to accept.
        else {
          // Check if negotiation finalized to hide negotiate button
          final canNegotiate = !(details.negotiationFinalized ?? false);
          
          return AnimatedStatusBannerWrapper(
            icon: Icons.sell_rounded,
            color: epicBlue,
            bgColor: epicBlueSecondary,
            crossAxisAlignment: CrossAxisAlignment.start,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Price Set',
                  style: TextStyle(
                    fontSize: 16.spMin,
                    fontWeight: FontWeight.w700,
                    color: epicBlue,
                  ),
                ),
                SizedBox(height: 4.h),
                Text.rich(
                  TextSpan(
                    text: 'The customer set the price to ',
                    children: <InlineSpan>[
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: epicBlue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            details.price!.toPrice(),
                            style: TextStyle(
                              fontSize: 13.5.spMin,
                              fontWeight: FontWeight.w700,
                              color: epicBlue,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 14.spMin,
                    color: Colors.black.withValues(alpha: 0.7),
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  canNegotiate ? 'Accept or propose a new price.' : 'Accept the price to proceed.',
                  style: TextStyle(
                    fontSize: 13.5.spMin,
                    color: Colors.black.withValues(alpha: 0.65),
                    height: 1.3,
                  ),
                ),
              ],
            ),
            action: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    gradient: LinearGradient(
                      colors: [epicBlue, const Color(0xFF0B5AB8)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: epicBlue.withValues(alpha: 0.25),
                        offset: Offset(0, 2.h),
                        blurRadius: 6.r,
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isAccepting ? null : onAcceptPrice,
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 13.h),
                        alignment: Alignment.center,
                        child: isAccepting
                            ? SizedBox(
                                height: 18.h,
                                width: 18.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5.w,
                                  color: Colors.white,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: Colors.white,
                                    size: 18.sp,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'Accept',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.spMin,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
                if (canNegotiate) ...[
                  SizedBox(height: 8.h),
                  OutlinedButton.icon(
                    onPressed: isAccepting ? null : onProposePrice,
                    icon: Icon(
                      Icons.edit_rounded,
                      size: 17.sp,
                    ),
                    label: const Text('Negotiate'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: epicBlue,
                      side: BorderSide(color: epicBlue, width: 1.5),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        }

      case RegularOrderStatus.$PendingStartConfirmation:
        // Customer indicated service hasn't started
        if (details.startAgreed == false && !details.startAgreementReinitiated) {
          return AnimatedStatusBannerWrapper(
            icon: Icons.warning_rounded,
            color: pryRed,
            crossAxisAlignment: CrossAxisAlignment.start,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Customer Feedback',
                  style: TextStyle(
                    fontSize: 16.spMin,
                    fontWeight: FontWeight.w700,
                    color: pryRed,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'The customer reported that the service has not started yet.',
                  style: TextStyle(
                    fontSize: 14.spMin,
                    color: Colors.black.withValues(alpha: 0.7),
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'If you have already started, please re-mark as in-progress to update the customer and maintain transparency.',
                  style: TextStyle(
                    fontSize: 13.5.spMin,
                    color: Colors.black.withValues(alpha: 0.65),
                    height: 1.4,
                  ),
                ),
              ],
            ),
            action: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.r),
                    gradient: LinearGradient(
                      colors: [epicBlue, const Color(0xFF0B5AB8)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: epicBlue.withValues(alpha: 0.25),
                        offset: Offset(0, 3.h),
                        blurRadius: 8.r,
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: isMarkingInProgress ? null : onMarkInProgress,
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        alignment: Alignment.center,
                        child: isMarkingInProgress
                            ? SizedBox(
                                height: 18.h,
                                width: 18.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5.w,
                                  color: Colors.white,
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.play_circle_rounded,
                                    color: Colors.white,
                                    size: 18.sp,
                                  ),
                                  SizedBox(width: 6.w),
                                  Text(
                                    'Mark as In-Progress',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.spMin,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        
        // Default: waiting for customer confirmation
        return AnimatedStatusBannerWrapper(
          icon: Icons.pending_actions_rounded,
          color: Colors.amber,
          crossAxisAlignment: CrossAxisAlignment.start,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Waiting for Confirmation',
                style: TextStyle(
                  fontSize: 16.spMin,
                  fontWeight: FontWeight.w700,
                  color: Colors.amber.shade800,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                'Waiting for ${details.startAgreementReinitiated ? 're-' : ''}confirmation from customer.',
                style: TextStyle(
                  fontSize: 14.spMin,
                  color: Colors.black.withValues(alpha: 0.7),
                  height: 1.3,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                'The customer needs to confirm that you\'ve started.',
                style: TextStyle(
                  fontSize: 13.5.spMin,
                  color: Colors.black.withValues(alpha: 0.65),
                  height: 1.3,
                ),
              ),
            ],
          ),
          action: ChatButton(
            username: username,
            onPressed: onChatUser,
          ),
        );

      case RegularOrderStatus.$Started:
        if (details.dispute != null) {
          return AnimatedStatusBannerWrapper(
            icon: Icons.warning_rounded,
            color: Colors.amber,
            crossAxisAlignment: CrossAxisAlignment.start,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Job On Hold',
                  style: TextStyle(
                    fontSize: 16.spMin,
                    fontWeight: FontWeight.w700,
                    color: Colors.amber.shade800,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  currentUserId == details.dispute!.createdById
                      ? 'You reported an issue with this order.'
                      : 'This order has a reported issue.',
                  style: TextStyle(
                    fontSize: 14.spMin,
                    color: Colors.black.withValues(alpha: 0.7),
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'An admin will join the chat shortly to help resolve it.',
                  style: TextStyle(
                    fontSize: 13.5.spMin,
                    color: Colors.black.withValues(alpha: 0.65),
                    height: 1.3,
                  ),
                ),
              ],
            ),
            action: OutlinedButton.icon(
              onPressed: onViewDisputeThread,
              icon: Icon(
                Icons.forum_rounded,
                size: 17.sp,
              ),
              label: const Text('View Dispute Thread'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.amber.shade800,
                side: BorderSide(color: Colors.amber.shade600, width: 1.5),
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          );
        } else {
          return AnimatedStatusBannerWrapper(
            icon: Icons.play_circle_rounded,
            color: const Color(0xFF30734B),
            bgColor: const Color(0xFFDAF5E1),
            crossAxisAlignment: CrossAxisAlignment.start,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Job In Progress',
                  style: TextStyle(
                    fontSize: 16.spMin,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF30734B),
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'You\'re currently working on this order.',
                  style: TextStyle(
                    fontSize: 14.spMin,
                    color: Colors.black.withValues(alpha: 0.7),
                    height: 1.3,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  'Mark as complete when you finish the job.',
                  style: TextStyle(
                    fontSize: 13.5.spMin,
                    color: Colors.black.withValues(alpha: 0.65),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          );
        }

      case RegularOrderStatus.$AwaitingPayment:
        // color = Colors.amber;
        // icon = Icons.warning;
        // body = Text.rich(
        //   TextSpan(
        //     children: <InlineSpan>[
        //       _BoldTextSpan(
        //         'The customer has indicated that the '
        //         'service has not started, despite your claim.',
        //       ),
        //       const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
        //       const TextSpan(
        //         text: 'If this was a mistake, please reach out to '
        //             'the customer to resolve it. Otherwise, this '
        //             'order may be canceled soon. If you haven’t '
        //             'arrived at the customer’s location yet, '
        //             'please do so and restart the order properly.',
        //       ),
        //     ],
        //   ),
        // );
        color = const Color(0xFF30734B);
        bgColor = const Color(0xFFDAF5E1);
        icon = Icons.play_circle;
        body = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              _BoldTextSpan('You\'ve marked the job as completed.'),
              const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
              const TextSpan(
                  text: 'We\'re currently waiting for '
                      'the customer to make a payment.'
                  // text: 'Please review the service and proceed '
                  //     'with payment if everything is in order',
                  ),
            ],
          ),
        );

      case RegularOrderStatus.$Completed:
        color = const Color(0xFF059669);
        bgColor = const Color(0xFFD1FAE5);
        icon = Icons.check_circle_rounded;
        body = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              _BoldTextSpan('Order completed successfully! ✓'),
              const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
              const TextSpan(
                text: 'Great work! Payment has been confirmed and '
                    'transferred to your account.',
              ),
            ],
          ),
        );

      case RegularOrderStatus.$Rejected:
        color = Colors.red;
        body = Text(
          'You rejected your request.\n',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: pryRed,
          ),
        );

      case RegularOrderStatus.$Cancelled:
        color = Colors.red;
        body = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text: '${details.cancelledByCurrentUser ? 'You' : 'The customer'}'
                    ' canceled your request.',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: pryRed,
                ),
              ),
            ],
          ),
        );
    }

    return AnimatedStatusBannerWrapper(
      icon: icon ?? Icons.info,
      color: color,
      bgColor: bgColor,
      body: body,
      action: base,
    );
  }
}

class _BoldTextSpan extends WidgetSpan {
  _BoldTextSpan(String text)
      : super(
          alignment: PlaceholderAlignment.middle,
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        );
}
