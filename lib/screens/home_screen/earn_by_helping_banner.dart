import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../constants/asset_path.dart';
import '../../../../../constants/text_style_constants.dart';
import '../../constants/color_constants.dart';

class EarnByHelpingBanner extends StatelessWidget {
  const EarnByHelpingBanner({
    super.key,
    required this.onExplore,
    this.iconAsset = ImageAssetNames.dollar,
  });

  final VoidCallback onExplore;

  final String iconAsset;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 12.0.h),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.0.w, vertical: 12.0.h),
        decoration: BoxDecoration(
          color: const Color(0xFFE3F1FF),
          borderRadius: BorderRadius.circular(12.0.r),
        ),
        child: Row(
          children: <Widget>[
            Container(
              padding: EdgeInsets.all(8.0.r),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.0.r),
              ),
              child:
                  Icon(Icons.volunteer_activism, color: epicBlue, size: 24.0.h),
            ),
            12.horizontalSpace,

            // Title and subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Earn by helping',
                    style: Work4MeTextStyle.body2SemiBold,
                  ),
                  2.verticalSpace,
                  Text(
                    'Answer community requests',
                    style: Work4MeTextStyle.caption2Regular,
                    //style: Work4MeTextStyle.distanceTimeAgo.copyWith(color: Colors.grey.shade600.withValues(alpha: 0.7)),
                  ),
                ],
              ),
            ),

            // CTA Button
            InkWell(
              onTap: onExplore,
              borderRadius: BorderRadius.circular(8.0.r),
              child: Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 12.0.w, vertical: 6.0.h),
                decoration: BoxDecoration(
                  color: epicBlue,
                  borderRadius: BorderRadius.circular(8.0.r),
                ),
                child: Text(
                  'Explore>',
                  style: Work4MeTextStyle.caption2Regular.copyWith(
                      fontWeight: FontWeight.w600,
                      //color: Colors.blue.shade700,
                      color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
