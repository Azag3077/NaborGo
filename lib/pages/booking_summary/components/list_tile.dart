import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../core/extensions/datetime.dart';
import '../../../data/models/chat_details.dart';
import '../../../screens/chat/components/profile_image.dart';

class ChatListTile extends StatelessWidget {
  const ChatListTile({
    super.key,
    this.onTap,
    required this.details,
  });

  final VoidCallback? onTap;
  final ChatDetails details;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: ListTile(
        onTap: onTap,
        tileColor: details.isRead ? Colors.white : tileColor,
        leading: ProfileImage(
          imageUrl: details.imageUrl ?? '',
          isActive: true,
          dimension: 52.0.w,
        ),
        horizontalTitleGap: 8.0.w,
        title: Text(
          details.username,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 16.0.spMin,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF0E0E0E),
          ),
        ),
        subtitle: Column(
          spacing: 4.0.h,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              details.message,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.0.spMin,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF848484),
              ),
            ),
            Text(
              details.datetime.toStr('hh:mma').toLowerCase(),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.0.spMin,
                fontWeight: FontWeight.w400,
                color: epicBlue,
              ),
            ),
          ],
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.0.w),
        trailing: details.isRead
            ? null
            : SizedBox.square(
                dimension: 8.0,
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    color: epicBlue,
                  ),
                ),
              ),
      ),
    );
  }
}

class CallListTile extends StatelessWidget {
  const CallListTile({
    super.key,
    this.onTap,
    required this.details,
  });

  final VoidCallback? onTap;
  final CallDetails details;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: ListTile(
        onTap: onTap,
        leading: ProfileImage(
          imageUrl: details.imageUrl ?? '',
          dimension: 52.0.w,
          isActive: false,
        ),
        horizontalTitleGap: 8.0.w,
        title: Text(
          details.username,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 16.0.spMin,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF0E0E0E),
          ),
        ),
        subtitle: Column(
          spacing: 4.0.h,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'details.message',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.0.spMin,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF848484),
              ),
            ),
            Text(
              details.datetime.toStr('hh:mma').toLowerCase(),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.0.spMin,
                fontWeight: FontWeight.w400,
                color: epicBlue,
              ),
            ),
          ],
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16.0.w),
        trailing: Row(
          spacing: 4.0.w,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.call),
            Column(
              spacing: 8.0,
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(details.datetime.toStr('hh:mm').toLowerCase()),
                const Text('Today'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
