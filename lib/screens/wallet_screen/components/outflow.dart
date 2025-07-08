import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/color_constants.dart';
import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';

class OutflowWidget extends StatelessWidget {
  const OutflowWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 44.h,
          width: 44.h,
          decoration: BoxDecoration(
            color: Colors.pink[50],
            borderRadius: BorderRadius.circular(100.r),
          ),
          child: Image.asset(Work4MeAssetsPath.arrowUp),
        ),
        SizedBox(width: 10.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              Work4MeText.glitzMakeupStudio,
              style: Work4MeTextStyle.caption1Regular.copyWith(
                  color: blackText,
                  fontWeight: FontWeight.w500,
                  fontSize: 14.spMin),
            ),
            SizedBox(height: 5.h),
            Text(
              Work4MeText.jobDone,
              style: Work4MeTextStyle.caption1Regular
                  .copyWith(color: caption1Regular),
            ),
          ],
        ),
        const Spacer(),
        Text(
          Work4MeText.outflow,
          style: Work4MeTextStyle.caption1Regular.copyWith(
              color: blackText, fontWeight: FontWeight.w500, fontSize: 14.spMin),
        ),
      ],
    );
  }
}
