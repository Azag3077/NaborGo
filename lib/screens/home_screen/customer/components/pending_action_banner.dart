import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/buttons.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../data/enums.dart';
import '../../../../data/models/order_pending_action.dart';
import '../../../../pages/order_details/regular/components/banner.dart';

class PendingActionBanner extends StatefulWidget {
  final OrderPendingAction order;
  final String currentUserId;
  final VoidCallback onViewOrder;

  const PendingActionBanner({
    super.key,
    required this.order,
    required this.currentUserId,
    required this.onViewOrder,
  });

  @override
  State<PendingActionBanner> createState() => _PendingActionBannerState();
}

class _PendingActionBannerState extends State<PendingActionBanner> {
  Timer? _timer;
  Duration? _timeLeft;

  bool get isCurrentUserCustomer => widget.order.customerUserId == widget.currentUserId;

  bool get shouldShowCountdown =>
      widget.order.status == RegularOrderStatus.$Accepted &&
      widget.order.vendorMovementDeadlineUtc != null;

  @override
  void initState() {
    super.initState();
    if (shouldShowCountdown) {
      _updateTimeLeft();
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTimeLeft());
    }
  }

  void _updateTimeLeft() {
    final deadline = widget.order.vendorMovementDeadlineUtc!;
    final now = DateTime.now().toLocal();
    final diff = deadline.difference(now);
    setState(() {
      _timeLeft = diff.isNegative ? Duration.zero : diff;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _countdownText {
    if (_timeLeft == null) return '';
    final minutes = _timeLeft!.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = _timeLeft!.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

 @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: AnimatedAlertBanner(
        duration: const Duration(milliseconds: 400),
        borderRadius: BorderRadius.circular(16.0.r),
        child: Padding(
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
                      Text(_descriptionText,
                          style: Work4MeTextStyle.body3Regular.copyWith(
                            fontSize: 13.spMin,
                            color: Colors.grey.shade700,
                          )),
                      if (shouldShowCountdown && _timeLeft != null) ...[
                        SizedBox(height: 6.h),
                        Text(
                          _timeLeft!.inSeconds == 0
                              ? 'Vendor is late'
                              : 'Vendor arriving in $_countdownText',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: _timeLeft!.inSeconds == 0 ? Colors.red : Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                      SizedBox(height: 8.h),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 150.w),
                          child: CustomFilledButton(
                            text: 'View Order',
                            onPressed: widget.onViewOrder,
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

  String get _titleText {
    switch (widget.order.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Available:
        return 'Waiting for Vendor';

      case RegularOrderStatus.$Accepted:
        if (widget.order.postId == null) {
          if (widget.order.priceAgreed == true) {
            return 'Price Agreed';
          } else if (widget.order.lastNegotiatedUserId == widget.currentUserId) {
            return isCurrentUserCustomer
                ? 'Waiting for Vendor Price'
                : 'Waiting for Customer Response';
          } else {
            return isCurrentUserCustomer
                ? 'Vendor Proposed Price'
                : 'Customer Proposed Price';
          }
        } else {
          return isCurrentUserCustomer
              ? 'Neighbor is helping you'
              : 'You have an active help request';
        }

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
    }
  }

  String get _descriptionText {
    switch (widget.order.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Available:
      case RegularOrderStatus.$Created:
        return isCurrentUserCustomer
            ? 'Waiting for the vendor to accept your order.'
            : 'You have a new request. Review and accept if suitable.';

      case RegularOrderStatus.$Accepted:
        if (widget.order.postId == null) {
          if (widget.order.priceAgreed == true) {
            return 'Price has been agreed by both parties.';
          } else if (widget.order.lastNegotiatedUserId == widget.currentUserId) {
            return isCurrentUserCustomer
                ? 'You proposed a price. Waiting for vendor response.'
                : 'You proposed a price. Waiting for customer response.';
          } else {
            return isCurrentUserCustomer
                ? 'Vendor proposed a new price. Please respond.'
                : 'Customer proposed a new price. Please respond.';
          }
        } else {
          return isCurrentUserCustomer
              ? 'Your neighbor is now helping you with your request.'
              : 'You have an active request from a neighbor. Please complete it.';
        }

      case RegularOrderStatus.$PendingStartConfirmation:
        //regular
        return isCurrentUserCustomer
            ? 'Vendor requested to start. Please confirm to begin.'
            : 'Waiting for customer to confirm start.';

      case RegularOrderStatus.$Started:
        //regular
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
    }
  }

  Widget _buildStatusIcon() {
    switch (widget.order.status) {
      case RegularOrderStatus.$Lost:
      case RegularOrderStatus.$Active:
      case RegularOrderStatus.$Pending:
      case RegularOrderStatus.$Created:
      case RegularOrderStatus.$Available:
        return _buildPendingIcon();

      case RegularOrderStatus.$Accepted:
        return widget.order.priceAgreed == true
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
