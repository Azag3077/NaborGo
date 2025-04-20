import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../components/text.dart';
import '../../../../../constants/asset_path.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../core/extensions/datetime.dart';
import '../../../../../core/extensions/num.dart';
import '../../../../../data/models/feed.dart';
import '../../../../../screens/chat/components/profile_image.dart';

class FeedCard extends StatelessWidget {
  const FeedCard({
    super.key,
    this.onPressed,
    this.onThreeDot,
    this.onShare,
    this.onOfferHelp,
    required this.feed,
    required this.isUserFeed,
  });

  final VoidCallback? onPressed;
  final VoidCallback? onThreeDot;
  final VoidCallback? onShare;
  final VoidCallback? onOfferHelp;
  final Feed feed;
  final bool isUserFeed;

  @override
  Widget build(BuildContext context) {
    return MaterialButton(
      onPressed: onPressed,
      padding: EdgeInsets.all(8.0.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              ProfileImage(
                dimension: 40.0.w,
                imageUrl: feed.customerPhotoFileUri,
              ),
              8.0.horizontalSpace,
              Expanded(
                child: Row(
                  spacing: 6.0.w,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        feed.customerName,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 18.0.sp,
                          color: Colors.black,
                          letterSpacing: 0,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 4.0.h),
                      child: Text(
                        feed.createdOn.toTimeAgoWithShortSuffix(),
                        style: TextStyle(
                          fontSize: 16.0.sp,
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFFB4BBC6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              8.0.horizontalSpace,
              IconButton(
                onPressed: onThreeDot,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: const Color(0xFF2B2B2B),
                  padding: EdgeInsets.all(6.0.sp),
                  minimumSize: Size.zero,
                  iconSize: 20.0,
                ),
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
          Text(
            feed.title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              letterSpacing: 0,
              fontSize: 16.0.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF272727),
            ),
          ),
          if (feed.content != null)
            ReadMoreText(
              feed.content!,
              triggerMode: ReadMoreTriggerMode.none,
              style: TextStyle(
                letterSpacing: 0,
                fontSize: 16.0.sp,
                color: const Color(0xFF272727),
                fontWeight: FontWeight.normal,
              ),
            ),
          if (!isUserFeed)
            Row(
              children: <Widget>[
                OutlinedButton(
                  onPressed: onOfferHelp,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: epicBlue,
                    side: BorderSide(color: epicBlue),
                    padding: EdgeInsets.symmetric(
                      vertical: 6.0.h,
                      horizontal: 12.0.w,
                    ),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4.0.r),
                    ),
                  ),
                  child: const Text('Offer help'),
                ),
                SizedBox(width: 4.0.w),
                IconButton(
                  onPressed: onShare,
                  style: IconButton.styleFrom(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: const Color(0xFF2B2B2B),
                    minimumSize: Size.zero,
                    iconSize: 20.0.sp,
                  ),
                  icon: const Icon(Icons.share_outlined),
                ),
                if (feed.distanceAwayInMetres != null) ...[
                  Padding(
                    // padding: EdgeInsets.only(top: 3.0.h),
                    padding: EdgeInsets.zero,
                    child: Image.asset(
                      ImageAssetNames.location,
                      color: const Color(0xFF8D8A90),
                      width: 16.0.w,
                      height: 16.0.w,
                    ),
                  ),
                  8.0.horizontalSpace,
                  Padding(
                    // padding: EdgeInsets.only(top: 5.0.h),
                    padding: EdgeInsets.zero,
                    child: Text(
                      feed.distanceAwayInMetres!.formatDistance(),
                      style: TextStyle(
                        fontSize: 16.0.sp,
                        color: const Color(0xFF8D8A90),
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
