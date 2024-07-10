import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';

class BookingsOutlinedButton extends StatelessWidget {
  const BookingsOutlinedButton({
    super.key,
    this.isDisabled = false,
    required this.text,
    this.onPressed,
  });
  final bool isDisabled;
  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: isDisabled ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: Size.fromHeight(56.0.h),
        foregroundColor: Theme.of(context).primaryColor,
        disabledBackgroundColor: disabledBorderColor,
        side: BorderSide(
          color: Theme.of(context).primaryColor,
        ),
      ),
      child: Text(
        text,
        style: Work4MeTextStyle.caption1Regular.copyWith(
            fontWeight: FontWeight.w400, fontSize: 18.sp, color: epicBlue),
      ),
    );
  }
}

class BookingsFilledButton extends StatelessWidget {
  const BookingsFilledButton({
    super.key,
    this.isDisabled = false,
    required this.text,
    required this.fontSize,
    required this.backgroundColor,
    required this.side,
    required this.color,
    this.onPressed,
  });
  final bool isDisabled;
  final String text;
  final double? fontSize;
  final Color? backgroundColor;
  final BorderSide? side;
  final Color? color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isDisabled ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: Size.fromHeight(56.0.h),
        backgroundColor: backgroundColor,
        disabledBackgroundColor: disabledBorderColor,
        side: side,
      ),
      child: Text(
        text,
        style: Work4MeTextStyle.caption1Regular.copyWith(
            color: color,
            fontWeight: FontWeight.w400,
            fontSize: fontSize),
      ),
    );
  }
}
