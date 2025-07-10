import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HolePainter extends CustomPainter {
  const HolePainter({
    super.repaint,
    this.onHoleCalculated,
  });

  final void Function(RRect)? onHoleCalculated;

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()
      ..color = Colors.black.withValues(alpha: .7)
      // ..color = Colors.black.withValues(alpha: .0)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.0.w
      ..style = PaintingStyle.stroke;

    final screenWidth = size.width;
    final screenHeight = size.height;

    // Card dimensions
    const horizontalPadding = 18.0;
    final double cardWidth = min(360, screenWidth - (horizontalPadding * 2));
    const aspectRatio = 1.6; // width / height
    double cardHeight = cardWidth / aspectRatio;

    // Cap the card height if it's too tall
    if (cardHeight + 100 > screenHeight) {
      cardHeight = screenHeight - 100;
    }

    final center = Offset(
      screenWidth / 2,
      screenHeight / 2 - 0,
    );
    final rRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: center,
        width: cardWidth,
        height: cardHeight,
      ),
      Radius.circular(16.0.r),
    );

    final overlay = Path()
      ..addRect(Rect.fromLTWH(0, 0, screenWidth, screenHeight));
    final hole = Path()..addRRect(rRect);
    final dimmedOverlay = Path.combine(PathOperation.difference, overlay, hole);

    canvas.drawPath(dimmedOverlay, overlayPaint);
    canvas.drawRRect(rRect, borderPaint);

    // Send back the calculated hole
    onHoleCalculated?.call(rRect);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
