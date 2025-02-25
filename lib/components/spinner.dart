import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_constants.dart';
import '../constants/text_style_constants.dart';

showSpinnerDialog(BuildContext context, {bool canPop = false}) {
  showAdaptiveDialog(
    context: context,
    barrierColor: Colors.black12,
    builder: (BuildContext context) {
      return SpinnerDialog(
        canPop: canPop,
      );
    },
  );
}

showSuccessDialog({
  required BuildContext context,
  required String image,
  required String title,
  required String subtitle,
  required String buttonText,
  required VoidCallback buttonCallback,
}) {
  showAdaptiveDialog(
    context: context,
    barrierColor: Colors.black12,
    builder: (BuildContext context) {
      return SuccessDialog(
        image: image,
        title: title,
        subtitle: subtitle,
        buttonText: buttonText,
        buttonCallback: buttonCallback,
      );
    },
  );
}

class SpinnerDialog extends StatelessWidget {
  const SpinnerDialog({
    super.key,
    this.canPop = true,
  });

  final bool canPop;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: canPop,
      child: Center(
        child: Material(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(20.0.sp),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                CircularProgressIndicator(
                  strokeWidth: 3.0.w,
                  strokeCap: StrokeCap.round,
                  backgroundColor: epicBlueSecondary,
                  color: epicBlue,
                ),
                SizedBox(height: 16.0.h),
                Text(
                  Work4MeText.pleaseWait,
                  style: Work4MeTextStyle.caption1Regular
                      .copyWith(color: epicBlue),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SuccessDialog extends StatelessWidget {
  const SuccessDialog({
    super.key,
    required this.image,
    required this.title,
    required this.subtitle,
    required this.buttonText,
    required this.buttonCallback,
  });

  final String image;
  final String title;
  final String subtitle;
  final String buttonText;
  final VoidCallback buttonCallback;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        backgroundColor: Colors.white,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Image.asset(image),
            8.0.verticalSpace,
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF2B2B2B),
                fontWeight: FontWeight.w600,
                fontSize: 24.0.sp,
              ),
            ),
            12.0.verticalSpace,
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black.withValues(alpha: .65),
              ),
            ),
            32.0.verticalSpace,
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.0.r),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF88B2F0),
                    offset: Offset(0, 4.0.h),
                    blurRadius: 20.0.r,
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: buttonCallback,
                style: FilledButton.styleFrom(
                  backgroundColor: epicBlue,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: EdgeInsets.symmetric(horizontal: 40.0.w),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0.r),
                  ),
                ),
                child: Text(buttonText),
              ),
            ),
            16.0.verticalSpace,
          ],
        ),
      ),
    );
  }
}
