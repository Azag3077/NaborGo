import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomFilledButton extends StatelessWidget {
  const CustomFilledButton({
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
    return FilledButton(
      onPressed: isDisabled ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: Size.fromHeight(42.0.h),
        backgroundColor: Theme.of(context).primaryColor,
        disabledBackgroundColor: Color(0XFFF5F5F5),
        side: BorderSide(
          color: Theme.of(context).highlightColor,
        ),
      ),
      child: Text(text),
    );
  }
}
