import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';

class PageIndicator extends StatelessWidget {
  const PageIndicator({
    super.key,
    required this.currentIndex,
    required this.length,
    this.dimension = 10.0,
    this.spacing = 8.0,
    this.activeColor,
    this.inactiveColor,
  });

  final int length;
  final int currentIndex;
  final double dimension;
  final double spacing;
  final Color? activeColor;
  final Color? inactiveColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: spacing.w,
      children: List.generate(
        length,
        (index) {
          final isIndicator = index == currentIndex;
          return SizedBox(
            width: dimension.w * (isIndicator ? 3 : 1),
            height: dimension.w,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isIndicator ? activeColor ?? epicBlue : inactiveColor,
                border: isIndicator ? null : Border.all(color: epicBlue),
                borderRadius: BorderRadius.circular(dimension / 2),
              ),
            ),
          );
        },
      ),
    );
  }
}
