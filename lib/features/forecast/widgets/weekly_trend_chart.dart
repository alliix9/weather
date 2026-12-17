import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../data/models/forecast_model.dart';
import '../../../providers/settings_provider.dart';

class WeeklyTrendChart extends StatelessWidget {
  final List<DailyForecast> dailyForecast;

  const WeeklyTrendChart({super.key, required this.dailyForecast});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    if (dailyForecast.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.timeline_rounded,
                    color: AppColors.accentAmber, size: 18),
                SizedBox(width: 8),
                Text(
                  'WEEKLY TEMPERATURE RANGE',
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
              height: 120,
              width: double.infinity,
              child: CustomPaint(
                painter: _WeeklyTrendPainter(
                  dailyForecast: dailyForecast,
                  isCelsius: settings.isCelsius,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyTrendPainter extends CustomPainter {
  final List<DailyForecast> dailyForecast;
  final bool isCelsius;

  _WeeklyTrendPainter({
    required this.dailyForecast,
    required this.isCelsius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (dailyForecast.isEmpty || size.isEmpty || size.width <= 0 || size.height <= 30) return;

    final width = size.width;
    final height = size.height - 30;

    final maxTemps = dailyForecast.map((e) => e.tempMaxC).toList();
    final minTemps = dailyForecast.map((e) => e.tempMinC).toList();

    final globalMax = maxTemps.reduce((a, b) => a > b ? a : b);
    final globalMin = minTemps.reduce((a, b) => a < b ? a : b);
    final range = (globalMax - globalMin) == 0 ? 1.0 : (globalMax - globalMin);

    final maxPoints = <Offset>[];
    final minPoints = <Offset>[];

    if (dailyForecast.length <= 1) {
      if (dailyForecast.length == 1) {
        final maxNorm = (dailyForecast[0].tempMaxC - globalMin) / range;
        final minNorm = (dailyForecast[0].tempMinC - globalMin) / range;
        final maxY = height - (maxNorm * (height - 20)) - 10;
        final minY = height - (minNorm * (height - 20)) - 10;
        maxPoints.add(Offset(width / 2, maxY));
        minPoints.add(Offset(width / 2, minY));
      }
    } else {
      final stepX = width / (dailyForecast.length - 1);

      for (int i = 0; i < dailyForecast.length; i++) {
        final x = i * stepX;
        final maxNorm = (dailyForecast[i].tempMaxC - globalMin) / range;
        final minNorm = (dailyForecast[i].tempMinC - globalMin) / range;

        final maxY = height - (maxNorm * (height - 20)) - 10;
        final minY = height - (minNorm * (height - 20)) - 10;

        maxPoints.add(Offset(x, maxY));
        minPoints.add(Offset(x, minY));
      }
    }

    // High temp line & points
    final maxPaint = Paint()
      ..color = AppColors.accentAmber
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    final minPaint = Paint()
      ..color = AppColors.accentCyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    if (maxPoints.length > 1) {
      final maxPath = Path()..moveTo(maxPoints[0].dx, maxPoints[0].dy);
      final minPath = Path()..moveTo(minPoints[0].dx, minPoints[0].dy);

      for (int i = 0; i < maxPoints.length - 1; i++) {
        maxPath.lineTo(maxPoints[i + 1].dx, maxPoints[i + 1].dy);
        minPath.lineTo(minPoints[i + 1].dx, minPoints[i + 1].dy);
      }

      canvas.drawPath(maxPath, maxPaint);
      canvas.drawPath(minPath, minPaint);
    }

    // Draw dots and day labels
    final dotPaint = Paint()..color = Colors.white;

    for (int i = 0; i < dailyForecast.length; i++) {
      canvas.drawCircle(maxPoints[i], 4, dotPaint..color = AppColors.accentAmber);
      canvas.drawCircle(minPoints[i], 4, dotPaint..color = AppColors.accentCyan);

      final dayStr = DateFormatter.formatShortDayName(dailyForecast[i].date);
      final textSpan = TextSpan(
        text: dayStr,
        style: TextStyle(
          color: Colors.white.withOpacity(0.7),
          fontSize: 10,
        ),
      );
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(maxPoints[i].dx - textPainter.width / 2, height + 10),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyTrendPainter oldDelegate) {
    return oldDelegate.dailyForecast != dailyForecast;
  }
}
