import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/text_constants.dart';
import '../../../constants/text_style_constants.dart';

class ProfileView extends StatelessWidget {
  const ProfileView(this.description, {super.key});

  final String description;

  String get _description =>
      description.isEmpty ? 'No description' : description;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8.0.h,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(height: 8.0.h),
        Text(
          Work4MeText.aboutMe,
          style: Work4MeTextStyle.body2SemiBold,
        ),
        Text(
          _description,
          style: Work4MeTextStyle.caption2Medium.copyWith(
            height: 1.6,
            wordSpacing: 1,
          ),
        )
      ],
    );
  }
}
