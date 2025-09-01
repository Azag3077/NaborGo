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
  late final bool _isCustomer;
  Timer? _timer;
  Duration? _timeLeft;

  bool get _hasDeadline => widget.order.vendorMovementDeadline != null;

  bool get _isLate {
    if (!_hasDeadline) return false;
    final DateTime now = DateTime.now().toLocal();
    return now.isAfter(widget.order.vendorMovementDeadline!);
  }

  bool get _isWarning => widget.order.vendorWillBeLate == true;

  @override
  void initState() {
    super.initState();
    _isCustomer = widget.order.customerUserId == widget.currentUserId;
    if (_hasDeadline) {
      _timeLeft =
          widget.order.vendorMovementDeadline!.difference(DateTime.now().toLocal());
      _startCountdown();
    }
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_hasDeadline) {
        _timer?.cancel();
        return;
      }
      final DateTime now = DateTime.now().toLocal();
      setState(() {
        _timeLeft = widget.order.vendorMovementDeadline!.difference(now);
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  // Accent color: late -> error, warning -> amber, default -> epicBlue
  Color get _accentColor {
    if (_isLate) return Colors.red.shade600;
    if (_isWarning) return Colors.orange.shade700;
    return epicBlue;
  }

  // Subtle background always; we avoid painting the whole banner red/amber.
  Color get _cardColor => Colors.white;

  // Countdown text color: align with accent
  Color get _countdownColor => _accentColor;

  @override
  Widget build(final BuildContext context) {
    final bool isAgreed = widget.order.priceAgreed;
    final bool isLastNegotiatedByMe =
        widget.order.lastNegotiatedUserId == widget.currentUserId;

    return AnimatedAlertBanner(
      delay: const Duration(milliseconds: 40),
      duration: const Duration(milliseconds: 400),
      borderRadius: BorderRadius.circular(16.0.r),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
        child: Container(
          decoration: BoxDecoration(
            color: _cardColor,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 10,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              // Left accent stripe
              Container(
                width: 5.w,
                height: 92.h,
                decoration: BoxDecoration(
                  color: _accentColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(16.r),
                    bottomLeft: Radius.circular(16.r),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // Title row: icon + title + status chip
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          _buildStatusIcon(),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: Text(
                              _title(isAgreed, isLastNegotiatedByMe),
                              style: Work4MeTextStyle.body2SemiBold,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          _buildStatusChip(),
                        ],
                      ),

                      SizedBox(height: 8.h),

                      // Countdown / overdue line (always visible when a deadline exists)
                      if (_hasDeadline)
                        Row(
                          children: <Widget>[
                            const Icon(Icons.hourglass_bottom, size: 16),
                            SizedBox(width: 6.w),
                            Expanded(
                              child: Text(
                                _countdownText(),
                                style: Work4MeTextStyle.body3Regular.copyWith(
                                  fontSize: 12.spMin,
                                  color: _countdownColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                      // Supportive message (calmer tone)
                      if (_isLate || _isWarning) ...[
                        SizedBox(height: 6.h),
                        Text(
                          _supportiveMessage(),
                          style: Work4MeTextStyle.body3Regular.copyWith(
                            fontSize: 12.spMin,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ],

                      SizedBox(height: 10.h),

                      // Actions
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: <Widget>[
                          if ((_isLate || _isWarning) &&
                              widget.onCancelOrder != null) ...[
                            CustomTextButton(
                              text: 'Cancel',
                              onPressed: widget.onCancelOrder!,
                              textColor: Colors.red.shade600,
                            ),
                            SizedBox(width: 12.w),
                          ],
                          ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: 160.w),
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Title logic with calmer strings; no shouting, consistent emojis.
  String _title(final bool isAgreed, final bool byMe) {
    if (_isLate) return _isCustomer ? 'Vendor is late' : 'You’re running late';
    if (_isWarning) {
      // Matches your preferred phrasing
      return _isCustomer
          ? 'We determined the vendor will be late'
          : 'We determined you may be late';
    }

    if (widget.order.postId != null) {
      return _isCustomer ? 'Help in progress' : 'Active help request';
    }

    if (!isAgreed && widget.order.lastNegotiatedUserId == null) {
      return _isCustomer ? '✅ Vendor accepted' : '✅ You accepted';
    }

    if (isAgreed) return '✅ Price agreed';

    if (byMe) {
      return _isCustomer ? '⏳Waiting for vendor response' : '⏳Waiting for customer';
    } else {
      return _isCustomer ? '💬 Vendor proposed a new price' : '💬 You proposed a new price';
    }
  }

  /// Compact chip indicating the current state.
  Widget _buildStatusChip() {
    final Color fg;
    final Color bg;
    final String label;

    if (_isLate) {
      fg = Colors.red.shade700;
      bg = Colors.red.shade50;
      label = 'Late';
    } else if (_isWarning) {
      fg = Colors.orange.shade800;
      bg = Colors.orange.shade50;
      label = 'Delay risk';
    } else {
      fg = epicBlue;
      bg = const Color(0x14517DA2);
      label = 'ETA';
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999.r),
        border: Border.all(color: fg.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: Work4MeTextStyle.body3Regular.copyWith(
          fontSize: 11.spMin,
          color: fg,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Icon: stays hourglass to match your design language.
  Widget _buildStatusIcon() {
    return Container(
      width: 38.w,
      height: 38.w,
      decoration: BoxDecoration(
        color: _accentColor.withOpacity(0.08),
        shape: BoxShape.circle,
        border: Border.all(color: _accentColor.withOpacity(0.45), width: 1.5),
      ),
      child: Center(
        child: Icon(Icons.hourglass_bottom, size: 18.w, color: _accentColor),
      ),
    );
  }

  /// Supportive (non-alarmist) copy blocks for warning/late.
  String _supportiveMessage() {
    if (_isLate) {
      return _isCustomer
          ? 'The vendor is past the expected arrival time. You can cancel the order or request a new vendor.'
          : 'You’re past the expected arrival time. Update the customer and head over immediately.';
    }
    // Warning
    return _isCustomer
        ? 'We determined the vendor will be late. You may cancel or message the vendor for an updated ETA.'
        : 'We determined you may be late. Please keep the customer informed and share an updated ETA.';
  }

  /// Countdown line text. Always visible when a deadline exists.
  /// - If positive: "Estimated arrival in 05m 12s"
  /// - If overdue:   "Late by 03m 04s"
  String _countdownText() {
    if (!_hasDeadline || _timeLeft == null) return 'No ETA available';
    final Duration t = _timeLeft!;
    final bool overdue = t.isNegative;
    final Duration abs = Duration(seconds: t.inSeconds.abs());

    final String hhmmss = _formatCompact(abs);
    return overdue ? 'Late by $hhmmss' : 'Estimated arrival in $hhmmss';
  }

  /// 1h+ -> "01h 12m" else "05m 09s"
  String _formatCompact(final Duration d) {
    final int hours = d.inHours;
    final int minutes = d.inMinutes.remainder(60);
    final int seconds = d.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}h ${minutes.toString().padLeft(2, '0')}m';
    }
    return '${minutes.toString().padLeft(2, '0')}m ${seconds.toString().padLeft(2, '0')}s';
  }
}
