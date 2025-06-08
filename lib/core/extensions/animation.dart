import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

// List<Effect> get bounceInEffects => [
//   FadeEffect(duration: 500.ms, curve: Curves.easeOut),
//   SlideEffect(
//     begin: const Offset(0, 0.3),
//     end: const Offset(0, 0),
//     duration: 500.ms,
//     curve: Curves.easeOut,
//   ),
//   SlideEffect(
//     begin: const Offset(0, 0),
//     end: const Offset(0, -0.02),
//     duration: 200.ms,
//     curve: Curves.easeOut,
//     delay: 500.ms, // starts after first SlideEffect
//   ),
//   ThenEffect(),
//   SlideEffect(
//     begin: const Offset(0, -0.02),
//     end: const Offset(0, 0),
//     duration: 150.ms,
//     curve: Curves.easeIn,
//     delay: 700.ms, // starts after previous SlideEffect
//   ),
// ];

extension FancyAnimation on Widget {
  Widget animateBaseButton() {
    return animate()
        .fadeIn(duration: 500.ms, curve: Curves.easeOut)
        .slideY(
          begin: 0.3,
          end: 0.0,
          duration: 500.ms,
          curve: Curves.easeOut,
        )
        .then()
        .slideY(
          begin: 0.0,
          end: -0.02,
          duration: 200.ms,
          curve: Curves.easeOut,
        )
        .slideY(
          begin: -0.02,
          end: 0.0,
          duration: 150.ms,
          curve: Curves.easeIn,
        );
  }
}
