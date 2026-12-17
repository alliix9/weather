import 'dart:math';
import 'package:flutter/material.dart';

class RainDrop {
  double x;
  double y;
  double length;
  double speed;
  double opacity;

  RainDrop({
    required this.x,
    required this.y,
    required this.length,
    required this.speed,
    required this.opacity,
  });
}

class RainPainter extends CustomPainter {
  final double progress;
  final bool isThunder;
  final List<RainDrop> drops;

  RainPainter({
    required this.progress,
    required this.drops,
    this.isThunder = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = isThunder ? 1.8 : 1.2
      ..strokeCap = StrokeCap.round;

    for (var drop in drops) {
      final currentY = (drop.y + progress * size.height * drop.speed) % size.height;
      final currentX = (drop.x - (progress * 50)) % size.width;

      paint.color = Colors.white.withOpacity(drop.opacity);

      canvas.drawLine(
        Offset(currentX, currentY),
        Offset(currentX - 6, currentY + drop.length),
        paint,
      );
    }

    // Lightning Flash Overlay
    if (isThunder && (progress > 0.45 && progress < 0.50 || progress > 0.85 && progress < 0.88)) {
      final flashPaint = Paint()..color = Colors.white.withOpacity(0.35);
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), flashPaint);
    }
  }

  @override
  bool shouldRepaint(covariant RainPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isThunder != isThunder;
  }
}
