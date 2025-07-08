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
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      tileColor: notification.isRead ? Colors.white : tileColor,
      leading: Container(
        padding: EdgeInsets.all(8.0.sp),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: notification.isRead
              ? const Color(0xFFEDEDED)
              : const Color(0xFFB1CEFB),
        ),
        child: Icon(
          Icons.notifications_outlined,
          color: const Color(0xFF464646),
          size: 20.0.sp,
        ),
      ),
      horizontalTitleGap: 8.0.w,
      title: Text(
        notification.title,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 16.0.spMin,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF0E0E0E),
        ),
      ),
      subtitle:
          (notification.message != null && notification.message!.isNotEmpty)
              ? Text(
                  notification.message!,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.0.spMin,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF848484),
                  ),
                )
              : null,
      contentPadding: EdgeInsets.only(left: 16.0.w, right: 4.0.w),
      trailing: IconButton(
        onPressed: () {},
        icon: const Icon(Icons.more_vert),
      ),
    );
  }
}
