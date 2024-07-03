import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/asset_path.dart';
import '../../../constants/text_style_constants.dart';

class PageViewContent extends StatelessWidget {
  const PageViewContent({
    super.key,
    required this.imageBackgroundColor,
    required this.image,
    required this.title,
    required this.subtitle,
  });
  final Color imageBackgroundColor;
  final String image;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(20.0.sp),
      child: Column(
        children: <Widget>[
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: imageBackgroundColor,
                borderRadius: BorderRadius.circular(20.0.r),
              ),
              child: Image.asset(image),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                SizedBox(height: 20.0.h),
                Text(
                  title,
                  style: Work4MeTextStyle.h6Regular.copyWith(
                    fontSize: 30.sp,
                  ),
                ),
                Text(
                  subtitle,
                  style: Work4MeTextStyle.body2Regular,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
