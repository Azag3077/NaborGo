import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';

class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.text,
    required this.icon,
    required this.onPressed,
  });

  final String text;
  final String icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.0.h),
      child: MaterialButton(
        onPressed: onPressed,
        padding: EdgeInsets.symmetric(
          horizontal: 16.0.w,
          vertical: 14.0.h,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.0.r),
          side: BorderSide(
            width: 1.6.w,
            color: textFormFieldBorderColor,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Image.asset(icon),
            8.0.horizontalSpace,
            Text(
              text,
              style: Work4MeTextStyle.body2Regular,
            ),
          ],
        ),
      ),
    );
  }
}
