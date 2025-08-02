import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/text_style_constants.dart';

class ApplicationErrorWidget extends StatelessWidget {
  const ApplicationErrorWidget({
    super.key,
    this.error,
    this.actionText,
  });

  final String? error;
  final String? actionText;

  @override
  Widget build(BuildContext context) {
    log(error.toString(), name: '[FUTURE ERROR]');
    String title = 'Unknown application error';
    String message = error ??
        'Oops!!! An un expected '
            'error occurred. Please try again or contact support.';

    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24.0.sp),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              SizedBox(height: 24.0.h),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Work4MeTextStyle.subHeadLine,
              ),
              Flexible(
                child: SingleChildScrollView(
                  child: Text(
                    message,
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              // const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }
}
