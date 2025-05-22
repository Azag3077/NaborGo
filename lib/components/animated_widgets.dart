import 'package:flutter/material.dart';

import '../core/extensions/num_duration.dart';

class CustomAnimatedSwitcher extends StatelessWidget {
  const CustomAnimatedSwitcher({
    super.key,
    required this.value,
    required this.child,
    this.placeholder,
    this.duration,
    this.axis = Axis.vertical,
    this.borderRadius = BorderRadius.zero,
  });

  final bool value;
  final Widget child;
  final Axis axis;
  final Widget? placeholder;
  final Duration? duration;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: AnimatedSwitcher(
        duration: duration ?? 300.ms,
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
            : SizedBox(
                key: ValueKey<bool>(value),
                child: placeholder,
              ),
      ),
    );
  }
}
