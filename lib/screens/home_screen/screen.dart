import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';

import '../../constants/asset_path.dart';
import '../../constants/color_constants.dart';
import '../../constants/text_style_constants.dart';
import '../../utils/text_fields.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 132.0.h,
        foregroundColor: whiteText,
        backgroundColor: epicBlue,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20.0.r),
          ),
        ),
        title: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                const CircleAvatar(),
                SizedBox(width: 8.0.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Hello, Welcome  🎉',
                        style: Work4MeTextStyle.caption1Regular
                            .copyWith(color: whiteText),
                      ),
                      Text(
                        'Deji-David',
                        style: Work4MeTextStyle.h6SemiBold
                            .copyWith(color: whiteText, fontSize: 18.sp),
                      ),
                    ],
                  ),
                ),
                SvgPicture.asset(Work4MeSvgAssets.bell),
              ],
            ),
            SizedBox(height: 24.0.h),
            CustomTextField(
              hintText: 'Search service',
              prefixIcon: SvgPicture.asset(Work4MeSvgAssets.search),
              suffixIcon: SvgPicture.asset(Work4MeSvgAssets.filter),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0).dg,
        child: const Column(children: [
          
        ]),
      ),
    );
  }
}