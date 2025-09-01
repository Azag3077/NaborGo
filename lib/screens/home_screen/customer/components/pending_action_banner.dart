import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/buttons.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/order_pending_action.dart';
import '../../../../pages/order_details/regular/components/banner.dart';
import 'accepted_action_banner.dart';

class PendingActionBanner extends StatelessWidget {
  final OrderPendingAction order;
  final String currentUserId;
  final VoidCallback onViewOrder;
  final VoidCallback onCancelOrder;

  const PendingActionBanner({
    super.key,
    required this.order,
    required this.currentUserId,
    required this.onViewOrder,
    required this.onCancelOrder,
  });

  bool get isCurrentUserCustomer => order.customerUserId == currentUserId;

  @override
  Widget build(BuildContext context) {
    if (order.status == RegularOrderStatus.$Accepted) {
      return AcceptedOrderBanner(
        order: order,
        currentUserId: currentUserId,
        onViewOrder: onViewOrder,
        onCancelOrder: onCancelOrder,
      );
    }

    final Color statusColor = _statusColor;
    final String statusLabel = _statusLabel;

    return AnimatedAlertBanner(
      delay: const Duration(milliseconds: 40),
      duration: const Duration(milliseconds: 400),
      borderRadius: BorderRadius.circular(16.0.r),
      child: Padding(
        // kept your original outer padding
        padding: EdgeInsets.fromLTRB(16.0.w, 0, 16.0.w, 14.0.h),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.0.r),
            border: Border.all(color: statusColor.withValues(alpha: 0.35), width: 1), // subtle status border
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04), // softer shadow than before
                blurRadius: 10,
                spreadRadius: 0,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          padding: EdgeInsets.all(12.0.w), // slightly tighter than 10.w + internal spacers
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildStatusIcon(), // unchanged API, but looks better with the border around the card
              SizedBox(width: 14.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Title row with status pill on the right
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            _titleText,
                            style: Work4MeTextStyle.body2SemiBold.copyWith(
                              fontSize: 15.spMin,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        _StatusPill(
                          label: statusLabel,
                          color: statusColor,
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      _descriptionText,
                      style: Work4MeTextStyle.body3Regular.copyWith(
                        fontSize: 13.spMin,
                        color: Colors.grey.shade700,
                        height: 1.25,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 150.0.w),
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
    );
  }

  // ——— Texts ———

  String get _titleText {
    switch (order.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Available:
        return 'Awaiting Vendor';
      case RegularOrderStatus.$PendingStartConfirmation:
        return isCurrentUserCustomer ? 'Confirm Start' : 'Start Confirmation Pending';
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
      default:
        return '';
    }
  }

  String get _descriptionText {
    switch (order.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Created:
        return isCurrentUserCustomer
            ? 'Waiting for the vendor to accept your request.'
            : 'You have a new request. Review and accept if suitable.';
      case RegularOrderStatus.$PendingStartConfirmation:
        return isCurrentUserCustomer
            ? 'Vendor requested to start. Please confirm to begin.'
            : 'Waiting for customer to confirm start.';
      case RegularOrderStatus.$Started:
        return isCurrentUserCustomer
            ? 'Your neighbor has started working on your request.'
            : 'You have started the work. Stay on it!';
      case RegularOrderStatus.$AwaitingPayment:
        return isCurrentUserCustomer
            ? 'Work completed. Please make payment.'
            : 'Waiting for customer to make payment.';
      case RegularOrderStatus.$Completed:
        return 'Order fully completed. Thank you!';
      case RegularOrderStatus.$Rejected:
        return isCurrentUserCustomer
            ? 'Your request was rejected. Please request a new vendor.'
            : 'You rejected the request.';
      case RegularOrderStatus.$Cancelled:
        return 'This order was cancelled.';
      default:
        return '';
    }
  }

  // ——— Status colors & labels (used for border + pill) ———

  Color get _statusColor {
    switch (order.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Available:
        return const Color(0xFFFFA726); // amber
      case RegularOrderStatus.$PendingStartConfirmation:
        return const Color(0xFF4293AF);
      case RegularOrderStatus.$Started:
        return const Color(0xFF4BAF8E);
      case RegularOrderStatus.$AwaitingPayment:
        return const Color(0xFFFFC107);
      case RegularOrderStatus.$Completed:
        return const Color(0xFF4CAF50);
      case RegularOrderStatus.$Rejected:
        return const Color(0xFFF44336);
      case RegularOrderStatus.$Cancelled:
        return const Color(0xFF9E9E9E);
      default:
        return Colors.grey;
    }
  }

  String get _statusLabel {
    switch (order.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Available:
        return 'Pending';
      case RegularOrderStatus.$PendingStartConfirmation:
        return 'Action Needed';
      case RegularOrderStatus.$Started:
        return 'In Progress';
      case RegularOrderStatus.$AwaitingPayment:
        return 'Awaiting Payment';
      case RegularOrderStatus.$Completed:
        return 'Completed';
      case RegularOrderStatus.$Rejected:
        return 'Rejected';
      case RegularOrderStatus.$Cancelled:
        return 'Cancelled';
      default:
        return '';
    }
  }

  // ——— Icons (kept your helpers) ———

  Widget _buildStatusIcon() {
    switch (order.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Available:
        return _buildPendingIcon();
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
      default:
        return const SizedBox.shrink();
    }
  }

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

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 8.w,
        vertical: 4.h,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1),
      ),
      child: Text(
        label,
        style: Work4MeTextStyle.caption2Regular.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
          fontSize: 11.spMin,
          height: 1,
        ),
      ),
    );
  }
}
