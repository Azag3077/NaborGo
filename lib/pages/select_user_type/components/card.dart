import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';
import '../../../constants/text_style_constants.dart';

class UserTypeCard extends StatelessWidget {
  const UserTypeCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.leftImage,
    required this.centerImage,
    required this.rightImage,
    required this.onPressed,
  });

  final String title;
  final String subtitle;
  final String leftImage;
  final String centerImage;
  final String rightImage;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned(left: 0, child: Image.asset(leftImage)),
            Positioned(right: 0, child: Image.asset(rightImage)),
            Container(
              margin: EdgeInsets.all(24.0.sp),
              padding: EdgeInsets.all(20.0.sp),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(40.0.r),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    offset: Offset(0, 4.0.h),
                    blurRadius: 7.0.r,
                    spreadRadius: 7.0.r,
                    color: epicBlue.withValues(alpha: .15),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16.0.r),
                    child: Image.asset(centerImage),
                  ),
                  16.0.verticalSpace,
                  Text(
                    title,
                    style: TextStyle(
                      color: const Color(0xFF2B2B2B),
                      fontWeight: FontWeight.w600,
                      fontSize: 16.0.sp,
                    ),
                  ),
                  4.0.verticalSpace,
                  Text(
                    subtitle,
                    style: Work4MeTextStyle.caption1Regular,
                  ),
                  24.0.verticalSpace,
                  FilledButton(
                    onPressed: onPressed,
                    style: FilledButton.styleFrom(
                      backgroundColor: epicBlue,
                      padding: EdgeInsets.symmetric(horizontal: 48.0.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.0.r),
                      ),
                    ),
                    child: const Text('Select'),
                  ),
                  24.0.verticalSpace,
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
