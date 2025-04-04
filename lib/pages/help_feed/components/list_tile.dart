import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../core/extensions/duration.dart';
import '../../../data/models/post.dart';
import '../../../screens/chat/components/profile_image.dart';

class HelpFeedCard extends StatelessWidget {
  const HelpFeedCard({
    super.key,
    this.onPressed,
    this.onThreeDot,
    this.onShare,
    this.onRepeat,
    this.onOfferHelp,
    required this.post,
  });

  final VoidCallback? onPressed;
  final VoidCallback? onThreeDot;
  final VoidCallback? onShare;
  final VoidCallback? onRepeat;
  final VoidCallback? onOfferHelp;
  final Post post;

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
                imageUrl: post.customerPhotoFileUri,
              ),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    text: post.customerName,
                    style: TextStyle(
                      fontSize: 18.0.sp,
                    ),
                    children: <InlineSpan>[
                      WidgetSpan(
                        child: SizedBox(width: 2.0.w),
                      ),
                      TextSpan(
                        text:
                            const Duration(minutes: 14).toFormattedString(null),
                        style: TextStyle(
                          fontWeight: FontWeight.normal,
                          fontSize: 14.0.sp,
                          color: const Color(0xFFB4BBC6),
                        ),
                      ),
                    ],
                  ),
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
            post.title,
            style: TextStyle(
              fontSize: 16.0.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            post.content,
            style: TextStyle(
              fontSize: 16.0.sp,
              fontWeight: FontWeight.normal,
            ),
          ),
          Row(
            children: <Widget>[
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
              IconButton(
                onPressed: onRepeat,
                style: IconButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  iconSize: 20.0.sp,
                ),
                icon: const Icon(Icons.repeat),
              ),
              const Spacer(),
              Image.asset(
                ImageAssetNames.location,
                color: const Color(0xFF8D8A90),
                width: 20.0.w,
                height: 20.0.h,
              ),
              SizedBox(width: 4.0.w),
              Text(
                '${post.distanceAwayInMetres}km away',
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
