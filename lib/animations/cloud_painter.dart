import 'package:flutter/material.dart';

class CloudPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  CloudPainter({required this.progress, this.isDark = false});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final cloudColor = isDark
        ? const Color(0xFF334155).withOpacity(0.55)
        : Colors.white.withOpacity(0.35);

    final paint = Paint()
      ..color = cloudColor
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16);

    final shiftX = progress * size.width;

    // Draw three cloud clusters drifting across the screen
    _drawSingleCloud(canvas, size, Offset((shiftX) % (size.width + 200) - 100, size.height * 0.15), 1.0, paint);
    _drawSingleCloud(canvas, size, Offset(((shiftX * 0.7) + 180) % (size.width + 240) - 120, size.height * 0.28), 0.75, paint);
    _drawSingleCloud(canvas, size, Offset(((shiftX * 0.4) + 320) % (size.width + 200) - 100, size.height * 0.10), 0.6, paint);
  }

  void _drawSingleCloud(Canvas canvas, Size size, Offset origin, double scale, Paint paint) {
    final r = 40.0 * scale;
    canvas.drawCircle(origin, r, paint);
    canvas.drawCircle(Offset(origin.dx + r * 0.8, origin.dy - r * 0.4), r * 0.85, paint);
    canvas.drawCircle(Offset(origin.dx + r * 1.6, origin.dy), r * 0.75, paint);
    canvas.drawCircle(Offset(origin.dx + r * 0.7, origin.dy + r * 0.3), r * 0.9, paint);
  }

  @override
  bool shouldRepaint(covariant CloudPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isDark != isDark;
  }
}
