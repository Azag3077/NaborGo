import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';

class PageIndicator extends StatelessWidget {
  const PageIndicator({
    super.key,
    required this.currentPosition,
    required this.length,
    this.dimension = 8.0,
    this.spacing = 4.0,
  });
  final int length;
  final double currentPosition;
  final double dimension;
  final double spacing;

  Widget _ellipse({required Color color}) {
    return SizedBox.square(
      dimension: dimension.w,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: const CircleBorder(),
          color: color,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Row(
          children: List.generate(length, (index) {
            return Row(
              children: <Widget>[
                if (index != 0) SizedBox(width: spacing.w),
                _ellipse(color: hintColor),
              ],
            );
          }),
        ),
        Positioned(
          left: (dimension.w + spacing.w) * currentPosition,
          child: _ellipse(color: epicBlue),
        ),
      ],
    );
  }
}
