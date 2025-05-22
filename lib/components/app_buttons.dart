import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import 'animated_widgets.dart';

final kButtonRadius = 6.0.r;

class AppButton {
  static Widget filled({
    required VoidCallback? onPressed,
    required Widget child,
    Color? backgroundColor,
    Color? foregroundColor,
    Color? disabledBackgroundColor,
    bool isLoading = false,
    MainAxisSize mainAxisSize = MainAxisSize.min,
  }) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor ?? epicBlue,
        foregroundColor: foregroundColor,
        disabledBackgroundColor:
            disabledBackgroundColor ?? disabledButtonBgColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kButtonRadius),
        ),
      ),
      child: _LoadableChild(
        isLoading: isLoading,
        mainAxisSize: mainAxisSize,
        child: child,
      ),
    );
  }

  static Widget filledError({
    required VoidCallback? onPressed,
    required Widget child,
    Color? backgroundColor,
    Color? foregroundColor,
    bool isLoading = false,
    MainAxisSize mainAxisSize = MainAxisSize.min,
  }) {
    return filled(
      onPressed: onPressed,
      isLoading: isLoading,
      backgroundColor: pryRed,
      disabledBackgroundColor: secRed,
      mainAxisSize: mainAxisSize,
      child: child,
    );
  }

  static Widget plain({
    required VoidCallback? onPressed,
    required Widget child,
    Color? backgroundColor,
    Color? foregroundColor,
    bool isLoading = false,
    MainAxisSize mainAxisSize = MainAxisSize.min,
  }) {
    return ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kButtonRadius),
        ),
      ),
      child: _LoadableChild(
        isLoading: isLoading,
        mainAxisSize: mainAxisSize,
        child: child,
      ),
    );
  }

  static Widget elevated({
    required VoidCallback? onPressed,
    required Widget child,
    Color? backgroundColor,
    Color? foregroundColor,
    bool isLoading = false,
    MainAxisSize mainAxisSize = MainAxisSize.min,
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
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
          ),
        ),
        child: _LoadableChild(
          isLoading: isLoading,
          mainAxisSize: mainAxisSize,
          child: child,
        ),
      ),
    );
  }

  static Widget text({
    required VoidCallback? onPressed,
    required Widget child,
    bool isLoading = false,
    Color? foregroundColor,
    MainAxisSize mainAxisSize = MainAxisSize.min,
  }) {
    return TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        foregroundColor: foregroundColor ?? epicBlue,
      ),
      child: _LoadableChild(
        isLoading: isLoading,
        mainAxisSize: mainAxisSize,
        child: child,
      ),
    );
  }

  static Widget outlined({
    required VoidCallback? onPressed,
    required Widget child,
    bool isLoading = false,
    Color? borderColor,
    Color? foregroundColor,
    Color? backgroundColor,
    MainAxisSize mainAxisSize = MainAxisSize.min,
  }) {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: foregroundColor,
        backgroundColor: backgroundColor,
        side: BorderSide(color: borderColor ?? Colors.grey),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kButtonRadius),
        ),
      ),
      child: _LoadableChild(
        isLoading: isLoading,
        mainAxisSize: mainAxisSize,
        child: child,
      ),
    );
  }

  static Widget outlinedError({
    required VoidCallback? onPressed,
    required Widget child,
    bool isLoading = false,
    MainAxisSize mainAxisSize = MainAxisSize.min,
  }) {
    return outlined(
      onPressed: onPressed,
      isLoading: isLoading,
      borderColor: pryRed,
      foregroundColor: pryRed,
      mainAxisSize: mainAxisSize,
      child: child,
    );
  }

  static Widget outlinedPrimary({
    required VoidCallback? onPressed,
    required Widget child,
    bool isLoading = false,
    MainAxisSize mainAxisSize = MainAxisSize.min,
  }) {
    return outlined(
      onPressed: onPressed,
      isLoading: isLoading,
      borderColor: epicBlue,
      foregroundColor: epicBlue,
      mainAxisSize: mainAxisSize,
      child: child,
    );
  }
}

class _LoadableChild extends StatelessWidget {
  const _LoadableChild({
    required this.isLoading,
    required this.mainAxisSize,
    required this.child,
  });

  final bool isLoading;
  final MainAxisSize mainAxisSize;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: mainAxisSize,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Flexible(child: FittedBox(child: child)),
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
    );
  }
}
