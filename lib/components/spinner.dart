import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_constants.dart';
import '../constants/text_style_constants.dart';

showSpinnerDialog(BuildContext context, {bool canPop = true}) {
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

class SpinnerDialog extends StatelessWidget {
  const SpinnerDialog({
    super.key,
    this.canPop = true,
  });

  final bool canPop;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // canPop: canPop,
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
