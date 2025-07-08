import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';

class LocationRichTextWidget extends StatelessWidget {
  const LocationRichTextWidget({
    super.key,
    required this.firstText,
    required this.secondText,
  });

  final String firstText;
  final String secondText;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: firstText,
            style: Work4MeTextStyle.caption1Regular.copyWith(
                color: caption1Regular,
                fontWeight: FontWeight.w500,
                fontSize: 13.spMin),
          ),
          TextSpan(
            text: secondText,
            style: Work4MeTextStyle.caption1Regular.copyWith(
                color: blackText, fontWeight: FontWeight.w600, fontSize: 13.spMin),
          ),
        ],
      ),
    );
  }
}

class DateAndTimeRichTextWidget extends StatelessWidget {
  const DateAndTimeRichTextWidget({
    super.key,
    required this.firstText,
    required this.secondText,
  });

  final String firstText;
  final String secondText;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: firstText,
            style: Work4MeTextStyle.caption1Regular.copyWith(
                color: caption1Regular,
                fontWeight: FontWeight.w500,
                fontSize: 13.spMin),
          ),
          TextSpan(
            text: secondText,
            style: Work4MeTextStyle.caption1Regular.copyWith(
                color: blackText, fontWeight: FontWeight.w600, fontSize: 13.spMin),
          ),
        ],
      ),
    );
  }
}
