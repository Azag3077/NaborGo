import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/num.dart';
import '../../../data/enums.dart';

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
    this.onChat, // optional; shows the chat icon only when provided
  });

  // Removed imageUrl (no profile pictures)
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

  // --- Helpers --------------------------------------------------------------

  String _formatShort(DateTime? dt) {
    if (dt == null) return 'UNKNOWN';
    const List<String> months = <String>[
      'Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    final int mIndex = dt.month - 1;
    final String month = months[mIndex.clamp(0, 11)];
    final int hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final String minute = dt.minute.toString().padLeft(2, '0');
    final String ampm = dt.hour >= 12 ? 'PM' : 'AM';
    return '${dt.day} $month · $hour12:$minute $ampm';
  }

  Color _chipColor(BuildContext context) {
    if (isOnHold) return const Color(0xFFF6C945); // yellow
    switch (status) {
      case RegularOrderStatus.$Accepted:
        return const Color(0xFF1E63F0); // blue
      case RegularOrderStatus.$Completed:
        return const Color(0xFF1AAE6F); // green
      case RegularOrderStatus.$Cancelled:
        return const Color(0xFF9AA1A9); // gray
      default:
        return const Color(0xFFFFA940); // orange / awaiting action
    }
  }

  String _chipText() {
    if (isOnHold) return 'On Hold';
    return status.text;
  }

  bool get _requiresAttention {
    // Treat OnHold or “early” states as attention
    if (isOnHold) return true;
    return status == RegularOrderStatus.$Created ||
           status == RegularOrderStatus.$AwaitingPayment ||
           status == RegularOrderStatus.$PendingStartConfirmation;
  }

  // --- UI -------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final Color chipClr = _chipColor(context);

    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20.0.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 12.0.h),
        margin: EdgeInsets.symmetric(vertical: 6.0.h),
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(20.0.r),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 14.0,
              offset: const Offset(0, 6),
            ),
          ],
          // subtle left glow for attention
          border: _requiresAttention
              ? Border(left: BorderSide(color: chipClr.withOpacity(0.9), width: 3.0))
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Main content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Title + price
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          serviceAction,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Work4MeTextStyle.body2SemiBold.copyWith(
                            fontSize: 18.0.spMin,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.0.w),
                      if (!status.isCancelled)
                        Text(
                          price == null ? 'Price not set' : price!.toPrice(),
                          style: TextStyle(
                            color: epicBlue,
                            fontSize: 14.0.spMin,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),

                  SizedBox(height: 6.0.h),

                  // Secondary line (party + date)
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${isCurrentUserCustomer ? 'Vendor' : 'Customer'}: ${name.split(' ').first}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.0.spMin,
                            color: const Color(0xFF50565C),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.0.w),
                      Text(
                        _formatShort(datetime),
                        style: TextStyle(
                          fontSize: 12.0.spMin,
                          color: const Color(0xFF8A8F94),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 10.0.h),

                  // Chip + trailing actions
                  Row(
                    children: <Widget>[
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.0.w,
                          vertical: 4.0.h,
                        ),
                        decoration: BoxDecoration(
                          color: chipClr,
                          borderRadius: BorderRadius.circular(999.r),
                        ),
                        child: Text(
                          _chipText(),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12.0.spMin,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (onChat != null)
                        IconButton(
                          onPressed: onChat,
                          splashRadius: 22.0.r,
                          icon: const Icon(Icons.chat_bubble_outline),
                          color: const Color(0xFF3A3F44),
                          iconSize: 20.0.spMin,
                          tooltip: 'Open chat',
                        ),
                      // Keep the arrow for navigation cue
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Color(0xFF91969B),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
