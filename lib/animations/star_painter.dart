import 'dart:math';
import 'package:flutter/material.dart';

class Star {
  final double x;
  final double y;
  final double size;
  final double alpha;

  Star({required this.x, required this.y, required this.size, required this.alpha});
}

class StarPainter extends CustomPainter {
  final double progress;
  final List<Star> stars;

  StarPainter({required this.progress, required this.stars});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    // Draw Moon
    final moonCenter = Offset(size.width * 0.8, size.height * 0.16);
    const moonRadius = 32.0;

    final moonGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white.withOpacity(0.4),
          const Color(0xFF93C5FD).withOpacity(0.1),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: moonCenter, radius: moonRadius * 2.5));

    canvas.drawCircle(moonCenter, moonRadius * 2.5, moonGlow);

    final moonPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFF8FAFC), Color(0xFFCBD5E1)],
      ).createShader(Rect.fromCircle(center: moonCenter, radius: moonRadius));

    canvas.drawCircle(moonCenter, moonRadius, moonPaint);

    // Moon Shadow / Crescent detail
    final moonShadow = Paint()..color = const Color(0xFF0F172A).withOpacity(0.85);
    canvas.drawCircle(
      Offset(moonCenter.dx - 12, moonCenter.dy - 6),
      moonRadius * 0.85,
      moonShadow,
    );

    // Twinkling Stars
    final starPaint = Paint()..color = Colors.white;
    for (var star in stars) {
      final twinkle = (sin((progress * 2 * pi) + star.x) + 1) / 2;
      starPaint.color = Colors.white.withOpacity((star.alpha * twinkle).clamp(0.2, 1.0));
      canvas.drawCircle(Offset(star.x * size.width, star.y * size.height * 0.5), star.size, starPaint);
    }
  }

  @override
  bool shouldRepaint(covariant StarPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
