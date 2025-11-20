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
    return Expanded(
      child: GestureDetector(
        onTap: onPressed,
        child: FittedBox(
          child: Container(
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
                  child: Image.asset(
                    centerImage,
                    fit: BoxFit.cover,
                  ),
                ),
                16.0.verticalSpace,
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: const Color(0xFF2B2B2B),
                    fontWeight: FontWeight.w600,
                    fontSize: 16.0.spMin,
                  ),
                ),
                4.0.verticalSpace,
                SizedBox(
                  width: 230.0.w,
                  child: Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: Work4MeTextStyle.caption1Regular,
                  ),
                ),
                24.0.verticalSpace,
                Container(
                  height: 50.h,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: <Color>[Color(0xFF066DD1), Color(0xFF0B5AB8)],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.circular(12.0.r),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: epicBlue.withValues(alpha: 0.3),
                        blurRadius: 12.r,
                        offset: Offset(0, 4.h),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onPressed,
                      borderRadius: BorderRadius.circular(12.0.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 48.0.w),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              'Select',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            8.horizontalSpace,
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 20.sp,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                24.0.verticalSpace,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
