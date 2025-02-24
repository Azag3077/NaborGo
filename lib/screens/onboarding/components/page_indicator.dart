import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../constants/color_constants.dart';

class PageIndicator extends StatelessWidget {
  const PageIndicator({
    super.key,
    required this.currentPosition,
    required this.length,
    this.dimension = 10.0,
    this.spacing = 8.0,
  });
  final int length;
  final double currentPosition;
  final double dimension;
  final double spacing;

  Widget _ellipse([bool isIndicator = false]) {
    return SizedBox.square(
      dimension: dimension.w,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isIndicator ? Colors.white : null,
          border: isIndicator
              ? null
              : Border.all(
                  color: Colors.white,
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: spacing.w,
          children: List.generate(length, (index) => _ellipse()),
        ),
        Positioned(
          left: (dimension.w + spacing.w) * currentPosition,
          child: _ellipse(true),
        ),
      ],
    );
  }
}
