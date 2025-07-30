import 'package:flutter/material.dart';

class WalletCardPainter extends CustomPainter {
  WalletCardPainter({
    super.repaint,
    required this.borderRadius,
    required this.bgColor,
  });

  final double borderRadius;
  final Color bgColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rRect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(borderRadius),
    );
    canvas.clipRRect(rRect);

    final bgPaint = Paint()..color = bgColor;
    canvas.drawRRect(rRect, bgPaint);

    const ovalRect = Rect.fromLTWH(0, -12.0, 58.0, 54.0);
    final ovalPaint = Paint()..color = const Color(0xFF5696F6);
    canvas.drawOval(ovalRect, ovalPaint);

    final ovalRect1 = Rect.fromLTWH(size.width - 77.0, 42.0, 154.0, 143.0);
    final ovalPaint1 = Paint()
      ..color = const Color(0xFF8BB7F9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawOval(ovalRect1, ovalPaint1);
  }

  @override
  bool shouldRepaint(covariant WalletCardPainter oldDelegate) =>
      bgColor != oldDelegate.bgColor ||
      borderRadius != oldDelegate.borderRadius;
}
