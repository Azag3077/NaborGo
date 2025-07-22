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
    final isAgreed = widget.order.priceAgreed;
    final isLastNegotiatedByMe =
        widget.order.lastNegotiatedUserId == widget.currentUserId;

    final Color? backgroundColor = _isLate
        ? const Color(0xFFFFE5E5)
        : _isWarning
            ? const Color(0xFFFFF3CD)
            : null;

    final Color countdownColor = _isWarning ? Colors.orange.shade800 : epicBlue;

    return SliverToBoxAdapter(
      child: AnimatedAlertBanner(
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
                      Text(
                        _getDescription(isAgreed, isLastNegotiatedByMe),
                        style: Work4MeTextStyle.body3Regular.copyWith(
                          fontSize: 13.spMin,
                          color: Colors.grey.shade700,
                        ),
                      ),

                      if (_isLate) ...[
                        SizedBox(height: 6.h),
                        Text(
                          'The vendor has not arrived. You may cancel this order and request a new vendor, or contact support for assistance.',
                          style: Work4MeTextStyle.body3Regular.copyWith(
                            fontSize: 12.spMin,
                            color: Colors.red.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ] else if (_isWarning) ...[
                        SizedBox(height: 6.h),
                        Text(
                          'We determined the vendor will be late. You may cancel and request another, or choose to wait or contact them.',
                          style: Work4MeTextStyle.body3Regular.copyWith(
                            fontSize: 12.spMin,
                            color: Colors.orange.shade800,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],

                      if (_timeLeft != null && _timeLeft!.inSeconds > 0) ...[
                        SizedBox(height: 8.h),
                        if (_timeLeft!.inSeconds > 0) ...[
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Icon(Icons.hourglass_bottom, size: 16, color: countdownColor),
                              SizedBox(width: 6.w),
                              Expanded(
                                child: Text(
                                  'Vendor is expected to arrive in:',
                                  style: Work4MeTextStyle.body3Regular.copyWith(
                                    fontSize: 12.spMin,
                                    color: Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4.h),
                        ],
                        Text(
                          _formatTime(_timeLeft!),
                          style: Work4MeTextStyle.body2SemiBold.copyWith(
                            color: countdownColor,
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
                              textColor: Colors.red,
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
      ),
    );
  }

  String _getTitle(bool isAgreed, bool byMe) {
    if (widget.order.postId != null) {
      return isCustomer
          ? 'Vendor is helping you'
          : 'You have an active help request';
    }

    if (!isAgreed && widget.order.lastNegotiatedUserId == null) {
      return isCustomer
          ? 'Vendor accepted your order'
          : 'You accepted this order';
    }

    if (isAgreed) return 'Price has been agreed by both parties';

    if (byMe) {
      return isCustomer
          ? 'Waiting for Vendor Price'
          : 'Waiting for Customer Response';
    } else {
      return isCustomer
          ? 'Vendor Proposed Price'
          : 'Customer Proposed Price';
    }
  }

  String _getDescription(bool isAgreed, bool byMe) {
    if (widget.order.postId != null) {
      return isCustomer
          ? 'The vendor is now helping you with your request.'
          : 'You have an active request. Please complete it.';
    }

    if (!isAgreed && widget.order.lastNegotiatedUserId == null) {
      return isCustomer
          ? 'Vendor has accepted your order. Please wait for a price proposal.'
          : 'You’ve accepted the order. Propose a price to proceed.';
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
