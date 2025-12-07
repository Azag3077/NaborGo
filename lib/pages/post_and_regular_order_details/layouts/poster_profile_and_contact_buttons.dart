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
import '../../../constants/text_style_constants.dart';
import '../../../core/extensions/order_status.dart';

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
    this.statusMessage,
    required this.statusDateChanged,
    required this.isOnHold,
    required this.isCurrentUserCustomer,
    this.distance,
    required this.chatCount,
    this.onChatUser,
    this.onCallUser,
    this.onTapProfile,
  });

  final String userType;
  final String? imageUrl;
  final double? averageRating;
  final String username;
  final String? statusMessage;
  final bool showStatus;
  final bool showContactIcons;
  final RegularOrderStatus status;
  final bool isOnHold;
  final bool isCurrentUserCustomer;
  final DateTime statusDateChanged;
  final num? distance;
  final int? chatCount;
  final VoidCallback? onChatUser;
  final VoidCallback? onCallUser;
  final VoidCallback? onTapProfile;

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
              onTap: onTapProfile,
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
                  Wrap(
                    spacing: 8.0.w,
                    runSpacing: 4.0.h,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: <Widget>[
                      CustomAnimatedSwitcher(
                        axis: Axis.horizontal,
                        value: showStatus,
                        borderRadius: BorderRadius.circular(5.0.r),
                        placeholder: SizedBox.square(
                          dimension: 10.0.w,
                          child: CircularProgressIndicator(
                            strokeWidth: 1.6.w,
                            color: epicBlue,
                            backgroundColor: epicBlueSecondary,
                          ),
                        ),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 5.0.w, vertical: 5.0.h),
                          decoration: BoxDecoration(
                            color: status.bgColor,
                            borderRadius: BorderRadius.circular(999.0.r),
                            boxShadow: <BoxShadow>[
                              BoxShadow(
                                color: status.bgColor.withValues(alpha: 0.28),
                                blurRadius: 14.0,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                status.toStatusIcon(isOnHold: isOnHold),
                                color: status.fgColor,
                                size: 12.0.sp,
                              ),
                              4.0.horizontalSpace,
                              Flexible(
                                child: Text(
                                  statusMessage ??
                                      status.displayText(
                                        isCurrentUserCustomer:
                                            isCurrentUserCustomer,
                                        isOnHold: isOnHold,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: status.fgColor,
                                    fontSize: 11.0.spMin,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.2,
                                    height: 1.05,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        '${statusDateChanged.timeAgo()}${distance != null ? ' · ${distance!.formatDistance()}' : ''}',
                        style: Work4MeTextStyle.distanceTimeAgo
                            .copyWith(height: 1),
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
                        padding: EdgeInsets.all(10.0.sp),
                        iconSize: 20.0.sp,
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
                      padding: EdgeInsets.all(10.0.sp),
                      iconSize: 20.0.sp,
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
