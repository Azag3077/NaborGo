import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import 'animated_widgets.dart';

final kButtonRadius = 6.0.r;

class AppButton {
  static Widget filled({
    required String text,
    required VoidCallback? onPressed,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? disabledBackgroundColor,
    bool isLoading = false,
    MainAxisSize? mainAxisSize,
    EdgeInsets? padding,
  }) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        padding: padding,
        disabledForegroundColor: Colors.white,
        foregroundColor: foregroundColor,
        backgroundColor: backgroundColor ?? epicBlue,
        disabledBackgroundColor:
            disabledBackgroundColor ?? disabledButtonBgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kButtonRadius),
        ),
      ),
      child: _LoadableChild(
        text: text,
        isLoading: isLoading,
        mainAxisSize: mainAxisSize,
      ),
    );
  }

  static Widget filledError({
    required String text,
    required VoidCallback? onPressed,
    Color? backgroundColor,
    Color? foregroundColor,
    bool isLoading = false,
    MainAxisSize? mainAxisSize,
    EdgeInsets? padding,
  }) {
    return filled(
      text: text,
      onPressed: onPressed,
      isLoading: isLoading,
      backgroundColor: backgroundColor ?? pryRed,
      foregroundColor: foregroundColor,
      disabledBackgroundColor: secRed,
      mainAxisSize: mainAxisSize,
    );
  }

  static Widget plain({
    required String text,
    required VoidCallback? onPressed,
    Color? backgroundColor,
    Color? foregroundColor,
    bool isLoading = false,
    MainAxisSize? mainAxisSize,
    EdgeInsets? padding,
  }) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        padding: padding,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kButtonRadius),
        ),
      ),
      child: _LoadableChild(
        text: text,
        isLoading: isLoading,
        mainAxisSize: mainAxisSize,
      ),
    );
  }

  static Widget elevated({
    required String text,
    required VoidCallback? onPressed,
    Color? backgroundColor,
    Color? foregroundColor,
    bool isLoading = false,
    MainAxisSize? mainAxisSize,
    EdgeInsets? padding,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kButtonRadius),
        boxShadow: <BoxShadow>[
          if (onPressed != null && !isLoading)
            BoxShadow(
              color: const Color(0xFF88B2F0).withValues(alpha: .8),
              offset: Offset(0, 3.0.h),
              blurRadius: 12.0.r,
              spreadRadius: 4.0.r,
            ),
        ],
      ),
      child: FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: backgroundColor ?? epicBlue,
          foregroundColor: foregroundColor,
          padding: padding,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
          ),
        ),
        child: _LoadableChild(
          text: text,
          isLoading: isLoading,
          mainAxisSize: mainAxisSize,
        ),
      ),
    );
  }

  static Widget text({
    required String text,
    required VoidCallback? onPressed,
    bool isLoading = false,
    Color? foregroundColor,
    MainAxisSize? mainAxisSize,
    EdgeInsets? padding,
  }) {
    return TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        padding: padding,
        foregroundColor: foregroundColor ?? epicBlue,
      ),
      child: _LoadableChild(
        text: text,
        isLoading: isLoading,
        mainAxisSize: mainAxisSize,
      ),
    );
  }

  static Widget outlined({
    required String text,
    required VoidCallback? onPressed,
    bool isLoading = false,
    Color? borderColor,
    Color? foregroundColor,
    Color? backgroundColor,
    MainAxisSize? mainAxisSize,
    EdgeInsets? padding,
  }) {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        padding: padding,
        foregroundColor: foregroundColor,
        backgroundColor: backgroundColor,
        side: BorderSide(
          color: isLoading || onPressed == null
              ? Colors.grey.shade400
              : (borderColor ?? Colors.grey),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kButtonRadius),
        ),
      ),
      child: _LoadableChild(
        text: text,
        isLoading: isLoading,
        mainAxisSize: mainAxisSize,
      ),
    );
  }

  static Widget outlinedError({
    required String text,
    required VoidCallback? onPressed,
    bool isLoading = false,
    MainAxisSize? mainAxisSize,
    EdgeInsets? padding,
  }) {
    return outlined(
      text: text,
      padding: padding,
      onPressed: onPressed,
      isLoading: isLoading,
      borderColor: pryRed,
      foregroundColor: pryRed,
      mainAxisSize: mainAxisSize,
    );
  }

  static Widget outlinedPrimary({
    required String text,
    required VoidCallback? onPressed,
    MainAxisSize? mainAxisSize,
    EdgeInsets? padding,
    bool isLoading = false,
  }) {
    return outlined(
      text: text,
      padding: padding,
      onPressed: onPressed,
      isLoading: isLoading,
      borderColor: epicBlue,
      foregroundColor: epicBlue,
      mainAxisSize: mainAxisSize,
    );
  }
}

class _LoadableChild extends StatelessWidget {
  const _LoadableChild({
    required this.text,
    required this.isLoading,
    this.mainAxisSize,
  });

  final String text;
  final bool isLoading;
  final MainAxisSize? mainAxisSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: mainAxisSize ?? MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Flexible(child: FittedBox(child: Text(text))),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CustomAnimatedSwitcher(
              value: isLoading,
              axis: Axis.horizontal,
              child: Padding(
                padding: EdgeInsets.fromLTRB(8.0.w, 2.0.h, 2.0.w, 2.0.h),
                child: SizedBox.square(
                  dimension: 14.0.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.0.w,
                    color: epicBlue,
                    backgroundColor: epicBlueSecondary,
                    strokeCap: StrokeCap.round,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
