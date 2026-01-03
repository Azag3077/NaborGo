import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/num.dart';
import '../../../core/extensions/order_status.dart';
import '../../../data/enums.dart';

/// Toggle this to switch the "Requires Attention" background style.
/// true  => subtle pastel gradient
/// false => clean solid fill with light shadow
const bool useSubtleFade = true;

/// Visual bundle so styling decisions live in one place.
class _CardVisuals {
  const _CardVisuals({
    required this.accent,
    required this.gradient,
    required this.solidFill,
  });

  final Color accent;
  final Gradient? gradient;
  final Color? solidFill;
}

class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.name,
    required this.serviceAction,
    required this.datetime,
    required this.status,
    required this.isOnHold,
    required this.isCurrentUserCustomer,
    required this.price,
    required this.isRegularOrder,
    this.onPressed,
    this.onChat,
    this.isAttention = false,
    this.priceLastProposedByCurrentUser,
    this.priceAgreed = false,
  });

  final String name;
  final String serviceAction;
  final DateTime? datetime;
  final RegularOrderStatus status;
  final bool isOnHold;
  final bool isCurrentUserCustomer;
  final num? price;
  final bool isRegularOrder;
  final VoidCallback? onPressed;
  final VoidCallback? onChat;
  final bool isAttention;

  /// Whether the **last** price proposal was made by the **current** user.
  /// When null, we assume unknown and fall back to generic labels.
  final bool? priceLastProposedByCurrentUser;
  
  /// Whether both parties have agreed on the price
  final bool priceAgreed;

  // ---------------- Helpers (logic centralized) ----------------

  static const List<String> _months = <String>[
    'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'
  ];

  String _formatShort(final DateTime? dt) {
    if (dt == null) return 'UNKNOWN';
    final int mIndex = (dt.month - 1).clamp(0, 11);
    final String month = _months[mIndex];
    final int hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final String minute = dt.minute.toString().padLeft(2, '0');
    final String ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} $month · $hour12:$minute $ampm';
  }

  Color _statusColor() {
    if (isOnHold) return const Color(0xFFF6C945); // yellow
    switch (status) {
      case RegularOrderStatus.$Accepted:
        return const Color(0xFF1E63F0); // blue
      case RegularOrderStatus.$Started:
        return const Color(0xFF9C27B0); // purple - service in progress
      case RegularOrderStatus.$Completed:
        return const Color(0xFF1AAE6F); // green
      case RegularOrderStatus.$Cancelled:
        return const Color(0xFF9AA1A9); // gray
      default:
        return const Color(0xFFFFA940); // orange (awaiting action)
    }
  }

  String _statusText() {
    if (isOnHold) return 'On hold';

    final bool hasPrice = price != null;
    final bool? lastByMe = priceLastProposedByCurrentUser;
    final bool lastByOther = lastByMe == false;
    
    // Price agreed - waiting for vendor to start
    if (isRegularOrder && priceAgreed && status == RegularOrderStatus.$Accepted) {
      return isCurrentUserCustomer
          ? 'Waiting for vendor to start'
          : 'Ready to start — tap to begin';
    }
    
    // Price negotiation ongoing
    if (isRegularOrder && hasPrice && lastByOther && status == RegularOrderStatus.$Accepted) {
      if (!isCurrentUserCustomer) {
        return 'Customer proposed ${price!.toPrice()}';
      } else {
        return 'Vendor proposed ${price!.toPrice()}';
      }
    } else if (isRegularOrder && hasPrice && lastByMe == true && status == RegularOrderStatus.$Accepted) {
      return isCurrentUserCustomer
          ? 'Waiting for vendor’s reply'
          : 'Waiting for customer’s reply';
    }

    // Status-specific messages
    switch (status) {
      case RegularOrderStatus.$Accepted:
        return 'Accepted';
      case RegularOrderStatus.$Created:
        return isCurrentUserCustomer
            ? 'Waiting for Vendor to Accept'
            : 'New order — Accept to proceed';
      case RegularOrderStatus.$Completed:
        return 'Completed';
      case RegularOrderStatus.$Cancelled:
        return 'Cancelled';
      case RegularOrderStatus.$AwaitingPayment:
        return isCurrentUserCustomer
            ? 'Please Make Payment'
            : 'Awaiting Customer Payment';
      case RegularOrderStatus.$PendingStartConfirmation:
        return isCurrentUserCustomer
            ? 'Vendor marked as started — confirm now'
            : 'Awaiting customer confirmation';
      default:
        return status.text;
    }
  }

  /// Single source of truth for whether the **warning background** should appear.
  bool get _isAttentionBg => isAttention;

  /// Compute all visuals (accent, gradient, solid fill) from a single place.
  _CardVisuals _computeVisuals() {
    // Base card surface tints
    const Color attentionSolid = Color(0xFFFFE5E0);
    const List<Color> attentionGradientColors = <Color>[
      Color(0xFFFFF3CD), // pale warm yellow
      Color(0xFFD0E2FF), // soft blue
    ];

    // Neutral, cool wash when NOT attention (prevents yellow bleed)
    final List<Color> neutralTint = <Color>[
      epicBlue.withValues(alpha: 0.10),
      const Color(0xFFEFF2F6),
    ];

    // Accent color — warning orange when attention
    final Color baseAccent = _statusColor();
    final Color accent = _isAttentionBg ? const Color(0xFFFFA940) : baseAccent;

    // Background choice
    final Gradient? gradient = _isAttentionBg
        ? (useSubtleFade
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: attentionGradientColors,
              )
            : null)
        : LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: neutralTint,
          );

    final Color? solidFill = _isAttentionBg && !useSubtleFade ? attentionSolid : null;

    return _CardVisuals(accent: accent, gradient: gradient, solidFill: solidFill);
  }

  // ---------------- UI ----------------

  @override
  Widget build(final BuildContext context) {
    final _CardVisuals visuals = _computeVisuals();

    // For post orders, use "Helper" instead of "Vendor" and "Neighbor" instead of "Customer"
    final String counterpartyLabel = isCurrentUserCustomer 
        ? (isRegularOrder ? 'Vendor' : 'Helper')
        : (isRegularOrder ? 'Customer' : 'Neighbor');
    final String counterpartyName = name.split(' ').first;

    // Base card surface
    const Color surface = Color(0xFFFCFDFE);
    final BorderRadius cardRadius = BorderRadius.circular(18.0.r);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.0.h),
      child: InkWell(
        onTap: onPressed,
        borderRadius: cardRadius,
        child: Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: cardRadius,
            border: Border(left: BorderSide(color: visuals.accent, width: 5.0.w)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 18.0,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: <Widget>[
              // Background layer (match the same radius)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: visuals.gradient,
                      color: visuals.solidFill,
                      borderRadius: cardRadius,
                    ),
                  ),
                ),
              ),

              // Content
              Padding(
                padding: EdgeInsets.fromLTRB(14.0.w, 14.0.h, 14.0.w, 12.0.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Title + Price
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Row(
                            children: <Widget>[
                              _RoundIcon(
                                icon: isRegularOrder
                                    ? Icons.handshake_rounded
                                    : Icons.build_rounded,
                                bg: visuals.accent.withValues(alpha: 0.12),
                                fg: visuals.accent,
                              ),
                              SizedBox(width: 8.0.w),
                              Expanded(
                                child: Text(
                                  serviceAction,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Work4MeTextStyle.body2SemiBold.copyWith(
                                    fontSize: 18.0.spMin,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (!status.isCancelled && !status.isRejected)
                          _PricePill(
                            text: price == null ? 'Set price' : price!.toPrice(),
                            emphasis: price != null,
                          ),
                      ],
                    ),

                    SizedBox(height: 10.0.h),

                    // Vendor/Customer + Date (same row)
                    Row(
                      children: <Widget>[
                        _AvatarInitials(name: counterpartyName, color: visuals.accent),
                        SizedBox(width: 8.0.w),
                        Expanded(
                          child: Text(
                            '$counterpartyLabel: $counterpartyName',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5.spMin,
                              color: const Color(0xFF3E4348),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const Icon(Icons.schedule_rounded,
                            size: 14.0, color: Color(0xFF6F767D)),
                        SizedBox(width: 4.0.w),
                        Text(
                          _formatShort(datetime),
                          style: TextStyle(
                            fontSize: 12.0.spMin,
                            color: const Color(0xFF6F767D),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 12.0.h),

                    // Status + Actions
                    Row(
                      children: <Widget>[
                        _StatusChip(
                          text: _statusText(),
                          color: visuals.accent,
                          icon: _isAttentionBg ? Icons.priority_high_rounded : status.toStatusIcon(isOnHold: isOnHold),
                        ),
                        const Spacer(),
                        if (onChat != null)
                          _CircleAction(
                            icon: Icons.chat_bubble_rounded,
                            onTap: onChat!,
                            tooltip: 'Chat',
                          ),
                        SizedBox(width: 6.0.w),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: const Color(0xFF8A8F94),
                          size: 22.0.spMin,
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
}

// ---------------- UI atoms ----------------

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.bg, required this.fg});
  final IconData icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(final BuildContext context) {
    return Container(
      width: 28.0.w,
      height: 28.0.w,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8.0.r),
      ),
      alignment: Alignment.center,
      child: Icon(icon, size: 16.0.spMin, color: fg),
    );
  }
}

class _PricePill extends StatelessWidget {
  const _PricePill({required this.text, this.emphasis = false});
  final String text;
  final bool emphasis;

  @override
  Widget build(final BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.0.w, vertical: 6.0.h),
      decoration: BoxDecoration(
        color: emphasis ? const Color(0xFFEAF2FF) : const Color(0xFFEFF2F6),
        borderRadius: BorderRadius.circular(999.r),
        border: Border.all(
          color: emphasis ? epicBlue.withValues(alpha: 0.30) : const Color(0xFFD7DCE2),
          width: 1.0,
        ),
        boxShadow: <BoxShadow>[
          if (emphasis)
            BoxShadow(
              color: epicBlue.withValues(alpha: 0.12),
              blurRadius: 12.0,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Text(
        text,
        style: TextStyle(
          color: emphasis ? epicBlue : const Color(0xFF4B5156),
          fontSize: 12.5.spMin,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.text, required this.color, required this.icon});
  final String text;
  final Color color;
  final IconData icon;

  @override
  Widget build(final BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.0.w, vertical: 5.0.h),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999.r),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 14.0,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: Colors.white, size: 14.0.spMin),
          SizedBox(width: 6.0.w),
          Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12.0.spMin,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  const _CircleAction({required this.icon, required this.onTap, required this.tooltip});
  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(final BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 22.0.r,
        child: Container(
          width: 36.0.w,
          height: 36.0.w,
          decoration: BoxDecoration(
            color: const Color(0xFFF2F4F7),
            shape: BoxShape.circle,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10.0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: const Color(0xFF3A3F44), size: 18.0.spMin),
        ),
      ),
    );
  }
}

class _AvatarInitials extends StatelessWidget {
  const _AvatarInitials({required this.name, required this.color});
  final String name;
  final Color color;

  @override
  Widget build(final BuildContext context) {
    final String initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return Container(
      width: 22.0.w,
      height: 22.0.w,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Text(
        initial,
        style: TextStyle(
          fontSize: 11.0.spMin,
          fontWeight: FontWeight.w800,
          color: color,
          height: 1.0,
        ),
      ),
    );
  }
}
