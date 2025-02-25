import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';

class PageIndicator extends StatelessWidget {
  const PageIndicator({
    super.key,
    required this.currentIndex,
    required this.length,
    this.fill = false,
    this.height,
    this.activeWidth,
    this.inactiveWidth,
    this.spacing,
    this.activeColor,
    this.inactiveColor,
    this.inactiveBorderColor,
  });

  final bool fill;
  final int length;
  final int currentIndex;
  final double? height;
  final double? activeWidth;
  final double? inactiveWidth;
  final double? spacing;
  final Color? activeColor;
  final Color? inactiveColor;
  final Color? inactiveBorderColor;

  double get _height => height ?? 10.0.w;

  double get _activeWidth => activeWidth ?? 10.0.w;

  double get _inactiveWidth => inactiveWidth ?? _activeWidth;

  double get _spacing => spacing ?? 8.0.w;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: _spacing,
      children: List.generate(
        length,
        (index) {
          final active = fill ? index <= currentIndex : index == currentIndex;

          return SizedBox(
            width: active ? _activeWidth : _inactiveWidth,
            height: _height,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: active ? activeColor ?? epicBlue : inactiveColor,
                border: active
                    ? null
                    : Border.all(color: inactiveBorderColor ?? epicBlue),
                borderRadius: BorderRadius.circular(_height / 2),
              ),
            ),
          );
        },
      ),
    );
  }
}
