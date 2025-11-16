import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AccountTitleText extends StatelessWidget {
  const AccountTitleText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
3e4       padding: EdgeInsets.only(top: 12.0.h, bottom: 6.0.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13.0.spMin,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade700,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}
