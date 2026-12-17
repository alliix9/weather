import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../data/models/weather_model.dart';

class SunPhaseCard extends StatelessWidget {
  final WeatherModel weather;

  const SunPhaseCard({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    final sunriseTime = weather.sunrise ?? DateTime.now().copyWith(hour: 6, minute: 15);
    final sunsetTime = weather.sunset ?? DateTime.now().copyWith(hour: 19, minute: 45);

    final now = DateTime.now();
    double sunProgress = 0.5;

    if (now.isBefore(sunriseTime)) {
      sunProgress = 0.0;
    } else if (now.isAfter(sunsetTime)) {
      sunProgress = 1.0;
    } else {
      final totalMinutes = sunsetTime.difference(sunriseTime).inMinutes;
      final currentMinutes = now.difference(sunriseTime).inMinutes;
      if (totalMinutes > 0) {
        sunProgress = (currentMinutes / totalMinutes).clamp(0.0, 1.0);
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Row(
              children: [
                Icon(Icons.wb_twilight_rounded, color: AppColors.accentAmber, size: 18),
                SizedBox(width: 8),
                Text(
                  'SUN & MOON TRACKER',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1.1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 70,
              width: double.infinity,
              child: CustomPaint(
                painter: _SunArcPainter(progress: sunProgress),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.wb_sunny_outlined,
                        color: AppColors.accentAmber, size: 18),
                    const SizedBox(width: 6),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SUNRISE',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          DateFormatter.formatTime(sunriseTime),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'SUNSET',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          DateFormatter.formatTime(sunsetTime),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.nightlight_round,
                        color: AppColors.accentPurple, size: 18),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SunArcPainter extends CustomPainter {
  final double progress;

  _SunArcPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || size.width <= 0 || size.height <= 0) return;

    final width = size.width;
    final height = size.height;

    final path = Path();
    path.moveTo(10, height - 10);
    path.quadraticBezierTo(width / 2, -20, width - 10, height - 10);

    // Track arc
    final trackPaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, trackPaint);

    // Sun position computation along curve
    final t = progress;
    final p0 = Offset(10, height - 10);
    final p1 = Offset(width / 2, -20);
    final p2 = Offset(width - 10, height - 10);

    final sunX = (1 - t) * (1 - t) * p0.dx + 2 * (1 - t) * t * p1.dx + t * t * p2.dx;
    final sunY = (1 - t) * (1 - t) * p0.dy + 2 * (1 - t) * t * p1.dy + t * t * p2.dy;

    final sunCenter = Offset(sunX, sunY);

    // Sun Glow & Circle
    final sunGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.accentAmber,
          AppColors.accentAmber.withOpacity(0.3),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: sunCenter, radius: 18));

    canvas.drawCircle(sunCenter, 18, sunGlow);

    final sunPaint = Paint()..color = AppColors.accentAmber;
    canvas.drawCircle(sunCenter, 7, sunPaint);
  }

  @override
  bool shouldRepaint(covariant _SunArcPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
