import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../components/app_buttons.dart';
import '../../../../../../components/chat_button.dart';
import '../../../../../../components/spinner.dart';
import '../../../../../../constants/color_constants.dart';
import '../../../../../../core/extensions/num.dart';
import '../../../../../../data/enums.dart';
import '../../../../../data/models/orders.dart';
import '../../../../../data/models/service.dart';
import '../../../../../data/network/api_services/services.dart';
import '../../../../../pages/vendors/page.dart';
import '../../../../order_details/components/animated_status_banner_wrapper.dart';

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

class CustomerOrderStatusLayout extends StatelessWidget {
  const CustomerOrderStatusLayout({
    super.key,
    required this.details,
    required this.order,
    required this.username,
    required this.isAccepting,
    required this.isCanceling,
    required this.isConfirmingProgress,
    required this.isReportingNotStarted,
    required this.currentUserId,
    required this.onAcceptPrice,
    required this.onCancelOrder,
    required this.onProposePrice,
    required this.onChatUser,
    required this.onConfirmInProgress,
    required this.onServiceHasStarted,
    required this.onViewDisputeThread,
    this.isLatestOrder = true,
  });

  final CustomerOrderDetails? details;
  final RegularOrder order;
  final bool isLatestOrder;
  final String username;
  final bool isAccepting;
  final bool isCanceling;
  final bool isConfirmingProgress;
  final bool isReportingNotStarted;
  final String currentUserId;
  final VoidCallback onAcceptPrice;
  final VoidCallback onCancelOrder;
  final VoidCallback onProposePrice;
  final VoidCallback onChatUser;
  final VoidCallback onConfirmInProgress;
  final VoidCallback onServiceHasStarted;
  final VoidCallback onViewDisputeThread;

  @override
  Widget build(BuildContext context) {
    late final Text body;
    Color color = epicBlue;
    Color? bgColor;
    Widget base = .0.verticalSpace;
    IconData? icon;

    final details = this.details;

    if (details == null) return const SizedBox.shrink();

    switch (details.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Available:
        return AnimatedStatusBannerWrapper(
          icon: Icons.hourglass_bottom_rounded,
          color: epicBlue,
          bgColor: epicBlueSecondary,
          crossAxisAlignment: CrossAxisAlignment.start,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Request Pending',
                style: TextStyle(
                  fontSize: 16.spMin,
                  fontWeight: FontWeight.w700,
                  color: epicBlue,
                ),
              ),
              SizedBox(height: 4.h),
              Text.rich(
                TextSpan(
                  text: 'Waiting for ',
                  children: <InlineSpan>[
                    _BoldTextSpan(username),
                    const TextSpan(text: ' to accept your request.'),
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
                'You\'ll get a notification once they respond.',
                style: TextStyle(
                  fontSize: 13.5.spMin,
                  color: Colors.black.withValues(alpha: 0.65),
                  height: 1.3,
                ),
              ),
            ],
          ),
        );

      case RegularOrderStatus.$Accepted:
        // Price has not been set by the vendor.
        if (details.price == null) {
          return AnimatedStatusBannerWrapper(
            icon: Icons.check_circle_rounded,
            color: epicBlue,
            bgColor: epicBlueSecondary,
            crossAxisAlignment: CrossAxisAlignment.center,
            body: Column(
              children: <Widget>[
                SizedBox(height: 4.h),
                
                // Main message with enhanced styling
                Text(
                  'Request Accepted! 🎉',
                  style: TextStyle(
                    fontSize: 18.spMin,
                    fontWeight: FontWeight.w700,
                    color: epicBlue,
                  ),
                ),
                
                SizedBox(height: 8.h),
                
                Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      _BoldTextSpan(username),
                      const TextSpan(
                        text: ' accepted your request. They\'ll set a price when ready.',
                      )
                    ],
                  ),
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
            action: ChatButton(
              username: username,
              onPressed: onChatUser,
            ),
          );
        }

        /// Price has been acknowledged by
        /// either the customer or the vendor.
        else if (details.priceAgreed) {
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
                      children: <InlineSpan>[
                        _BoldTextSpan(username),
                        const TextSpan(text: ' agreed to your price of '),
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
                      text: 'You agreed to the price of ',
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
                        const TextSpan(text: ' set by '),
                        _BoldTextSpan(username),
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
                  'They\'ll mark as in-progress once they arrive.',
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

        /// Customer proposed a price of their choice,
        /// negotiated the price previously set by the vendor.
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
                Text.rich(
                  TextSpan(
                    text: 'Waiting for ',
                    children: <InlineSpan>[
                      _BoldTextSpan(username),
                      const TextSpan(text: ' to review and respond.'),
                    ],
                  ),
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

        /// Price has been set by vendor and
        /// needs acknowledgement by the customer.
        else {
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
                    children: <InlineSpan>[
                      _BoldTextSpan(username),
                      const TextSpan(text: ' set the price to '),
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
                  'Accept or propose a new price.',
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
            ),
          );
        }
      case RegularOrderStatus.$PendingStartConfirmation:
        color = Colors.amber;
        final canDisable =
            isCanceling || isReportingNotStarted || isConfirmingProgress;

        if (details.startAgreed == false && !details.startAgreementReinitiated) {
          return AnimatedStatusBannerWrapper(
            icon: Icons.hourglass_top_rounded,
            color: Colors.amber,
            crossAxisAlignment: CrossAxisAlignment.start,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Service Not Started',
                  style: TextStyle(
                    fontSize: 16.spMin,
                    fontWeight: FontWeight.w700,
                    color: Colors.amber.shade800,
                  ),
                ),
                SizedBox(height: 4.h),
                Text.rich(
                  TextSpan(
                    text: 'You indicated that the service has not started.',
                    style: TextStyle(
                      fontSize: 14.spMin,
                      color: Colors.black.withValues(alpha: 0.7),
                      height: 1.3,
                    ),
                  ),
                ),
                SizedBox(height: 2.h),
                Text.rich(
                  TextSpan(
                    text: 'Waiting for ',
                    children: <InlineSpan>[
                      _BoldTextSpan(username),
                      const TextSpan(text: ' to begin.'),
                    ],
                  ),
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
        } else {
          return AnimatedStatusBannerWrapper(
            icon: Icons.warning_rounded,
            color: Colors.amber,
            crossAxisAlignment: CrossAxisAlignment.start,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Confirm Service Start',
                  style: TextStyle(
                    fontSize: 16.spMin,
                    fontWeight: FontWeight.w700,
                    color: Colors.amber.shade800,
                  ),
                ),
                SizedBox(height: 4.h),
                Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      _BoldTextSpan(username),
                      TextSpan(
                        text: ' has ${details.startAgreementReinitiated ? 're-' : ''}indicated that work has started.',
                      ),
                    ],
                  ),
                  style: TextStyle(
                    fontSize: 14.spMin,
                    color: Colors.black.withValues(alpha: 0.7),
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  'Please confirm if the service has actually started. This helps ensure transparency for both parties.',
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
                      onTap: canDisable ? null : onConfirmInProgress,
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        alignment: Alignment.center,
                        child: isConfirmingProgress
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
                                    'Confirm In Progress',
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
                if (true) ...[
                  SizedBox(height: 8.h),
                  OutlinedButton.icon(
                    onPressed: canDisable ? null : onServiceHasStarted,
                    icon: isReportingNotStarted
                        ? SizedBox(
                            height: 14.h,
                            width: 14.w,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.w,
                              color: Colors.grey.shade600,
                            ),
                          )
                        : Icon(
                            Icons.close_rounded,
                            size: 17.sp,
                          ),
                    label: const Text("Service Hasn't Started"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.grey.shade700,
                      side: BorderSide(color: Colors.grey.shade300, width: 1.5),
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
      case RegularOrderStatus.$Started:
        if (details.dispute != null) {
          color = Colors.amber;
          icon = Icons.warning;
          body = Text.rich(
            TextSpan(
              children: <InlineSpan>[
                _BoldTextSpan('The job is on hold.'),
                const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
                TextSpan(
                  text: currentUserId == details.dispute!.createdById
                      ? 'You reported an issue with this order. An admin will join the chat shortly to help resolve it.'
                      : 'This order has a reported issue. An admin is being notified to assist in resolution.',
                ),
              ],
            ),
          );

          base = AppButton.outlinedPrimary(
            onPressed: onViewDisputeThread,
            text: 'View Dispute Thread',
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
                Text.rich(
                  TextSpan(
                    children: <InlineSpan>[
                      _BoldTextSpan(username),
                      const TextSpan(text: ' is working on your order.'),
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
                  'You\'ll be notified when the job is completed.',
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
        body = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              _BoldTextSpan('Work completed! 🎉'),
              const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
              const TextSpan(
                text: 'The vendor has finished the job. '
                    'Please review the work and make payment.',
              ),
            ],
          ),
        );
      case RegularOrderStatus.$Completed:
        if (!details.hasReviewed) return const SizedBox.shrink();
        color = const Color(0xFF059669);
        bgColor = const Color(0xFFD1FAE5);
        icon = Icons.check_circle_rounded;
        body = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              _BoldTextSpan('Order completed successfully! ✓'),
              const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
              const TextSpan(
                text: 'Thank you for using NaborGo. '
                    'Your payment has been processed and the vendor has been paid.',
              ),
            ],
          ),
        );
      case RegularOrderStatus.$Rejected:
      case RegularOrderStatus.$Cancelled:
        color = Colors.red;
        final isPostOrder = order.postId != null;
        
        // Check if order was cancelled within last 24 hours and is the latest order
        final cancelledAt = order.statusDateChanged;
        final hoursSinceCancellation = DateTime.now().difference(cancelledAt).inHours;
        final showRecommendation = hoursSinceCancellation < 24 && isLatestOrder;
        
        body = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text: '${details.cancelledByCurrentUser ? 'You' : isPostOrder ? 'The helper' : 'The vendor'}'
                    ' canceled your ${isPostOrder ? 'post' : 'request'}.',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: pryRed,
                ),
              ),
              if (showRecommendation) ...[
                const TextSpan(
                  text: '\nNeed help? ',
                ),
                TextSpan(
                  text: isPostOrder ? 'Re-post your request' : 'Request a new vendor',
                  style: const TextStyle(
                    color: Colors.blue,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.blue,
                  ),
                  recognizer: TapGestureRecognizer()
                    ..onTap = () async {
                      if (isPostOrder) {
                        // Navigate back to home screen for post orders
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      } else {
                        // For regular orders, search for the service and navigate to vendors list
                        final serviceName = details.serviceName;
                        if (serviceName != null) {
                          // Show loading dialog
                          showSpinnerDialog(context, canPop: false);
                          
                          try {
                            // Search for the service by name
                            final response = await ServicesController.getServices(
                              searchTerm: serviceName,
                              pageSize: 10,
                            );
                            
                            // Find exact match or first match
                            final service = response.services.firstWhere(
                              (s) => s.name.toLowerCase() == serviceName.toLowerCase(),
                              orElse: () => response.services.isNotEmpty 
                                ? response.services.first 
                                : throw Exception('Service not found'),
                            );
                            
                            // Close loading dialog and navigate to vendors list
                            if (context.mounted) {
                              Navigator.of(context).pop(); // Close spinner
                              Navigator.of(context).pushNamed(
                                VendorsPage.routeName,
                                arguments: service,
                              );
                            }
                          } catch (e) {
                            // Close loading dialog and navigate to home screen on error
                            if (context.mounted) {
                              Navigator.of(context).pop(); // Close spinner
                              Navigator.of(context).popUntil((route) => route.isFirst);
                            }
                          }
                        } else {
                          // If no service name, navigate to home screen
                          Navigator.of(context).popUntil((route) => route.isFirst);
                        }
                      }
                    },
                ),
                const TextSpan(
                  text: '.',
                ),
              ],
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
