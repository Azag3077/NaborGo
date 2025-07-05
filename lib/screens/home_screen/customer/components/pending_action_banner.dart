import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../components/buttons.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/order_pending_action.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../pages/post_order_details/regular/components/banner.dart';

class PendingActionBanner extends StatelessWidget {
  final OrderPendingAction order;
  final VoidCallback onViewOrder;

  const PendingActionBanner({
    super.key,
    required this.order,
    required this.onViewOrder,
  });

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: AnimatedAlertBanner(
        duration: const Duration(milliseconds: 400),
        borderRadius: BorderRadius.circular(16.0.r),
        child: Padding(
          //padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 12.0.h),
          padding: EdgeInsets.fromLTRB(16.0.w, 0, 16.0.w, 12.0.h),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0.r),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 8,
                  spreadRadius: 1,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            padding: EdgeInsets.all(10.0.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _buildStatusIcon(),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(_titleText, style: Work4MeTextStyle.body2SemiBold),
                      SizedBox(height: 8.h),
                      Text(_descriptionText, style: Work4MeTextStyle.body3Regular.copyWith(fontSize: 13.sp, color: Colors.grey.shade700)),
                      SizedBox(height: 8.h),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 150.w),
                          child: CustomFilledButton(
                            text: 'View Order',
                            onPressed: onViewOrder,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // TITLE
  String get _titleText {
    switch (order.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Available:
        return 'Waiting for Vendor';

      case RegularOrderStatus.$Accepted:
        if (order.postId == null){
          if (order.priceAgreed == true) {
            return 'Price Accepted';
          } else if (order.lastNegotiatedUserId == 'currentUserId') {
            return 'Waiting for Vendor Price';
          } else {
            return 'Vendor Proposed Price';
          }
        }
        else{
          return '';
        }

      case RegularOrderStatus.$PendingStartConfirmation:
        return 'Confirm Start';

      case RegularOrderStatus.$Started:
        return 'Work In Progress';

      case RegularOrderStatus.$AwaitingPayment:
        return 'Awaiting Payment';

      case RegularOrderStatus.$Completed:
        return 'Order Completed';

      case RegularOrderStatus.$Rejected:
        return 'Order Rejected';

      case RegularOrderStatus.$Cancelled:
        return 'Order Cancelled';
    }
  }

  // DESCRIPTION
  String get _descriptionText {
    switch (order.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Created:
        return 'Waiting for the vendor to accept your order.';

      case RegularOrderStatus.$Accepted:
        if (order.priceAgreed == true) {
          return 'You and vendor have agreed on the price.';
        } else if (order.lastNegotiatedUserId == 'currentUserId') {
          return 'You submitted your offer. Waiting for vendor response.';
        } else {
          return 'Vendor has proposed a new price. Please review and respond.';
        }

      case RegularOrderStatus.$PendingStartConfirmation:
        return 'Vendor has requested to start. Please confirm to begin.';

      case RegularOrderStatus.$Started:
        return 'The work has started. Monitor progress.';

      case RegularOrderStatus.$AwaitingPayment:
        return 'Work completed. Please make payment to complete order.';

      case RegularOrderStatus.$Completed:
        return 'Order fully completed. Thank you!';

      case RegularOrderStatus.$Rejected:
        return 'Your request was rejected. Please request a new vendor.';

      case RegularOrderStatus.$Cancelled:
        return 'This order was cancelled.';

    }
  }

  // ICON BUILDER
  Widget _buildStatusIcon() {
    switch (order.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Available:
        return _buildPendingIcon();

      case RegularOrderStatus.$Accepted:
        return order.priceAgreed == true
            ? _buildAcceptedIcon()
            : _buildWaitingPriceIcon();

      case RegularOrderStatus.$PendingStartConfirmation:
        return _buildStartConfirmationIcon();

      case RegularOrderStatus.$Started:
        return _buildStartedIcon();

      case RegularOrderStatus.$AwaitingPayment:
        return _buildPaymentIcon();

      case RegularOrderStatus.$Completed:
        return _buildCompletedIcon();

      case RegularOrderStatus.$Rejected:
        return _buildRejectedIcon();

      case RegularOrderStatus.$Cancelled:
        return _buildCancelledIcon();
    }
  }

  // ICONS BELOW
  Widget _buildCircleIcon({
    required Color backgroundColor,
    required Color borderColor,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      width: 40.w,
      height: 40.w,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
      ),
      child: Container(
        margin: EdgeInsets.all(4.0.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: borderColor,
            width: 2.0.w,
          ),
        ),
        child: Center(
          child: Icon(
            icon,
            size: 18.w,
            color: iconColor,
          ),
        ),
      ),
    );
  }

  Widget _buildPendingIcon() => _buildCircleIcon(
        backgroundColor: const Color(0x33FFA726),
        borderColor: const Color(0xFFFFA726),
        icon: Icons.schedule,
        iconColor: const Color(0xFFFFA726),
      );

  Widget _buildAcceptedIcon() => _buildCircleIcon(
        backgroundColor: const Color(0x334CAF50),
        borderColor: const Color(0xFF4CAF50),
        icon: Icons.check,
        iconColor: const Color(0xFF4CAF50),
      );

  Widget _buildWaitingPriceIcon() => _buildCircleIcon(
        backgroundColor: const Color(0x33517DA2),
        borderColor: const Color(0xFF517DA2),
        icon: Icons.attach_money,
        iconColor: const Color(0xFF517DA2),
      );

  Widget _buildRejectedIcon() => _buildCircleIcon(
        backgroundColor: const Color(0x33F44336),
        borderColor: const Color(0xFFF44336),
        icon: Icons.close,
        iconColor: const Color(0xFFF44336),
      );

  Widget _buildStartConfirmationIcon() => _buildCircleIcon(
        backgroundColor: const Color(0x334293AF),
        borderColor: const Color(0xFF4293AF),
        icon: Icons.play_circle_fill,
        iconColor: const Color(0xFF4293AF),
      );

  Widget _buildStartedIcon() => _buildCircleIcon(
        backgroundColor: const Color(0x334BAF8E),
        borderColor: const Color(0xFF4BAF8E),
        icon: Icons.work,
        iconColor: const Color(0xFF4BAF8E),
      );

  Widget _buildPaymentIcon() => _buildCircleIcon(
        backgroundColor: const Color(0x33FFC107),
        borderColor: const Color(0xFFFFC107),
        icon: Icons.payment,
        iconColor: const Color(0xFFFFC107),
      );

  Widget _buildCompletedIcon() => _buildCircleIcon(
        backgroundColor: const Color(0x334CAF50),
        borderColor: const Color(0xFF4CAF50),
        icon: Icons.emoji_events,
        iconColor: const Color(0xFF4CAF50),
      );

  Widget _buildCancelledIcon() => _buildCircleIcon(
        backgroundColor: const Color(0x339E9E9E),
        borderColor: const Color(0xFF9E9E9E),
        icon: Icons.cancel,
        iconColor: const Color(0xFF9E9E9E),
      );
}