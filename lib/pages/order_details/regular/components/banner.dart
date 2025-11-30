
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../components/animated_widgets.dart';

// Provider to track if banner has been shown for this order
final _bannerShownProvider = StateProvider.family<bool, String>((ref, orderId) => false);

class AnimatedAlertBanner extends ConsumerStatefulWidget {
  const AnimatedAlertBanner({
    super.key,
    required this.child,
    this.onComplete,
    this.target,
    this.delay,
    this.duration,
    this.borderRadius = BorderRadius.zero,
    this.orderId,
  });

  final Widget child;
  final VoidCallback? onComplete;
  final double? target;
  final Duration? delay;
  final Duration? duration;
  final BorderRadius borderRadius;
  final String? orderId;

  @override
  ConsumerState<AnimatedAlertBanner> createState() =>
      _AnimatedAlertBannerState();
}

class _AnimatedAlertBannerState extends ConsumerState<AnimatedAlertBanner> {
  late final ValueNotifier<bool> _valueNotifier;
  bool _hasBeenShown = false;

  @override
  void initState() {
    super.initState();
    
    // Check if this banner has been shown before
    if (widget.orderId != null) {
      _hasBeenShown = ref.read(_bannerShownProvider(widget.orderId!));
    }
    
    // If already shown, display immediately. Otherwise, animate in.
    _valueNotifier = ValueNotifier<bool>(_hasBeenShown);
    
    if (!_hasBeenShown) {
      // First time showing - animate immediately (no delay)
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateValue());
    }
  }

  void _updateValue() {
    if (!mounted) return;
    
    setState(() => _valueNotifier.value = true);
    
    // Mark as shown
    if (widget.orderId != null) {
      ref.read(_bannerShownProvider(widget.orderId!).notifier).state = true;
    }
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
          child: _hasBeenShown
              ? child  // No animation if already shown
              : child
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
