import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_style_constants.dart';
import '../utils/snack_bar.dart';

class CustomOutlinedButton extends StatelessWidget {
  const CustomOutlinedButton({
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
        minimumSize: Size.fromHeight(48.0.h),
        foregroundColor: Theme.of(context).primaryColor,
        disabledBackgroundColor: disabledBorderColor,
        side: BorderSide(
          color: Theme.of(context).primaryColor,
        ),
      ),
      child: Text(text),
    );
  }
}

class CustomFilledButton extends StatelessWidget {
  const CustomFilledButton({
    super.key,
    this.isDisabled = false,
    required this.text,
    this.icon,
    this.onTap,
    this.disabledToastMessage,
    this.onPressed,
    this.backgroundColor,
    this.foregroundColor,
    this.showBorder = true,
    this.isLoading = false,
  });

  final bool isDisabled;
  final String text;
  final Widget? icon;
  final String? disabledToastMessage;
  final VoidCallback? onTap;
  final VoidCallback? onPressed;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool showBorder;
  final bool isLoading;

  void _onTap() {
    if (disabledToastMessage != null) {
      showSnackBar(disabledToastMessage!);
    }
    onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(40.0.r);
    final isInactive = isLoading || isDisabled;
    
    return GestureDetector(
      onTap: _onTap,
      child: Container(
        height: 48.h,
        decoration: BoxDecoration(
          gradient: isInactive
              ? null
              : LinearGradient(
                  colors: [const Color(0xFF066DD1), const Color(0xFF0B5AB8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          color: isInactive ? disabledButtonBgColor : null,
          borderRadius: borderRadius,
          boxShadow: isInactive
              ? null
              : <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF066DD1).withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isInactive ? null : onPressed,
            borderRadius: borderRadius,
            child: Container(
              alignment: Alignment.center,
              child: Row(
                spacing: 12.0.w,
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (isLoading)
                    SizedBox.square(
                      dimension: 20.0.w,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.2.w,
                      ),
                    ),
                  FittedBox(
                    child: Text(
                      text,
                      style: TextStyle(
                        fontSize: 16.0.spMin,
                        fontWeight: FontWeight.w600,
                        color: isInactive 
                            ? Colors.white.withValues(alpha: 0.7)
                            : Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                  if (icon != null) IconTheme(
                    data: IconThemeData(
                      color: isInactive 
                          ? Colors.white.withValues(alpha: 0.7)
                          : Colors.white,
                    ),
                    child: icon!,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomTextButton extends StatelessWidget {
  const CustomTextButton({
    super.key,
    required this.text,
    this.onPressed,
    this.textColor,
    this.fontSize,
  });

  final String text;
  final VoidCallback? onPressed;
  final Color? textColor;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: textColor ?? Theme.of(context).primaryColor,
        minimumSize: Size.zero,
        padding: EdgeInsets.symmetric(
          horizontal: 12.0.sp,
          vertical: 6.0.sp,
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: fontSize ?? 13.5.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}


class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    this.labelText,
    this.hintText,
    this.text,
    this.errorText,
    this.prefixIcon,
    this.prefixIconData,
    this.radius,
    required this.onPressed,
  });

  final String? labelText;
  final String? hintText;
  final String? text;
  final String? errorText;
  final Widget? prefixIcon;
  final IconData? prefixIconData;
  final double? radius;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (labelText != null)
          Padding(
            padding: EdgeInsets.only(left: 4.0.w, bottom: 4.0.h),
            child: Text(labelText!, style: Work4MeTextStyle.body2SemiBold),
          ),
        MaterialButton(
          onPressed: onPressed,
          padding: EdgeInsets.symmetric(
            horizontal: 16.0.w,
            vertical: 12.0.h,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius ?? 12.0.r),
            side: BorderSide(
              width: 1.5.w,
              color: errorText != null && errorText!.isNotEmpty
                  ? salmonRedColor
                  : Colors.grey.shade300,
            ),
          ),
          child: Row(
            spacing: 8.0.w,
            children: <Widget>[
              if (prefixIcon != null) prefixIcon!,
              if (prefixIconData != null)
                Icon(
                  prefixIconData,
                  color: textFieldBorderColor,
                ),
              if (text != null)
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FittedBox(
                      child: Text(
                        text!,
                        style: Work4MeTextStyle.body2Regular,
                      ),
                    ),
                  ),
                )
              else if (hintText != null)
                Expanded(
                  child: Text(
                    hintText!,
                    style: Work4MeTextStyle.body2Regular
                        .copyWith(color: Colors.black54),
                  ),
                ),
            ],
          ),
        ),
        if (errorText != null && errorText!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(left: 4.0.w, top: 4.0.h),
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.error,
                  size: 16.0.sp,
                  color: salmonRedColor,
                ),
                SizedBox(width: 4.0.w),
                Expanded(
                  child: Text(errorText!,
                      style: Work4MeTextStyle.caption2Regular
                          .copyWith(color: salmonRedColor)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.text,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
    this.margin,
  });

  final String text;
  final String icon;
  final VoidCallback onPressed;
  final bool isLoading;
  final EdgeInsets? margin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: margin ?? EdgeInsets.only(bottom: 16.0.h),
      child: MaterialButton(
        onPressed: isLoading ? null : onPressed,
        disabledColor: Colors.black12,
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
          spacing: 8.0.w,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (isLoading)
              SizedBox.square(
                dimension: 20.0.w,
                child: CircularProgressIndicator(
                  color: epicBlue,
                  backgroundColor: epicBlueSecondary,
                  strokeWidth: 2.2.w,
                ),
              ),
            Image.asset(icon),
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
