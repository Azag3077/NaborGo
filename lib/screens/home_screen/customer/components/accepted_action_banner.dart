import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/buttons.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../data/models/order_pending_action.dart';
import '../../../../pages/order_details/regular/components/banner.dart';

class AcceptedOrderBanner extends StatefulWidget {
  final OrderPendingAction order;
  final VoidCallback onViewOrder;
  final VoidCallback? onCancelOrder;
  final String currentUserId;

  const AcceptedOrderBanner({
    super.key,
    required this.order,
    required this.currentUserId,
    required this.onViewOrder,
    this.onCancelOrder,
  });

  @override
  State<AcceptedOrderBanner> createState() => _AcceptedOrderBannerState();
}

class _AcceptedOrderBannerState extends State<AcceptedOrderBanner> {
  late final bool isCustomer;
  Timer? _timer;
  Duration? _timeLeft;

  bool get _isWarning => widget.order.vendorWillBeLate == true;
  bool get _isLate =>
      widget.order.vendorMovementDeadline != null &&
      DateTime.now().toLocal().isAfter(widget.order.vendorMovementDeadline!);

  @override
  void initState() {
    super.initState();
    isCustomer = widget.order.customerUserId == widget.currentUserId;

    final deadline = widget.order.vendorMovementDeadline;
    if (deadline != null) {
      _timeLeft = deadline.difference(DateTime.now().toLocal());
      _startCountdown();
    }
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now().toLocal();
      final deadline = widget.order.vendorMovementDeadline;

      if (deadline == null) {
        _timer?.cancel();
      } else {
        setState(() => _timeLeft = deadline.difference(now));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isAgreed = widget.order.priceAgreed;
    final bool isLastNegotiatedByMe =
        widget.order.lastNegotiatedUserId == widget.currentUserId;

    final Color? backgroundColor = _isLate
        ? const Color(0xFFFFE5E5)
        : _isWarning
            ? const Color(0xFFFFF3CD)
            : null;

    final Color countdownColor = _isWarning ? Colors.orange.shade800 : epicBlue;

    return AnimatedAlertBanner(
      delay: const Duration(milliseconds: 40),
      duration: const Duration(milliseconds: 400),
      borderRadius: BorderRadius.circular(16.0.r),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
        child: Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
            color: backgroundColor,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.grey.shade300,
                blurRadius: 8,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildStatusIcon(),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _getTitle(isAgreed, isLastNegotiatedByMe),
                      style: Work4MeTextStyle.body2SemiBold,
                    ),
                    SizedBox(height: 8.h),
                    if (_timeLeft != null && _timeLeft!.inSeconds > 0) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(Icons.hourglass_bottom, size: 16, color: countdownColor),
                          SizedBox(width: 6.w),
                          Expanded(
                            child: Text(
                              'Estimated Arrival in ${_formatTime(_timeLeft!)}',
                              style: Work4MeTextStyle.body3Regular.copyWith(
                                fontSize: 12.spMin,
                                color: countdownColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (_isLate) ...[
                      SizedBox(height: 6.h),
                      Text(
                        isCustomer
                            ? 'The vendor did not arrive on time. You may cancel this order or get a new vendor.'
                            : 'You’re past the expected arrival time. Please update the customer and head over immediately.',
                        style: Work4MeTextStyle.body3Regular.copyWith(
                          fontSize: 13.spMin,
                          color: Colors.orange.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ]else if (_isWarning) ...[
                      SizedBox(height: 6.h),
                      Text(
                        isCustomer
                            ? 'Vendor may be delayed. You can cancel or message them.'
                            : 'You may be delayed. Please keep the customer informed and provide an updated ETA.',
                        style: Work4MeTextStyle.body3Regular.copyWith(
                          fontSize: 12.spMin,
                          color: Colors.orange.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if ((_isWarning || _isLate) && widget.onCancelOrder != null) ...[
                          CustomTextButton(
                            text: 'Cancel',
                            onPressed: widget.onCancelOrder!,
                            textColor: Colors.red
                          ),
                          SizedBox(width: 12.w),
                        ],
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: 150.w),
                          child: CustomFilledButton(
                            text: 'View Order',
                            onPressed: widget.onViewOrder,
                          ),
                        ),
                      ],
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

  String _getTitle(bool isAgreed, bool byMe) {
    if (_isLate) {
      return isCustomer ? '⚠️ Vendor is Late' : '⚠️ You’re Running Late';
    }
    if (_isWarning) {
      return isCustomer ? '⚠️ Vendor May Be Late' : '⚠️ Possible Delay';
    }

    if (widget.order.postId != null) {
      return isCustomer ? '🙌 Help In Progress' : 'Active Help Request';
    }

    if (!isAgreed && widget.order.lastNegotiatedUserId == null) {
      return isCustomer ? '✅ Vendor Accepted' : '✅ You Accepted';
    }

    if (isAgreed) return '✅ Price Agreed';

    if (byMe) {
      // "byMe" means the current user (vendor or customer) made the last move.
      return isCustomer ? '⏳ Waiting for Vendor Response' : '⏳ Waiting for Customer';
    } else {
      return isCustomer ? '💬 Vendor Proposed New Price' : '💬 You Proposed New Price';
    }
  }

  Widget _buildStatusIcon() {
    if (_isWarning || _isLate) {
      return _buildCircleIcon(
        backgroundColor: const Color(0x33FF9800),
        borderColor: const Color(0xFFFF9800),
        icon: Icons.hourglass_bottom,
        iconColor: const Color(0xFFFF9800),
      );
    }

    return _buildCircleIcon(
      backgroundColor: const Color(0x33517DA2),
      borderColor: const Color(0xFF517DA2),
      icon: Icons.hourglass_bottom,
      iconColor: const Color(0xFF517DA2),
    );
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

  String _formatTime(Duration duration) {
    if (duration.isNegative || duration.inSeconds <= 0) return 'Time expired';

    final int minutes = duration.inMinutes.remainder(60);
    final int seconds = duration.inSeconds.remainder(60);
    final int hours = duration.inHours;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}h ${minutes.toString().padLeft(2, '0')}m';
    } else {
      return '${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
    }
  }
}
