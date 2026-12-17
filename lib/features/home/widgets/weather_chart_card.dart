import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/weather_utils.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../data/models/forecast_model.dart';
import '../../../providers/settings_provider.dart';

class WeatherChartCard extends StatefulWidget {
  final List<HourlyForecast> hourlyForecast;

  const WeatherChartCard({super.key, required this.hourlyForecast});

  @override
  State<WeatherChartCard> createState() => _WeatherChartCardState();
}

class _WeatherChartCardState extends State<WeatherChartCard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    if (widget.hourlyForecast.isEmpty) {
      return const SizedBox.shrink();
    }

    final items = widget.hourlyForecast.take(12).toList();
    final selectedItem = items[_selectedIndex.clamp(0, items.length - 1)];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.show_chart_rounded,
                        color: AppColors.accentCyan, size: 18),
                    SizedBox(width: 8),
                    Text(
                      '24-HOUR TEMP TREND',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${DateFormatter.formatHour(selectedItem.time)}: ${WeatherUtils.formatTemperature(selectedItem.tempC, settings.isCelsius)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 140,
              width: double.infinity,
              child: GestureDetector(
                onPanUpdate: (details) => _updateSelection(details.localPosition, items.length),
                onTapDown: (details) => _updateSelection(details.localPosition, items.length),
                child: CustomPaint(
                  painter: _HourlyChartPainter(
                    items: items,
                    selectedIndex: _selectedIndex,
                    isCelsius: settings.isCelsius,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _updateSelection(Offset localPos, int totalCount) {
    if (totalCount <= 0) return;
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final width = renderBox.size.width - 32;
    final itemWidth = totalCount > 1 ? width / totalCount : width;
    if (itemWidth <= 0) return;
    final index = (localPos.dx / itemWidth).floor().clamp(0, totalCount - 1);
    setState(() {
      _selectedIndex = index;
    });
  }
}

class _HourlyChartPainter extends CustomPainter {
  final List<HourlyForecast> items;
  final int selectedIndex;
  final bool isCelsius;

  _HourlyChartPainter({
    required this.items,
    required this.selectedIndex,
    required this.isCelsius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (items.isEmpty || size.isEmpty || size.width <= 0 || size.height <= 20) return;

    final width = size.width;
    final height = size.height - 20;

    final temps = items.map((e) => e.tempC).toList();
    final minTemp = temps.reduce((a, b) => a < b ? a : b);
    final maxTemp = temps.reduce((a, b) => a > b ? a : b);
    final range = (maxTemp - minTemp) == 0 ? 1.0 : (maxTemp - minTemp);

    final points = <Offset>[];
    if (items.length <= 1) {
      if (items.length == 1) {
        final normY = (items[0].tempC - minTemp) / range;
        final y = height - (normY * (height - 30)) - 15;
        points.add(Offset(width / 2, y));
      }
    } else {
      final stepX = width / (items.length - 1);

      for (int i = 0; i < items.length; i++) {
        final normY = (items[i].tempC - minTemp) / range;
        final x = i * stepX;
        final y = height - (normY * (height - 30)) - 15;
        points.add(Offset(x, y));
      }
    }

    if (points.length > 1) {
      // Spline curve path
      final path = Path();
      path.moveTo(points[0].dx, points[0].dy);

      for (int i = 0; i < points.length - 1; i++) {
        final p1 = points[i];
        final p2 = points[i + 1];
        final controlP1 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p1.dy);
        final controlP2 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p2.dy);
        path.cubicTo(controlP1.dx, controlP1.dy, controlP2.dx, controlP2.dy, p2.dx, p2.dy);
      }

      // Gradient fill under path
      final fillPath = Path.from(path);
      fillPath.lineTo(points.last.dx, height + 20);
      fillPath.lineTo(points.first.dx, height + 20);
      fillPath.close();

      final fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.accentCyan.withOpacity(0.35),
            AppColors.accentCyan.withOpacity(0.0),
          ],
        ).createShader(Rect.fromLTWH(0, 0, width, height));

      canvas.drawPath(fillPath, fillPaint);

      // Curve Line Stroke
      final linePaint = Paint()
        ..color = AppColors.accentCyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round;

      canvas.drawPath(path, linePaint);
    }

    // Selected point highlight
    if (selectedIndex < points.length) {
      final selPoint = points[selectedIndex];

      // Vertical guide line
      final guidePaint = Paint()
        ..color = Colors.white.withOpacity(0.4)
        ..strokeWidth = 1.2;

      canvas.drawLine(
        Offset(selPoint.dx, 0),
        Offset(selPoint.dx, height + 10),
        guidePaint,
      );

      // Selected Outer Glow Circle
      final glowPaint = Paint()
        ..color = Colors.white.withOpacity(0.4)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(selPoint, 10, glowPaint);

      final circlePaint = Paint()
        ..color = AppColors.accentCyan
        ..style = PaintingStyle.fill;
      canvas.drawCircle(selPoint, 6, circlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _HourlyChartPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex || oldDelegate.items != items;
  }
}
