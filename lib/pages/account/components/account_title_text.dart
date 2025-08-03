import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AccountTitleText extends StatelessWidget {
  const AccountTitleText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 4.0.h, bottom: 4.0.h),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 17.0.spMin,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
