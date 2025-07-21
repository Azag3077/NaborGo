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
  final String currentUserId;

  const AcceptedOrderBanner({
    super.key,
    required this.order,
    required this.currentUserId,
    required this.onViewOrder,
  });

  @override
  State<AcceptedOrderBanner> createState() => _AcceptedOrderBannerState();
}

class _AcceptedOrderBannerState extends State<AcceptedOrderBanner> {
  late final bool isCustomer;
  Timer? _timer;
  Duration? _timeLeft;

  @override
  void initState() {
    super.initState();
    isCustomer = widget.order.customerUserId == widget.currentUserId;

    final deadline = widget.order.movementDeadline;
    if (deadline != null && DateTime.now().isBefore(deadline)) {
      _timeLeft = deadline.difference(DateTime.now());
      _startCountdown();
    }
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final now = DateTime.now();
      final deadline = widget.order.movementDeadline;

      if (deadline == null || now.isAfter(deadline)) {
        _timer?.cancel();
        setState(() {
          _timeLeft = Duration.zero;
        });
      } else {
        setState(() {
          _timeLeft = deadline.difference(now);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _isWarning => widget.order.willBeLate == true;

  @override
  Widget build(BuildContext context) {
    final isAgreed = widget.order.priceAgreed;
    final isLastNegotiatedByMe =
        widget.order.lastNegotiatedUserId == widget.currentUserId;

    return SliverToBoxAdapter(
      child: AnimatedAlertBanner(
        duration: const Duration(milliseconds: 400),
        borderRadius: BorderRadius.circular(16.0.r),
        backgroundColor: _isWarning ? Colors.orange.shade50 : Colors.white,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 8,
                  spreadRadius: 1,
                  offset: const Offset(0, 2),
                )
              ],
            ),
            padding: EdgeInsets.all(10.w),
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
                      Text(
                        _getDescription(isAgreed, isLastNegotiatedByMe),
                        style: Work4MeTextStyle.body3Regular.copyWith(
                          fontSize: 13.spMin,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      if (_timeLeft != null && _timeLeft!.inSeconds > 0) ...[
                        SizedBox(height: 8.h),
                        Row(
                          children: [
                            const Icon(Icons.timer_outlined, size: 16, color: epicBlue),
                            SizedBox(width: 6.w),
                            Text(
                              _formatTime(_timeLeft!),
                              style: Work4MeTextStyle.body3Regular.copyWith(
                                color: epicBlue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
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

  String _getTitle(bool isAgreed, bool byMe) {
    if (widget.order.postId != null) {
      return isCustomer ? 'Neighbor is helping you' : 'You have an active help request';
    }

    if (isAgreed) return 'Price Agreed';

    if (byMe) {
      return isCustomer ? 'Waiting for Vendor Price' : 'Waiting for Customer Response';
    } else {
      return isCustomer ? 'Vendor Proposed Price' : 'Customer Proposed Price';
    }
  }

  String _getDescription(bool isAgreed, bool byMe) {
    if (widget.order.postId != null) {
      return isCustomer
          ? 'Your neighbor is now helping you with your request.'
          : 'You have an active request from a neighbor. Please complete it.';
    }

    if (isAgreed) return 'Price has been agreed by both parties.';

    if (byMe) {
      return isCustomer
          ? 'You proposed a price. Waiting for vendor response.'
          : 'You proposed a price. Waiting for customer response.';
    } else {
      return isCustomer
          ? 'Vendor proposed a new price. Please respond.'
          : 'Customer proposed a new price. Please respond.';
    }
  }

  Widget _buildStatusIcon() {
    if (widget.order.priceAgreed == true) {
      return _buildCircleIcon(
        backgroundColor: const Color(0x334CAF50),
        borderColor: const Color(0xFF4CAF50),
        icon: Icons.check,
        iconColor: const Color(0xFF4CAF50),
      );
    } else {
      return _buildCircleIcon(
        backgroundColor: const Color(0x33517DA2),
        borderColor: const Color(0xFF517DA2),
        icon: Icons.attach_money,
        iconColor: const Color(0xFF517DA2),
      );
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

  String _formatTime(Duration duration) {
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