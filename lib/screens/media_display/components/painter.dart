import 'package:flutter/material.dart';

class CheckerPainter extends CustomPainter {
  CheckerPainter({
    super.repaint,
    required this.color,
  });

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path();

    const wid = 25.0;
    const radius = 8.0;
    path.moveTo(size.width - wid, 0.0);
    path.lineTo(size.width - radius, 0.0);
    path.quadraticBezierTo(size.width, 0.0, size.width, radius);
    path.lineTo(size.width, wid);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
