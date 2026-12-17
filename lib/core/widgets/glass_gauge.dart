import 'dart:math';
import 'package:flutter/material.dart';

class CircularGlassGauge extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final String label;
  final String valueText;
  final Color color;
  final double size;

  const CircularGlassGauge({
    super.key,
    required this.value,
    required this.label,
    required this.valueText,
    this.color = Colors.blueAccent,
    this.size = 90,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _GaugePainter(
              progress: value.clamp(0.0, 1.0),
              gaugeColor: color,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                valueText,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.7),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double progress;
  final Color gaugeColor;

  _GaugePainter({required this.progress, required this.gaugeColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || size.width <= 12 || size.height <= 0) return;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - 12) / 2;
    const startAngle = -pi * 0.75;
    const sweepAngle = pi * 1.5;

    // Track
    final trackPaint = Paint()
      ..color = Colors.white.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      trackPaint,
    );

    // Active arc
    final activePaint = Paint()
      ..shader = LinearGradient(
        colors: [gaugeColor, gaugeColor.withOpacity(0.7), Colors.white],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle * progress,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.gaugeColor != gaugeColor;
  }
}
