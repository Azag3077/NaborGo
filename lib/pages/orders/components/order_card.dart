import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/num.dart';
import '../../../data/enums.dart';

/// Toggle this to switch the "Requires Attention" background style.
/// true  => subtle pastel gradient
/// false => clean solid fill with light shadow
const bool useSubtleFade = true;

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
    required this.isRegularPostOrder,
    this.onPressed,
    this.onChat,
  });

  final String name;
  final String serviceAction;
  final DateTime? datetime;
  final RegularOrderStatus status;
  final bool isOnHold;
  final bool isCurrentUserCustomer;
  final num? price;
  final bool isRegularPostOrder;
  final VoidCallback? onPressed;
  final VoidCallback? onChat;

  // ---------------- Helpers (no business logic changes) ----------------

  String _formatShort(final DateTime? dt) {
    if (dt == null) return 'UNKNOWN';
    const List<String> months = <String>[
      'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    final int mIndex = (dt.month - 1).clamp(0, 11);
    final String month = months[mIndex];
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
      case RegularOrderStatus.$Completed:
        return const Color(0xFF1AAE6F); // green
      case RegularOrderStatus.$Cancelled:
        return const Color(0xFF9AA1A9); // gray
      default:
        return const Color(0xFFFFA940); // orange (awaiting action)
    }
  }

  String _statusText() => isOnHold ? 'On Hold' : status.text;

  IconData _statusIcon() {
    if (isOnHold) return Icons.pause_circle_filled_rounded;
    switch (status) {
      case RegularOrderStatus.$Accepted:
        return Icons.check_circle_rounded;
      case RegularOrderStatus.$Completed:
        return Icons.verified_rounded;
      case RegularOrderStatus.$Cancelled:
        return Icons.cancel_rounded;
      default:
        return Icons.hourglass_bottom_rounded;
    }
  }

  bool get _requiresAttention {
    // same definition you had earlier
    if (isOnHold) return true;
    return status == RegularOrderStatus.$Created ||
           status == RegularOrderStatus.$AwaitingPayment ||
           status == RegularOrderStatus.$PendingStartConfirmation;
  }

  // ------------------------------- UI ---------------------------------

  @override
  Widget build(final BuildContext context) {
    final Color accent = _statusColor();
    final String counterpartyLabel = isCurrentUserCustomer ? 'Vendor' : 'Customer';
    final String counterpartyName = name.split(' ').first;

    // Base card surface
    const Color surface = Color(0xFFFCFDFE);

    // Your regular soft tint (non-attention)
    final List<Color> regularTint = <Color>[
      accent.withValues(alpha: 0.40),
      epicBlue.withValues(alpha: 0.20),
    ];

    // Attention palette (peachy, non-ATM look)
    const Color attentionSolid = Color(0xFFFFE5E0);
    const attentionGradient = <Color>[
      Color(0xFFFFF3CD), // pale warm yellow
      Color(0xFFD0E2FF), // soft powder blue
    ];

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.0.h),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(18.0.r),
        child: Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(18.0.r),
            border: Border(left: BorderSide(color: accent, width: 5.0.w)),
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
              // ---------- Background styling layer ----------
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      // If this card requires attention, switch to the chosen style
                      gradient: _requiresAttention
                          ? (useSubtleFade
                              ? const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: attentionGradient,
                                )
                              : null)
                          // Otherwise, keep your normal soft tint
                          : LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: regularTint,
                            ),
                      color: _requiresAttention && !useSubtleFade
                          ? attentionSolid
                          : null,
                    ),
                  ),
                ),
              ),

              // ----------------- Content -------------------
              Padding(
                padding: EdgeInsets.fromLTRB(14.0.w, 14.0.h, 14.0.w, 12.0.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Top: icon + title (left) | price (right)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Row(
                            children: <Widget>[
                              _RoundIcon(
                                icon: isRegularPostOrder
                                    ? Icons.handshake_rounded
                                    : Icons.build_rounded,
                                bg: accent.withValues(alpha: 0.12),
                                fg: accent,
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
                        if (!status.isCancelled)
                          _PricePill(
                            text: price == null ? 'Set price' : price!.toPrice(),
                            emphasis: price != null,
                          ),
                      ],
                    ),

                    SizedBox(height: 10.0.h),

                    // Middle: avatar + counterparty (left) | date (right)
                    Row(
                      children: <Widget>[
                        _AvatarInitials(name: counterpartyName, color: accent),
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

                    // Bottom: status chip + actions
                    Row(
                      children: <Widget>[
                        _StatusChip(
                          text: _statusText(),
                          color: accent,
                          icon: _statusIcon(),
                        ),
                        const Spacer(),
                        if (onChat != null)
                          _CircleAction(
                            icon: Icons.chat_bubble_rounded,
                            onTap: onChat!,
                            tooltip: 'Chat',
                          ),
                        SizedBox(width: 6.0.w),
                        Icon(Icons.chevron_right_rounded,
                            color: const Color(0xFF8A8F94), size: 22.0.spMin),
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

// ----------------------- UI atoms (unchanged API) -----------------------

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
