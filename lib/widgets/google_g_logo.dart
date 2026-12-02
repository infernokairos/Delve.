import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Vector-sharp 4-color Google "G" icon.
class GoogleGLogo extends StatelessWidget {
  final double size;

  const GoogleGLogo({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GoogleGLogoPainter(),
    );
  }
}

class _GoogleGLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);
    final stroke = w * 0.19;
    final rect = Rect.fromCircle(center: center, radius: (w - stroke) / 2);

    Paint arcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Red top-left to top-right
    canvas.drawArc(rect, -2.55, 1.85, false, arcPaint(const Color(0xFFEA4335)));
    // Yellow bottom-left
    canvas.drawArc(rect, 2.55, 1.20, false, arcPaint(const Color(0xFFFBBC05)));
    // Green bottom
    canvas.drawArc(rect, 0.72, 1.85, false, arcPaint(const Color(0xFF34A853)));
    // Blue right arc
    canvas.drawArc(rect, -0.05, 0.85, false, arcPaint(const Color(0xFF4285F4)));

    // Blue horizontal bar from center rightwards
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    final barHeight = stroke;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(
          w * 0.50,
          h * 0.50 - barHeight * 0.48,
          (w / 2) - stroke * 0.12,
          barHeight,
        ),
        topRight: Radius.circular(math.min(2, stroke * 0.25)),
        bottomRight: Radius.circular(math.min(2, stroke * 0.25)),
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
