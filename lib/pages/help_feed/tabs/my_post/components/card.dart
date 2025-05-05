import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/text.dart';
import '../../../../../core/extensions/datetime.dart';
import '../../../../../data/enums.dart';
import '../../../../../screens/chat/components/profile_image.dart';
import '../../community/components/card.dart';

class OwnerTaskDetailsCard extends StatelessWidget {
  const OwnerTaskDetailsCard({
    super.key,
    this.imageUrl,
    required this.username,
    required this.title,
    required this.content,
    required this.createdOn,
    required this.fileUris,
    this.status,
    this.offersCount,
    required this.onPressed,
    required this.onThreeDot,
    required this.onShare,
  });

  final String? imageUrl;
  final String username;
  final String title;
  final String? content;
  final FeedStatus? status;
  final DateTime createdOn;
  final int? offersCount;
  final List<String> fileUris;
  final VoidCallback onPressed;
  final VoidCallback onThreeDot;
  final VoidCallback onShare;

  Color get statusBackgroundColor {
    switch (status!) {
      case FeedStatus.$Pending:
        return const Color(0xFFFFF2B2);
      case FeedStatus.$Active:
        return const Color(0xFF34A852);
      case FeedStatus.$Closed:
        return const Color(0xFF706D74);
    }
  }

  Color get statusForegroundColor {
    switch (status!) {
      case FeedStatus.$Pending:
        return const Color(0xFF222222);
      case FeedStatus.$Active:
        return Colors.white;
      case FeedStatus.$Closed:
        return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: (status?.isPending ?? false) ? onThreeDot : null,
      child: MaterialButton(
        onPressed: onPressed,
        padding: EdgeInsets.all(8.0.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              spacing: 8.0.w,
              children: <Widget>[
                ProfileImage(
                  dimension: 40.0.w,
                  imageUrl: imageUrl,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        username,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 17.0.sp,
                          fontWeight: FontWeight.w400,
                          color: Colors.black,
                          height: 1,
                          letterSpacing: 0,
                        ),
                      ),
                      Text(
                        createdOn.toTimeAgoWithShortSuffix(),
                        style: TextStyle(
                          fontSize: 15.0.sp,
                          height: 23 / 16.sp,
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFFB4BBC6),
                        ),
                      ),
                    ],
                  ),
                ),
                if (status != null)
                  Container(
                    margin: EdgeInsets.only(left: 8.0.w),
                    padding: EdgeInsets.symmetric(
                      vertical: 2.0.h,
                      horizontal: 8.0.w,
                    ),
                    decoration: BoxDecoration(
                      color: statusBackgroundColor,
                      borderRadius: BorderRadius.circular(5.0.r),
                    ),
                    child: Text(
                      status!.title,
                      style: TextStyle(
                        color: statusForegroundColor,
                        fontWeight: FontWeight.normal,
                        fontSize: 11.0.sp,
                      ),
                    ),
                  ),
              ],
            ),
            8.0.verticalSpace,
            Text(
              title,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15.0.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (content != null)
              Padding(
                padding: EdgeInsets.only(top: 4.0.h),
                child: ReadMoreText(
                  content!,
                  triggerMode: ReadMoreTriggerMode.none,
                  style: TextStyle(
                    fontSize: 15.0.sp,
                    height: 20 / 16,
                    letterSpacing: 0,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ),

            /// The Images
            Padding(
              padding: EdgeInsets.only(top: 8.0.h),
              child: ScatteredImageGrid(images: fileUris),
            ),

            if (status?.isPending ?? false)
              Padding(
                padding: EdgeInsets.only(top: 4.0.h),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: onShare,
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: Colors.grey.shade600,
                        padding: EdgeInsets.all(6.0.sp),
                        minimumSize: Size.zero,
                        iconSize: 20.0,
                      ),
                      icon: const Icon(Icons.share_outlined),
                    ),
                    SizedBox(width: 4.0.w),
                    if (offersCount != null)
                      Text(
                        '$offersCount Response'
                        '${offersCount! > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 15.0.sp,
                          letterSpacing: .1,
                          color: const Color(0xFF2B2B2B),
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    const Spacer(),
                    IconButton(
                      onPressed: onThreeDot,
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.more_vert),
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
