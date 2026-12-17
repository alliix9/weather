import 'dart:math';
import 'package:flutter/material.dart';

class SunPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0 animation
  final bool isSunset;

  SunPainter({required this.progress, this.isSunset = false});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final center = Offset(size.width * 0.75, size.height * (isSunset ? 0.28 : 0.18));
    final sunRadius = isSunset ? 48.0 : 42.0;

    // Outer glow radial gradient
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: isSunset
            ? [
                const Color(0xFFF97316).withOpacity(0.6),
                const Color(0xFFEF4444).withOpacity(0.3),
                Colors.transparent,
              ]
            : [
                const Color(0xFFFBBF24).withOpacity(0.5),
                const Color(0xFF60A5FA).withOpacity(0.2),
                Colors.transparent,
              ],
        stops: const [0.2, 0.6, 1.0],
      ).createShader(
        Rect.fromCircle(center: center, radius: sunRadius * 3.5),
      );

    canvas.drawCircle(center, sunRadius * 3.5, glowPaint);

    // Rotating Sun Rays
    final rayPaint = Paint()
      ..color = (isSunset ? const Color(0xFFF97316) : const Color(0xFFFDE047))
          .withOpacity(0.35)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final numRays = 12;
    for (int i = 0; i < numRays; i++) {
      final angle = (i * (2 * pi / numRays)) + (progress * 2 * pi);
      final rayStart = Offset(
        center.dx + (sunRadius + 10) * cos(angle),
        center.dy + (sunRadius + 10) * sin(angle),
      );
      final rayEnd = Offset(
        center.dx + (sunRadius + 26) * cos(angle),
        center.dy + (sunRadius + 26) * sin(angle),
      );
      canvas.drawLine(rayStart, rayEnd, rayPaint);
    }

    // Core Sun Disk
    final sunPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isSunset
            ? [const Color(0xFFFDE047), const Color(0xFFF97316)]
            : [const Color(0xFFFFFFFF), const Color(0xFFFBBF24)],
      ).createShader(
        Rect.fromCircle(center: center, radius: sunRadius),
      );

    canvas.drawCircle(center, sunRadius, sunPaint);
  }

  @override
  bool shouldRepaint(covariant SunPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isSunset != isSunset;
  }
}
