import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../components/page_indicator.dart';
import '../../../constants/color_constants.dart';

class KycPageTitle extends StatelessWidget {
  const KycPageTitle({
    super.key,
    required this.title,
    required this.currentStep,
    this.textColor,
  });

  final String title;
  final int currentStep;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    const totalSteps = 5;

    return Column(
      spacing: 4.0.w,
      children: <Widget>[
        Text(
          '$title $currentStep/$totalSteps',
          style: TextStyle(color: textColor),
        ),
        PageIndicator(
          length: totalSteps,
          currentIndex: currentStep - 1,
          fill: true,
          height: 4.0.h,
          activeWidth: 20.0.w,
          spacing: 9.0.w,
          activeColor: epicBlue,
          inactiveColor: const Color(0xFFD3D2D4),
          inactiveBorderColor: const Color(0xFFD3D2D4),
        ),
      ],
    );
  }
}
