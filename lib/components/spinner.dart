import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../constants/color_constants.dart';
import '../constants/text_constants.dart';
import '../constants/text_style_constants.dart';

bool isLoadingDialogVisible = false;

showSpinnerDialog(BuildContext context, {bool canPop = true}) async {
  isLoadingDialogVisible = true;
  try {
    await showAdaptiveDialog(
      context: context,
      barrierColor: Colors.black12,
      builder: (BuildContext context) {
        return BlurryBackground(
          child: SpinnerDialog(
            canPop: canPop,
          ),
        );
      },
    );
  } finally {
    // Ensure flag is always reset even if dialog is dismissed unexpectedly
    isLoadingDialogVisible = false;
  }
}

// Future<void> showLoadingDialog({
//   required BuildContext context,
//   required Future<void> Function(bool Function() isCanceled) request,
// }) async {
//   bool _canceled = false;
//
//   void cancel() {
//     _canceled = true;
//     Navigator.of(context, rootNavigator: true).pop(); // close dialog
//   }
//
//   // Show dialog with cancel button
//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     builder: (_) {
//       return AlertDialog(
//         title: const Text("Loading..."),
//         actions: [
//           TextButton(
//             onPressed: cancel,
//             child: const Text("Cancel"),
//           ),
//         ],
//       );
//     },
//   );
//
//   // Run request with `isCanceled` function
//   try {
//     await request(() => _canceled);
//   } finally {
//     if (!_canceled) {
//       Navigator.of(context, rootNavigator: true).pop();
//     }
//   }
// }
//
// showLoadingDialog1({
//   required BuildContext context,
//   bool canPop = false,
//   required Future<Null> Function(bool isCanceled) request,
// }) {
//   showAdaptiveDialog(
//     context: context,
//     barrierColor: Colors.black12,
//     builder: (BuildContext context) {
//       return BlurryBackground(
//         child: SpinnerDialog(
//           canPop: canPop,
//         ),
//       );
//     },
//   );
//
//   request(false).whenComplete(() {
//     if (context.mounted) pop(context);
//   });
// }

showSuccessDialog({
  required BuildContext context,
  String? image,
  String? title,
  String? subtitle,
  Widget? child,
  required String buttonText,
  required VoidCallback buttonCallback,
}) {
  showAdaptiveDialog(
    context: context,
    barrierColor: Colors.black12,
    builder: (BuildContext context) {
      return BlurryBackground(
        child: SuccessDialog(
          image: image,
          title: title,
          subtitle: subtitle,
          buttonText: buttonText,
          buttonCallback: buttonCallback,
          child: child,
        ),
      );
    },
  );
}

class SpinnerDialog extends StatelessWidget {
  const SpinnerDialog({
    super.key,
    this.canPop = true,
  });

  final bool canPop;

  // void _onPopInvokedWithResult(bool didPop) async {
  //   if (didPop) return;
  //
  //   final context = navigatorKey.currentContext;
  //   if (context == null || !context.mounted) return;
  //
  //   pop(context); // Pop the spinner
  //   final didCancel = await _showCancelDialog(context);
  //
  //   if (!context.mounted) return;
  //
  //   /// User cancelled the request. Dismiss the alert dialog
  //   if (didCancel == true) {
  //     DioClient.cancelToken?.cancel();
  //   }
  //
  //   /// User dismissed the alert dialog. Return the spinner dialog.
  //   // else if (DioClient.cancelToken != null) {
  //   else if (didCancel == false) {
  //     showSpinnerDialog(
  //       context,
  //       canPop: canPop,
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: canPop,
      // onPopInvokedWithResult: (didPop, _) => _onPopInvokedWithResult(didPop),
      child: Center(
        child: Material(
          color: Colors.white,
          elevation: 2,
          shadowColor: epicBlue.withValues(alpha: 0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0.r),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 32.0.w,
              vertical: 24.0.h,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SizedBox(
                  width: 48.0.w,
                  height: 48.0.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 3.5.w,
                    strokeCap: StrokeCap.round,
                    backgroundColor: epicBlueSecondary,
                    color: epicBlue,
                  ),
                ),
                SizedBox(height: 16.0.h),
                Text(
                  Work4MeText.pleaseWait,
                  style: Work4MeTextStyle.caption1Regular.copyWith(
                    color: epicBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Future<bool?> _showCancelDialog(BuildContext context) async {
//   return await showDialog<bool?>(
//     context: context,
//     barrierDismissible: true,
//     builder: (_) => Azag(),
//   );
// }

class SuccessDialog extends StatefulWidget {
  const SuccessDialog({
    super.key,
    this.image,
    this.title,
    this.subtitle,
    this.child,
    required this.buttonText,
    required this.buttonCallback,
  });

  final String? image;
  final String? title;
  final String? subtitle;
  final Widget? child;
  final String buttonText;
  final VoidCallback buttonCallback;

  @override
  State<SuccessDialog> createState() => _SuccessDialogState();
}

class _SuccessDialogState extends State<SuccessDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<double> _checkmarkAnimation;
  late Animation<double> _circleAnimation;

  @override
  void initState() {
    super.initState();
    
    // Add haptic feedback for success celebration
    HapticFeedback.mediumImpact();
    
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.4, curve: Curves.elasticOut),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.3, curve: Curves.easeOut),
    );

    _circleAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.2, 0.6, curve: Curves.easeInOut),
    );

    _checkmarkAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 0.9, curve: Curves.easeOutBack),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28.0.r),
            ),
            elevation: 12,
            shadowColor: Colors.black.withValues(alpha: 0.15),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 32.w,
              vertical: 40.h,
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                // Custom animated checkmark
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return CustomPaint(
                      size: Size(100.w, 100.h),
                      painter: _SuccessCheckmarkPainter(
                        circleProgress: _circleAnimation.value,
                        checkmarkProgress: _checkmarkAnimation.value,
                      ),
                    );
                  },
                ),
                32.0.verticalSpace,
                if (widget.title != null)
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(_fadeAnimation),
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Text(
                        widget.title!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF0E0E0E),
                          fontWeight: FontWeight.w800,
                          fontSize: 26.0.spMin,
                          height: 1.2,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                  ),
                if (widget.subtitle != null) ...[
                  12.0.verticalSpace,
                  SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.3),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: _controller,
                      curve: const Interval(0.1, 0.4, curve: Curves.easeOut),
                    )),
                    child: FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _controller,
                        curve: const Interval(0.1, 0.4, curve: Curves.easeOut),
                      ),
                      child: Text(
                        widget.subtitle!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: const Color(0xFF6B7280),
                          fontSize: 15.5.spMin,
                          height: 1.5,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ],
                if (widget.child != null) ...[
                  24.0.verticalSpace,
                  widget.child!,
                ],
                32.0.verticalSpace,
                SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.5),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: _controller,
                    curve: const Interval(0.2, 0.5, curve: Curves.easeOut),
                  )),
                  child: FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _controller,
                      curve: const Interval(0.2, 0.5, curve: Curves.easeOut),
                    ),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.0.r),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF066DD1), Color(0xFF0B5AB8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: const Color(0xFF066DD1).withValues(alpha: 0.35),
                            offset: Offset(0, 8.0.h),
                            blurRadius: 20.0.r,
                            spreadRadius: 2.r,
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: widget.buttonCallback,
                          borderRadius: BorderRadius.circular(16.0.r),
                          splashColor: Colors.white.withValues(alpha: 0.2),
                          highlightColor: Colors.white.withValues(alpha: 0.1),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              vertical: 18.0.h,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              widget.buttonText,
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16.5.spMin,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Custom painter for animated checkmark
class _SuccessCheckmarkPainter extends CustomPainter {
  final double circleProgress;
  final double checkmarkProgress;

  _SuccessCheckmarkPainter({
    required this.circleProgress,
    required this.checkmarkProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw circle background
    final circlePaint = Paint()
      ..color = const Color(0xFF066DD1).withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, circlePaint);

    // Draw animated circle border
    final circleBorderPaint = Paint()
      ..color = const Color(0xFF066DD1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0
      ..strokeCap = StrokeCap.round;

    final circleRect = Rect.fromCircle(center: center, radius: radius - 2);
    canvas.drawArc(
      circleRect,
      -90 * (3.14159 / 180), // Start from top
      360 * circleProgress * (3.14159 / 180),
      false,
      circleBorderPaint,
    );

    // Draw animated checkmark
    if (checkmarkProgress > 0) {
      final checkPaint = Paint()
        ..color = const Color(0xFF066DD1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      final checkPath = Path();
      
      // Checkmark starting point
      final startPoint = Offset(size.width * 0.25, size.height * 0.5);
      final midPoint = Offset(size.width * 0.45, size.height * 0.68);
      final endPoint = Offset(size.width * 0.75, size.height * 0.35);

      checkPath.moveTo(startPoint.dx, startPoint.dy);
      
      if (checkmarkProgress < 0.5) {
        // Draw first part (to midPoint)
        final progress = checkmarkProgress * 2;
        checkPath.lineTo(
          startPoint.dx + (midPoint.dx - startPoint.dx) * progress,
          startPoint.dy + (midPoint.dy - startPoint.dy) * progress,
        );
      } else {
        // Draw complete first part
        checkPath.lineTo(midPoint.dx, midPoint.dy);
        
        // Draw second part (to endPoint)
        final progress = (checkmarkProgress - 0.5) * 2;
        checkPath.lineTo(
          midPoint.dx + (endPoint.dx - midPoint.dx) * progress,
          midPoint.dy + (endPoint.dy - midPoint.dy) * progress,
        );
      }

      canvas.drawPath(checkPath, checkPaint);
    }
  }

  @override
  bool shouldRepaint(_SuccessCheckmarkPainter oldDelegate) {
    return oldDelegate.circleProgress != circleProgress ||
        oldDelegate.checkmarkProgress != checkmarkProgress;
  }
}

class BlurryBackground extends StatelessWidget {
  const BlurryBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3.0, sigmaY: 3.0),
          child: ColoredBox(
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
        child,
      ],
    );
  }
}

// class Azag extends StatelessWidget {
//   const Azag({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () => pop(context, false),
//       child: Material(
//         color: Colors.transparent,
//         child: GestureDetector(
//           onTap: () {},
//           child: AlertDialog(
//             content: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: <Widget>[
//                 12.0.verticalSpace,
//                 Text(
//                   'Cancel this operation?',
//                   style: TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: 20.0.spMin,
//                   ),
//                 ),
//                 18.0.verticalSpace,
//                 Text(
//                   'Are you sure you want to continue?',
//                   style: TextStyle(
//                     fontSize: 14.0.spMin,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 16.0.verticalSpace,
//                 Row(
//                   spacing: 16.0.w,
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: <Widget>[
//                     Expanded(
//                       child: AppButton.plain(
//                         onPressed: () => pop(context, false),
//                         text: 'Dismiss',
//                       ),
//                     ),
//                     Expanded(
//                       child: AppButton.filledError(
//                         onPressed: () => pop(context, true),
//                         text: 'Cancel',
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
