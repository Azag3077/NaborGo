import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../components/app_buttons.dart';
import '../../../../../../constants/color_constants.dart';
import '../../../../../../core/extensions/num.dart';
import '../../../../../../data/enums.dart';
import '../../../../../components/price.dart';
import '../../../../../data/models/orders.dart';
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
  });

  final CustomerOrderDetails? details;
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
        color = epicBlue;
        bgColor = epicBlueSecondary;
        icon = Icons.hourglass_bottom_rounded;
        body = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              const TextSpan(text: 'Waiting for '),
              _BoldTextSpan(username),
              const TextSpan(text: ' to accept your request'),
              const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
              const TextSpan(
                text: 'You\'ll get a notification once they respond.',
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
            action: Container(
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
              width: double.infinity,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onChatUser,
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_rounded,
                          color: Colors.white,
                          size: 18.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Chat with $username',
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
          );
        }

        /// Price has been acknowledged by
        /// either the customer or the vendor.
        else if (details.priceAgreed) {
          body = Text.rich(
            TextSpan(
              children: <InlineSpan>[
                if (details.priceLastProposedByCurrentUser) ...[
                  _BoldTextSpan(username),
                  const TextSpan(
                      text: ' has agreed to your proposed price of '),
                  PricePillSpan(details.price!.toPrice()),
                ] else ...[
                  const TextSpan(text: 'You have agreed to the price of '),
                  PricePillSpan(details.price!.toPrice()),
                  const TextSpan(text: ' set by the '),
                  _BoldTextSpan(username),
                ],
                const TextSpan(
                  text: '. They\'ll mark the order as in-progress '
                      'once they arrive/start the job.',
                ),
              ],
            ),
          );
          base = AppButton.outlinedPrimary(
            onPressed: onChatUser,
            text: 'Chat with $username',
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
            action: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: epicBlue,
                  width: 1.5,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onChatUser,
                  borderRadius: BorderRadius.circular(12.r),
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_rounded,
                          color: epicBlue,
                          size: 18.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Chat with $username',
                          style: TextStyle(
                            color: epicBlue,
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
                      PricePillSpan(details.price!.toPrice()),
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

        if (details.startAgreed == false) {
          icon = Icons.hourglass_top_rounded;
          body = Text.rich(
            TextSpan(
              text: "You indicated that the service hasn't started yet. "
                  'We\'re wait for the vendor to begin. You can ',
              children: <InlineSpan>[
                TextSpan(
                  text: 'cancel',
                  style: TextStyle(color: pryRed),
                  recognizer: TapGestureRecognizer()..onTap = onCancelOrder,
                ),
                const TextSpan(text: ' the order or wait.'),
              ],
            ),
          );

          base = Row(
            spacing: 8.0.w,
            children: <Widget>[
              Expanded(
                child: AppButton.outlinedError(
                  onPressed: canDisable ? null : onCancelOrder,
                  isLoading: isCanceling,
                  text: 'Cancel order',
                ),
              ),
              Expanded(
                child: AppButton.outlinedPrimary(
                  onPressed: canDisable ? null : onChatUser,
                  padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                  text: 'Chat with $username',
                ),
              ),
            ],
          );
        } else {
          icon = Icons.warning;
          body = Text.rich(
            TextSpan(
              children: <InlineSpan>[
                _BoldTextSpan(
                  'The vendor has '
                  '${details.startAgreementReinitiated ? 're-' : ''}marked '
                  'this order as In-Progress.',
                ),
                const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
                const TextSpan(
                  text: 'Please confirm if the service has indeed started. '
                      'This helps us ensure a fair and secure for both parties.',
                ),
              ],
            ),
          );

          base = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppButton.filled(
                onPressed: canDisable ? null : onConfirmInProgress,
                isLoading: isConfirmingProgress,
                text: 'Confirm In Progress',
              ),

              ///
              if (!details.startAgreementReinitiated)
                AppButton.outlined(
                  onPressed: canDisable ? null : onServiceHasStarted,
                  isLoading: isReportingNotStarted,
                  borderColor: Colors.grey.shade300,
                  foregroundColor: Colors.blueGrey.shade600,
                  backgroundColor: const Color(0xFFF1F1F1),
                  text: "Service Hasn't Started",
                ),

              Row(
                spacing: 8.0.w,
                children: <Widget>[
                  Expanded(
                    child: AppButton.outlinedError(
                      onPressed: canDisable ? null : onCancelOrder,
                      isLoading: isCanceling,
                      text: 'Cancel order',
                    ),
                  ),
                  Expanded(
                    child: AppButton.outlinedPrimary(
                      onPressed: canDisable ? null : onChatUser,
                      padding: EdgeInsets.symmetric(horizontal: 12.0.w),
                      text: 'Chat with $username',
                    ),
                  ),
                ],
              ),
            ],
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
          color = const Color(0xFF30734B);
          bgColor = const Color(0xFFDAF5E1);
          icon = Icons.play_circle;
          body = Text.rich(
            TextSpan(
              children: <InlineSpan>[
                _BoldTextSpan('Your job is now in progress.'),
                const TextSpan(text: '\n\n', style: TextStyle(height: .3)),
                _BoldTextSpan(username),
                const TextSpan(text: ' started cleaning at 135 pm'),
              ],
            ),
          );

          base = AppButton.outlinedPrimary(
            onPressed: onChatUser,
            text: 'Chat with $username',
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
                text: 'Thank you for using Naborgo. '
                    'Your payment has been processed and the vendor has been paid.',
              ),
            ],
          ),
        );
      case RegularOrderStatus.$Rejected:
      case RegularOrderStatus.$Cancelled:
        color = Colors.red;
        body = Text.rich(
          TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text: '${details.cancelledByCurrentUser ? 'You' : 'The vendor'}'
                    ' canceled your request.\n',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: pryRed,
                ),
              ),
              const TextSpan(
                text: 'You may choose another '
                    'vendor or re-post your request.',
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
