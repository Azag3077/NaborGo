import 'package:flutter/material.dart' hide Notification;
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../data/models/notification.dart';

class NotificationListTile extends StatelessWidget {
  const NotificationListTile({
    super.key,
    this.onTap,
    required this.notification,
  });

  final VoidCallback? onTap;
  final Notification notification;

  @override
  Widget build(final BuildContext context) {
    final bool isRead = notification.isRead;
    final bool isViewable = notification.isViewable;

    // Visual tokens
    final Color bg = !isViewable
        ? const Color(0xFFF5F5F5)
        : (isRead ? Colors.white : tileColor);
    final Color iconBg = !isViewable
        ? const Color(0xFFE0E0E0)
        : (isRead ? const Color(0xFFEDEDED) : const Color(0xFFB1CEFB));
    final Color textPrimary =
        !isViewable ? const Color(0xFF9E9E9E) : const Color(0xFF0E0E0E);
    final Color textSecondary =
        !isViewable ? const Color(0xFFBDBDBD) : const Color(0xFF848484);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.0.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 10.0.h),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12.0.r),
            border: Border.all(
              color: isRead ? const Color(0xFFEAEAEA) : const Color(0xFFD9E8FF),
              width: isRead ? 0.7 : 1.2,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Leading icon + unread dot
              Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    width: 40.0.w,
                    height: 40.0.w,
                    decoration: BoxDecoration(
                      color: iconBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.notifications_outlined,
                      color: const Color(0xFF464646),
                      size: 20.0.sp,
                    ),
                  ),
                  if (!isRead)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 10.0.w,
                        height: 10.0.w,
                        decoration: BoxDecoration(
                          color: epicBlue,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                      ),
                    ),
                ],
              ),
              10.0.horizontalSpace,

              // Title + message
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.0.spMin,
                              fontWeight: FontWeight.w700,
                              color: textPrimary,
                              height: 1.2,
                            ),
                          ),
                        ),
                        if (!isViewable) ...[
                          4.0.horizontalSpace,
                          Icon(
                            Icons.info_outline,
                            size: 14.0.sp,
                            color: const Color(0xFF9E9E9E),
                          ),
                        ],
                      ],
                    ),
                    2.0.verticalSpace,
                    // Date/time
                    Text(
                      notification.formattedTime,
                      style: TextStyle(
                        fontSize: 11.5.spMin,
                        fontWeight: FontWeight.w500,
                        color: isRead
                            ? const Color(0xFFAAAAAA)
                            : const Color(0xFF5B8FD6),
                        height: 1.2,
                      ),
                    ),
                    if (notification.message != null &&
                        notification.message!.isNotEmpty) ...[
                      4.0.verticalSpace,
                      Text(
                        notification.message!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5.spMin,
                          fontWeight: FontWeight.w400,
                          color: textSecondary,
                          height: 1.25,
                        ),
                      ),
                    ],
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
