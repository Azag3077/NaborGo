import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../constants/asset_path.dart';
import '../../../../../constants/color_constants.dart';
import '../../../../../core/extensions/datetime.dart';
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
        spacing: 8.0.h,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            spacing: 8.0.w,
            children: <Widget>[
              ProfileImage(
                dimension: 40.0.w,
                imageUrl: feed.customerPhotoFileUri,
              ),
              Expanded(
                child: Row(
                  spacing: 4.0.w,
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        feed.customerName,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 18.0.sp),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(top: 5.0.h),
                      child: Text(
                        feed.createdOn.timeAgo(),
                        style: TextStyle(
                          fontSize: 14.0.sp,
                          fontWeight: FontWeight.normal,
                          color: const Color(0xFFB4BBC6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onThreeDot,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.more_vert),
              ),
            ],
          ),
          Text(
            feed.title,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16.0.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (feed.content != null)
            Text(
              feed.content!,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16.0.sp,
                fontWeight: FontWeight.normal,
              ),
            ),
          2.0.verticalSpace,
          Row(
            children: <Widget>[
              if (!isUserFeed)
                OutlinedButton(
                  onPressed: onOfferHelp,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: epicBlue,
                    side: BorderSide(color: btnOutlineColor),
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.0.w,
                      vertical: 6.0.h,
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
                  iconSize: 20.0.sp,
                ),
                icon: const Icon(Icons.share),
              ),
              const Spacer(),
              Image.asset(
                ImageAssetNames.location,
                color: const Color(0xFF8D8A90),
                width: 20.0.w,
                height: 20.0.h,
              ),
              SizedBox(width: 4.0.w),
              if (feed.distanceAwayInMetres != null)
                Text(
                  '${feed.distanceAwayInMetres}km away',
                  style: TextStyle(
                    color: const Color(0xFF8D8A90),
                    fontSize: 16.0.sp,
                    fontWeight: FontWeight.normal,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
