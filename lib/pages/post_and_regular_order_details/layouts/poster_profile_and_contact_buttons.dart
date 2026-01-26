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
    // Make the label more friendly and neighborly
    String friendlyLabel = userType;
    if (userType == 'Poster Details') {
      friendlyLabel = '👋 Your Neighbor';
    } else if (userType == 'Helping Neighbor') {
      friendlyLabel = '🤝 Helping You';
    } else if (userType == 'My Request') {
      friendlyLabel = '📝 Your Request';
    }

    return Column(
      spacing: 6.0.h,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                epicBlue.withOpacity(0.08),
                epicBlue.withOpacity(0.04),
              ],
            ),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Text(
            friendlyLabel,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: epicBlue,
              letterSpacing: 0.3,
            ),
          ),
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
                          style: TextStyle(
                            height: 1.0,
                            fontWeight: FontWeight.w700,
                            fontSize: 15.sp,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ),
                      if (averageRating != null)
                        Container(
                          margin: EdgeInsets.only(left: 4.w),
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(4.r),
                            border: Border.all(
                              color: Colors.amber.shade200,
                              width: 0.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(
                                Icons.star_rounded,
                                size: 10.0.sp,
                                color: Colors.amber.shade700,
                              ),
                              2.0.horizontalSpace,
                              Text(
                                averageRating.toString(),
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 10.0.spMin,
                                  color: Colors.amber.shade800,
                                ),
                              ),
                            ],
                          ),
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
                              horizontal: status.isAvailable ? 8.0.w : 5.0.w,
                              vertical: status.isAvailable ? 6.0.h : 5.0.h),
                          decoration: BoxDecoration(
                            gradient: status.isAvailable
                                ? LinearGradient(
                                    colors: [
                                      Colors.green.shade50,
                                      Colors.green.shade100
                                          .withValues(alpha: 0.5),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: status.isAvailable ? null : status.bgColor,
                            borderRadius: BorderRadius.circular(
                                status.isAvailable ? 10.0.r : 999.0.r),
                            border: status.isAvailable
                                ? Border.all(
                                    color: Colors.green.withValues(alpha: 0.3),
                                    width: 1.5,
                                  )
                                : null,
                            boxShadow: status.isAvailable
                                ? null
                                : <BoxShadow>[
                                    BoxShadow(
                                      color: status.bgColor
                                          .withValues(alpha: 0.28),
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
                                color: status.isAvailable
                                    ? Colors.green.shade700
                                    : status.fgColor,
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
                                    color: status.isAvailable
                                        ? Colors.green.shade700
                                        : status.fgColor,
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
                        backgroundColor: epicBlue.withOpacity(0.1),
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
                      foregroundColor: Colors.green.shade700,
                      backgroundColor: Colors.green.withOpacity(0.1),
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
