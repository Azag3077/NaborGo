import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/buttons.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../data/models/order_pending_action.dart';
import '../../../../pages/order_details/regular/components/banner.dart';

/// AcceptedOrderBanner
/// - Calm card with left accent stripe
/// - Status chip (Late / Delay risk / ETA)
/// - Countdown always visible when deadline exists
/// - NEW: Pulse animation on the stripe when late
/// - NEW: Shrinking progress bar until ETA (when not late)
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

class _AcceptedOrderBannerState extends State<AcceptedOrderBanner>
    with TickerProviderStateMixin {
  late final bool _isCustomer;
  Timer? _timer;
  Duration? _timeLeft;
  int? _initialTimeLeftSec; // used for progress % (shrinks toward 0)

  // Pulse controller for the left stripe (active only when late)
  late final AnimationController _pulseController;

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
      final DateTime now = DateTime.now().toLocal();
      _timeLeft = widget.order.vendorMovementDeadline!.difference(now);
      // capture initial remaining secs for progress bar
      if (_timeLeft!.inSeconds > 0) {
        _initialTimeLeftSec = _timeLeft!.inSeconds;
      }
      _startCountdown();
    }

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
      lowerBound: 0.0,
      upperBound: 1.0,
    )..repeat(reverse: true);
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
        // if initial wasn't captured for some reason, do it on first positive tick
        if (_initialTimeLeftSec == null && _timeLeft != null && _timeLeft!.inSeconds > 0) {
          _initialTimeLeftSec = _timeLeft!.inSeconds;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Color get _accentColor {
    if (_isLate) return Colors.red.shade600;
    if (_isWarning) return Colors.orange.shade700;
    return epicBlue;
  }

  Color get _cardColor => Colors.white;

  Color get _countdownColor => _accentColor;

  @override
  Widget build(final BuildContext context) {
    final bool isAgreed = widget.order.priceAgreed;
    final bool isLastNegotiatedByMe =
        widget.order.lastNegotiatedUserId == widget.currentUserId;

    final bool showProgressBar =
        !_isLate && _hasDeadline && (_initialTimeLeftSec != null) && (_initialTimeLeftSec! > 0);

    final double progress = () {
      if (!showProgressBar || _timeLeft == null) return 0.0;
      final int remaining = math.max(0, _timeLeft!.inSeconds);
      final int total = _initialTimeLeftSec!;
      if (total <= 0) return 0.0;
      // progress = completed portion from initial toward deadline (0..1)
      final double p = 1.0 - (remaining / total);
      return p.clamp(0.0, 1.0);
    }();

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
              // LEFT STRIPE (pulses when late)
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  // base 5.w; if late, pulse width subtly between ~5 and ~7.5
                  final double pulseFactor = _isLate
                      ? (1.0 + 0.5 * (0.5 - math.cos(_pulseController.value * 2 * math.pi) / 2))
                      : 1.0;
                  final double stripeWidth = 5.w * pulseFactor;
                  final double stripeOpacity = _isLate ? (0.85 + 0.15 * _pulseController.value) : 1.0;
                  return Container(
                    width: stripeWidth,
                    height: 100.h,
                    decoration: BoxDecoration(
                      color: _accentColor.withOpacity(stripeOpacity),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(16.r),
                        bottomLeft: Radius.circular(16.r),
                      ),
                    ),
                  );
                },
              ),

              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      // Title + chip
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

                      // Progress bar (only when not late)
                      if (showProgressBar) ...[
                        SizedBox(height: 8.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999.r),
                          child: LinearProgressIndicator(
                            value: progress, // 0..1
                            minHeight: 5.h,
                            backgroundColor: _accentColor.withOpacity(0.12),
                            valueColor: AlwaysStoppedAnimation<Color>(_accentColor),
                          ),
                        ),
                      ],

                      SizedBox(height: 8.h),

                      // Countdown / overdue line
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
                          if ((_isLate || _isWarning) && widget.onCancelOrder != null) ...[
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

  String _title(final bool isAgreed, final bool byMe) {
    if (_isLate) return _isCustomer ? 'Vendor is late' : 'You’re running late';
    if (_isWarning) {
      return _isCustomer
          ? 'We determined the vendor will be late'
          : 'We determined you may be late';
    }

    if (widget.order.postId != null) {
      return _isCustomer ? 'Help in progress' : 'Active help request';
    }

    if (!isAgreed && widget.order.lastNegotiatedUserId == null) {
      return _isCustomer ? 'Vendor accepted' : 'You accepted';
    }

    if (isAgreed) return 'Price agreed';

    if (byMe) {
      return _isCustomer ? 'Waiting for vendor response' : 'Waiting for customer';
    } else {
      return _isCustomer ? 'Vendor proposed a new price' : 'You proposed a new price';
    }
  }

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

  String _supportiveMessage() {
    if (_isLate) {
      return _isCustomer
          ? 'The vendor is past the expected arrival time. You can cancel the order or request a new vendor.'
          : 'You’re past the expected arrival time. Update the customer and head over immediately.';
    }
    return _isCustomer
        ? 'We determined the vendor will be late. You may cancel or message the vendor for an updated ETA.'
        : 'We determined you may be late. Please keep the customer informed and share an updated ETA.';
  }

  String _countdownText() {
    if (!_hasDeadline || _timeLeft == null) return 'No ETA available';
    final Duration t = _timeLeft!;
    final bool overdue = t.isNegative;
    final Duration abs = Duration(seconds: t.inSeconds.abs());
    final String hhmmss = _formatCompact(abs);
    return overdue ? 'Late by $hhmmss' : 'Estimated arrival in $hhmmss';
  }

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
