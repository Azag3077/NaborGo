
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/animated_widgets.dart';
class AnimatedAlertBanner extends ConsumerStatefulWidget {
  const AnimatedAlertBanner({
    super.key,
    required this.child,
    this.onComplete,
    this.target,
    this.delay,
    this.duration,
    this.borderRadius = BorderRadius.zero,
  });

  final Widget child;
  final VoidCallback? onComplete;
  final double? target;
  final Duration? delay;
  final Duration? duration;
  final BorderRadius borderRadius;

  @override
  ConsumerState<AnimatedAlertBanner> createState() =>
      _AnimatedAlertBannerState();
}

class _AnimatedAlertBannerState extends ConsumerState<AnimatedAlertBanner> {
  final _valueNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();

    Future.delayed(widget.delay ?? 1.seconds, _updateValue);
  }

  void _updateValue() {
    if (!mounted) return;

    setState(() => _valueNotifier.value = true);
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    final onComplete = widget.onComplete;
    final target = widget.target;
    final duration = widget.duration;
    final borderRadius = widget.borderRadius;

    return ValueListenableBuilder<bool>(
      valueListenable: _valueNotifier,
      builder: (context, value, _) {
        return CustomAnimatedSwitcher(
          borderRadius: borderRadius,
          duration: duration ?? 300.ms,
          value: target != null || value,
          child: child
              .animate(
                onComplete: (_) => onComplete?.call(),
                onPlay: (con) => con.forward(from: 1),
              )
              .fadeIn(duration: 600.ms)
              .scale(begin: const Offset(0.8, 0.8), duration: 400.ms)
              .moveY(begin: 50, duration: 400.ms),
        );
      },
    );
  }
}
