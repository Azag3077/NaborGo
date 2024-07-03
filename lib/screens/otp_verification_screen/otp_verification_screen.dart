import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../constants/text_constants.dart';
import '../../constants/text_style_constants.dart';

class OtpVerificationScreen extends StatelessWidget {
  const OtpVerificationScreen({
    super.key,
    required this.phoneNumber,
  });
  final String phoneNumber;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    Work4MeText.otpVerificationTitle,
                    style: Work4MeTextStyle.h6Medium,
                  ),
                  Text(
                    '${Work4MeText.otpVerificationSubtitle} +234$phoneNumber',
                    style: Work4MeTextStyle.caption1Regular.copyWith(
                      color: const Color(0XFF5A5A5A),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  Text('Resend code in 00:30s'),
                ],
              ),
            ),
            SizedBox(height: 24.0.h),
          ],
        ),
      ),
    );
  }
}
