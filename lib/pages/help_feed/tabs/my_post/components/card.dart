import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/text.dart';
import '../../../../../constants/text_style_constants.dart';
import '../../../../../core/extensions/datetime.dart';
import '../../../../../data/enums.dart';
import '../../../../../data/models/feed.dart';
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
  final RegularOrderStatus? status;
  final DateTime createdOn;
  final int? offersCount;
  final List<String> fileUris;
  final VoidCallback onPressed;
  final VoidCallback onThreeDot;
  final VoidCallback onShare;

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
                        style: Work4MeTextStyle.userName
                      ),
                      Text(
                        createdOn.toTimeAgoWithShortSuffix(),
                        style: Work4MeTextStyle.distanceTimeAgo,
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
                      color: status!.bgColor,
                      borderRadius: BorderRadius.circular(5.0.r),
                    ),
                    child: Text(
                      status!.label,
                      style: TextStyle(
                        color: status!.fgColor,
                        fontWeight: FontWeight.w500,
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
              style: Work4MeTextStyle.postTitle
            ),
            if (content != null)
              Padding(
                padding: EdgeInsets.only(top: 4.0.h),
                child: ReadMoreText(
                  content!,
                  triggerMode: ReadMoreTriggerMode.none,
                  style: Work4MeTextStyle.postContent
                ),
              ),

            /// The Images
            if (fileUris.isNotEmpty)
              Padding(
                padding: EdgeInsets.only(top: 8.0.h),
                child: ScatteredImageGrid(images: fileUris),
              ),

            if (status?.isPending ?? false)
              Padding(
                padding: EdgeInsets.only(top: 4.0.h),
                child: Row(
                  children: <Widget>[
                    if (offersCount != null)
                      Text(
                        offersCount == 0
                            ? 'No responses yet'
                            : '$offersCount Response${offersCount! > 1 ? 's' : ''}',
                        style: Work4MeTextStyle.postFooterAction.copyWith(letterSpacing: 0),
                      ),
                    SizedBox(width: 6.2.w),
                    IconButton(
                      onPressed: onShare,
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: const Color(0xFF2B2B2B),
                        padding: EdgeInsets.all(6.0.sp),
                        minimumSize: Size.zero,
                        iconSize: 20.0,
                      ),
                      icon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Transform.flip(
                            flipX: true,
                            child: const Icon(CupertinoIcons.reply, size: 20),
                          ),
                          const SizedBox(width: 6),
                          Padding(
                            padding: const EdgeInsets.only(top: 1),
                            child: Text(
                              'Share',
                              style: Work4MeTextStyle.postFooterAction
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: onThreeDot,
                      icon: const Icon(Icons.more_horiz),
                      style: IconButton.styleFrom(
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: const Color(0xFF2B2B2B),
                        padding: EdgeInsets.all(6.0.sp),
                        minimumSize: Size.zero,
                        iconSize: 20.0,
                      ),
                    ),
                  ],
                ),
              ),
            Divider(
              thickness: 1.1.h,
              color: const Color(0xFFE0E0E0),
              height: 10,
            ),
          ],
        ),
      ),
    );
  }
}
