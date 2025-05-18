import 'package:flutter/material.dart';

import '../core/extensions/num_duration.dart';

class CustomAnimatedSwitcher extends StatelessWidget {
  const CustomAnimatedSwitcher({
    super.key,
    required this.value,
    required this.child,
    this.placeholder,
    this.axis = Axis.vertical,
  });

  final bool value;
  final Widget child;
  final Axis axis;
  final Widget? placeholder;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: 300.ms,
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SizeTransition(
            sizeFactor: animation,
            axis: axis,
            child: child,
          ),
        );
      },
      child: value
          ? SizedBox(
              key: ValueKey<bool>(value),
              child: child,
            )
          // : placeholder ?? SizedBox.shrink(key: ValueKey<bool>(value)),
          : SizedBox(
              key: ValueKey<bool>(value),
              child: placeholder,
            ),
    );
  }
}
