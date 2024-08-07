import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../utils/toast.dart';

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
    this.onTap,
    this.disabledToastMessage,
    this.onPressed,
  });

  final bool isDisabled;
  final String text;
  final String? disabledToastMessage;
  final VoidCallback? onTap;
  final VoidCallback? onPressed;

  void _onTap() {
    if (disabledToastMessage != null) {
      showToast(disabledToastMessage!);
    }
    onTap?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _onTap,
      child: FilledButton(
        onPressed: isDisabled ? null : onPressed,
        style: FilledButton.styleFrom(
          minimumSize: Size.fromHeight(48.0.h),
          backgroundColor: Theme.of(context).primaryColor,
          disabledBackgroundColor: disabledBorderColor,
          side: BorderSide(
            color: Theme.of(context).highlightColor,
          ),
        ),
        child: Text(text),
      ),
    );
  }
}

class CustomTextButton extends StatelessWidget {
  const CustomTextButton({
    super.key,
    required this.text,
    this.onPressed,
  });

  final String text;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).primaryColor,
        minimumSize: Size.zero,
        padding: EdgeInsets.symmetric(
          horizontal: 12.0.sp,
          vertical: 4.0.sp,
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(text),
    );
  }
}
