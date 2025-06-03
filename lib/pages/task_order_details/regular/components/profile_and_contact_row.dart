import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/datetime.dart';
import '../../../../data/enums.dart';
import '../../../../screens/chat/components/profile_image.dart';

class ProfileAndContactRow extends StatelessWidget {
  const ProfileAndContactRow({
    super.key,
    required this.imageUrl,
    required this.username,
    required this.showStatus,
    required this.hasDispute,
    required this.status,
    required this.statusDateChanged,
    required this.onChatUser,
    required this.onCallUser,
  });

  final String? imageUrl;
  final String username;
  final bool showStatus;
  final bool hasDispute;
  final RegularOrderStatus status;
  final DateTime statusDateChanged;
  final VoidCallback onChatUser;
  final VoidCallback onCallUser;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8.0.w,
      children: <Widget>[
        ProfileImage(
          imageUrl: imageUrl,
          dimension: 48.0.w,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                username,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Row(
                spacing: 8.0.w,
                children: <Widget>[
                  CustomAnimatedSwitcher(
                    axis: Axis.horizontal,
                    value: showStatus,
                    borderRadius: BorderRadius.circular(5.0.r),
                    placeholder: Center(
                      child: SizedBox.square(
                        dimension: 10.0.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.6.w,
                          color: epicBlue,
                          backgroundColor: epicBlueSecondary,
                        ),
                      ),
                    ),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 2.0.h,
                        horizontal: 8.0.w,
                      ),
                      color: Colors.teal,
                      child: Text(
                        status.text,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.normal,
                          fontSize: 11.0.sp,
                        ),
                      ),
                    ),
                  ),
                  Text(
                    statusDateChanged.timeAgo1(),
                  ),
                ],
              ),
            ],
          ),
        ),
        if (!status.isCompleted &&
            !status.isRejected &&
            !status.isCancelled &&
            !hasDispute)
          Row(
            spacing: 8.0.w,
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              IconButton(
                onPressed: onChatUser,
                style: IconButton.styleFrom(
                  foregroundColor: epicBlue,
                  backgroundColor: Colors.grey.shade400.withAlpha(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                  minimumSize: Size.zero,
                  iconSize: 18.0.sp,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.chat_bubble),
              ),
              IconButton(
                onPressed: onCallUser,
                style: IconButton.styleFrom(
                  foregroundColor: epicBlue,
                  backgroundColor: Colors.grey.shade400.withAlpha(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                  minimumSize: Size.zero,
                  iconSize: 18.0.sp,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(CupertinoIcons.phone_fill),
              ),
            ],
          ),
      ],
    );
  }
}
