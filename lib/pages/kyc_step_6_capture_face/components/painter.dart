import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class OvalHolePainter extends CustomPainter {
  const OvalHolePainter({
    super.repaint,
    this.onHoleCalculated,
  });

  final void Function(Rect)? onHoleCalculated;

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0.w
      ..style = PaintingStyle.stroke;

    final screenWidth = size.width;
    final screenHeight = size.height;

    // Oval dimensions
    final double horizontalPadding = 55.0.w;
    const aspectRatio = 0.85; // width / height for face
    final double ovalWidth = screenWidth - (horizontalPadding * 2);
    final double ovalHeight = ovalWidth / aspectRatio;

    final Offset center = Offset(screenWidth / 2, screenHeight / 2 - 120);
    final Rect ovalRect = Rect.fromCenter(
      center: center,
      width: ovalWidth,
      height: ovalHeight,
    );

    final overlayPath = Path()..addRect(Rect.fromLTWH(0, 0, screenWidth, screenHeight));
    final holePath = Path()..addOval(ovalRect);
    final dimmedOverlay = Path.combine(PathOperation.difference, overlayPath, holePath);

    canvas.drawPath(dimmedOverlay, overlayPaint);
    canvas.drawOval(ovalRect, borderPaint);

    // Return oval rect if needed
    onHoleCalculated?.call(ovalRect);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
