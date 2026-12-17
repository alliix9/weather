import 'dart:math';
import 'package:flutter/material.dart';

class Flake {
  double x;
  double y;
  double radius;
  double speed;
  double opacity;

  Flake({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
    required this.opacity,
  });
}

class SnowPainter extends CustomPainter {
  final double progress;
  final List<Flake> flakes;

  SnowPainter({required this.progress, required this.flakes});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final paint = Paint()..color = Colors.white;

    for (var flake in flakes) {
      final currentY = (flake.y + progress * size.height * flake.speed) % size.height;
      final currentX = flake.x + sin(progress * 2 * pi + flake.y) * 15;

      paint.color = Colors.white.withOpacity(flake.opacity);
      canvas.drawCircle(Offset(currentX, currentY), flake.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SnowPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
