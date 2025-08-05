import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../components/animated_widgets.dart';
import '../../../../constants/color_constants.dart';
import '../../../../core/extensions/datetime.dart';
import '../../../../core/extensions/num.dart';
import '../../../../data/enums.dart';
import '../../../../screens/chat/components/profile_image.dart';
import '../../../components/badge.dart';

class PosterProfileAndContactLayout extends StatelessWidget {
  const PosterProfileAndContactLayout({
    super.key,
    required this.userType,
    required this.imageUrl,
    this.averageRating,
    required this.username,
    required this.showStatus,
    required this.showContactIcons,
    required this.status,
    required this.statusDateChanged,
    this.distance,
    required this.chatCount,
    this.onChatUser,
    this.onCallUser,
  });

  final String userType;
  final String? imageUrl;
  final double? averageRating;
  final String username;
  final bool showStatus;
  final bool showContactIcons;
  final RegularOrderStatus status;
  final DateTime statusDateChanged;
  final num? distance;
  final int? chatCount;
  final VoidCallback? onChatUser;
  final VoidCallback? onCallUser;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 6.0.h,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          userType,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Row(
          spacing: 8.0.w,
          children: <Widget>[
            ProfileImage(
              imageUrl: imageUrl,
              dimension: 48.0.w,
            ),
            Expanded(
              child: Column(
                spacing: 4.0.h,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          username,
                          style: const TextStyle(
                            height: 1.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (averageRating != null)
                        Row(
                          children: <Widget>[
                            4.0.horizontalSpace,
                            Icon(
                              Icons.star,
                              size: 16.0.sp,
                              color: Colors.amber.shade700,
                            ),
                            Text(
                              averageRating.toString(),
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: 11.0.spMin,
                              ),
                            ),
                          ],
                        ),
                    ],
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
                          color: status.bgColor,
                          child: Text(
                            status.text,
                            style: TextStyle(
                              color: status.fgColor,
                              fontWeight: FontWeight.normal,
                              fontSize: 11.0.spMin,
                            ),
                          ),
                        ),
                      ),
                      Flexible(
                        child: Text(
                          '${statusDateChanged.timeAgo1()}${distance != null ? ' | ${distance!.formatDistance()}' : ''}',
                          style: TextStyle(
                            fontSize: 12.0.spMin,
                            fontWeight: FontWeight.w400,
                            height: 1,
                            color: const Color(0xFF848484),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!status.isCompleted &&
                !status.isRejected &&
                !status.isCreated &&
                !status.isCancelled &&
                !status.isPending &&
                !status.isAvailable &&
                !status.isLost &&
                showContactIcons)
              Row(
                spacing: 8.0.w,
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  CustomBadge(
                    count: chatCount,
                    child: IconButton(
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
        ),
        const Divider(),
      ],
    );
  }
}
