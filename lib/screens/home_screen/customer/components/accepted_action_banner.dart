import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/buttons.dart';
import '../../../../constants/color_constants.dart';
import '../../../../constants/text_style_constants.dart';
import '../../../../data/models/order_pending_action.dart';
import '../../../../pages/order_details/regular/components/banner.dart';

enum LateStripeEffect { pulse, shimmer, none }

class AcceptedOrderBanner extends StatefulWidget {
  final OrderPendingAction order;
  final VoidCallback onViewOrder;
  final VoidCallback? onCancelOrder;
  final String currentUserId;

  /// Vendor-side extras
  final VoidCallback? onUpdateEta;                 // Open ETA editor sheet
  final VoidCallback? onQuickMsgRunningLate;       // Send "running late" quick message
  final String? vendorEtaImportanceTextOverride;   // Custom hint copy if desired

  /// Stripe animation when late
  final LateStripeEffect lateStripeEffect;

  const AcceptedOrderBanner({
    super.key,
    required this.order,
    required this.currentUserId,
    required this.onViewOrder,
    this.onCancelOrder,
    this.onUpdateEta,
    this.onQuickMsgRunningLate,
    this.vendorEtaImportanceTextOverride,
    this.lateStripeEffect = LateStripeEffect.pulse,
  });

  @override
  State<AcceptedOrderBanner> createState() => _AcceptedOrderBannerState();
}

class _AcceptedOrderBannerState extends State<AcceptedOrderBanner>
    with TickerProviderStateMixin {
  late final bool _isCustomer;
  Timer? _timer;
  Duration? _timeLeft;
  int? _initialTimeLeftSec;

  // Animations
  late final AnimationController _pulseController;    // stripe pulse/shimmer
  late final AnimationController _shimmerController;  // stripe shimmer sweep
  late final AnimationController _jitterController;   // hourglass micro-vibration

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
      if (_timeLeft!.inSeconds > 0) {
        _initialTimeLeftSec = _timeLeft!.inSeconds;
      }
      _startCountdown();
    }

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();

    _jitterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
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
        if (_initialTimeLeftSec == null &&
            _timeLeft != null &&
            _timeLeft!.inSeconds > 0) {
          _initialTimeLeftSec = _timeLeft!.inSeconds;
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    _shimmerController.dispose();
    _jitterController.dispose();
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
      final double p = 1.0 - (remaining / total);
      return p.clamp(0.0, 1.0);
    }();

    // Minutes left (positive only)
    final int minutesLeft = (_timeLeft != null && !_timeLeft!.isNegative)
        ? _timeLeft!.inMinutes
        : 0;

    // Vendor-side "hurry" threshold
    final bool isHurryWindow = !_isCustomer && !_isLate && minutesLeft <= 7 && minutesLeft >= 0;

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
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: <Widget>[
              _buildLeftStripe(),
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
                          _buildStatusChip(isHurryWindow: isHurryWindow),
                        ],
                      ),

                      // Progress bar (only when not late)
                      if (showProgressBar) ...[
                        SizedBox(height: 8.h),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999.r),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 5.h,
                            backgroundColor: _accentColor.withValues(alpha: 0.12),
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

                      // Vendor-side ETA importance hint (teaches gently)
                      if (!_isCustomer && _hasDeadline) ...[
                        SizedBox(height: 6.h),
                        _buildVendorEtaImportanceHint(minutesLeft: minutesLeft),
                      ],

                      // Warning/Late supportive message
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
                          // Vendor quick actions first (teach + enable)
                          if (!_isCustomer) ...[
                            if (widget.onUpdateEta != null) ...[
                              CustomTextButton(
                                text: 'Update ETA',
                                onPressed: widget.onUpdateEta!,
                                textColor: _accentColor,
                              ),
                              SizedBox(width: 8.w),
                            ],
                            if (widget.onQuickMsgRunningLate != null) ...[
                              CustomTextButton(
                                text: 'Running late',
                                onPressed: widget.onQuickMsgRunningLate!,
                                textColor: Colors.orange.shade800,
                              ),
                              SizedBox(width: 8.w),
                            ],
                          ],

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

  // LEFT STRIPE with pulse/shimmer when late
  Widget _buildLeftStripe() {
    final double baseWidth = 4.w;

    if (_isLate) {
      if (widget.lateStripeEffect == LateStripeEffect.shimmer) {
        return AnimatedBuilder(
          animation: _shimmerController,
          builder: (context, child) {
            final double t = _shimmerController.value; // 0..1
            final Alignment begin = Alignment(-1.0 + 2.0 * t, 0);
            final Alignment end = Alignment(0.0 + 2.0 * t, 0);
            return Container(
              width: baseWidth,
              height: 108.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16.r),
                  bottomLeft: Radius.circular(16.r),
                ),
                gradient: LinearGradient(
                  begin: begin,
                  end: end,
                    colors: <Color>[
                    _accentColor.withValues(alpha: 0.25),
                    _accentColor.withValues(alpha: 0.95),
                    _accentColor.withValues(alpha: 0.25),
                  ],
                  stops: const <double>[0.1, 0.5, 0.9],
                ),
              ),
            );
          },
        );
      }

      return AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          final double wave = math.sin(_pulseController.value * 2 * math.pi);
          final double stripeWidth = baseWidth * (1.0 + 0.25 * wave.abs());
          final double opacity = 0.85 + 0.10 * wave.abs();
            return Container(
            width: stripeWidth,
            height: 108.h,
            decoration: BoxDecoration(
              color: _accentColor.withValues(alpha: opacity),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16.r),
                bottomLeft: Radius.circular(16.r),
              ),
            ),
          );
        },
      );
    }

    return Container(
      width: baseWidth,
      height: 108.h,
      decoration: BoxDecoration(
        color: _accentColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16.r),
          bottomLeft: Radius.circular(16.r),
        ),
      ),
    );
  }

  // Title strings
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

  // Status chip: Late / Delay risk / Hurry (vendor) / ETA
  Widget _buildStatusChip({required final bool isHurryWindow}) {
    Color fg;
    Color bg;
    String label;

    if (_isLate) {
      fg = Colors.red.shade700;
      bg = Colors.red.shade50;
      label = 'Late';
    } else if (_isWarning) {
      fg = Colors.orange.shade800;
      bg = Colors.orange.shade50;
      label = 'Delay risk';
    } else if (isHurryWindow) {
      fg = Colors.orange.shade800;
      bg = Colors.orange.shade50;
      label = 'Hurry';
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
        border: Border.all(color: fg.withOpacity(0.35)),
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

  // Hourglass with micro-vibration when late.
  Widget _buildStatusIcon() {
    final bool outlined = _isLate || _isWarning;

    const double jitterAmpPx = 1.5;
    final double jitterAmp = jitterAmpPx.w;

    return Container(
      width: 38.w,
      height: 38.w,
      decoration: BoxDecoration(
    color: _accentColor.withValues(alpha: 0.08),
        shape: BoxShape.circle,
    border: outlined
      ? Border.all(color: _accentColor.withValues(alpha: 0.45), width: 1.3)
      : null,
      ),
      child: Center(
        child: AnimatedBuilder(
          animation: _jitterController,
          builder: (context, child) {
            final double t = _jitterController.value * 2 * math.pi;
            final double dx = _isLate ? jitterAmp * math.sin(t) : 0.0;
            final double dy = _isLate ? jitterAmp * 0.6 * math.cos(t * 1.5) : 0.0;
            return Transform.translate(offset: Offset(dx, dy), child: child);
          },
          child: Icon(Icons.hourglass_bottom, size: 18.w, color: _accentColor),
        ),
      ),
    );
  }

  // Vendor-side importance hint
  Widget _buildVendorEtaImportanceHint({required final int minutesLeft}) {
    // Compute the local "Arrive by HH:mm" string
    final DateTime deadlineLocal =
        widget.order.vendorMovementDeadline!.toLocal();
    final String byTime = _formatTimeOfDay(deadlineLocal);

    final String defaultText = minutesLeft > 0
        ? 'Arrive by $byTime to keep a strong on-time record. If running late, update the customer.'
        : 'If you’re running late, let the customer know.';

    final String text =
        widget.vendorEtaImportanceTextOverride ?? defaultText;

    final bool urgent = minutesLeft <= 5 && minutesLeft >= 0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          urgent ? Icons.priority_high_rounded : Icons.info_outline_rounded,
          size: 16,
          color: urgent ? Colors.orange.shade800 : Colors.grey.shade700,
        ),
        SizedBox(width: 6.w),
        Expanded(
          child: Text(
            text,
            style: Work4MeTextStyle.body3Regular.copyWith(
              fontSize: 12.spMin,
              color: urgent ? Colors.orange.shade800 : Colors.grey.shade800,
              fontWeight: urgent ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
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

  String _formatTimeOfDay(final DateTime dt) {
    final int hour24 = dt.hour;           // 0..23
    final int minute = dt.minute;         // 0..59
    final bool isPm = hour24 >= 12;

    // Convert to 12-hour clock: 0 -> 12, 13..23 -> 1..11
    final int hour12Raw = hour24 % 12;
    final int hour12 = hour12Raw == 0 ? 12 : hour12Raw;

    final String mm = minute.toString().padLeft(2, '0');
    final String meridiem = isPm ? 'PM' : 'AM';

    // e.g., 5:29PM, 12:05AM, 12:00PM
    return '$hour12:$mm$meridiem';
  }
}
