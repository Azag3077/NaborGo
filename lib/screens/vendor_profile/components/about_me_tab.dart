import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';

class AboutMeTab extends StatelessWidget {
  const AboutMeTab(this.about, {super.key});

  final String about;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.0.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            Work4MeText.aboutMe,
            style: Work4MeTextStyle.body2SemiBold,
          ),
          Text(
            about,
            style: Work4MeTextStyle.caption2Medium.copyWith(
              height: 1.6,
              wordSpacing: 1,
            ),
          )
        ],
      ),
    );
  }
}
