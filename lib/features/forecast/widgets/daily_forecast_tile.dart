import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/weather_utils.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../data/models/forecast_model.dart';
import '../../../providers/settings_provider.dart';

class DailyForecastTile extends StatefulWidget {
  final DailyForecast forecast;
  final double globalMinTemp;
  final double globalMaxTemp;

  const DailyForecastTile({
    super.key,
    required this.forecast,
    required this.globalMinTemp,
    required this.globalMaxTemp,
  });

  @override
  State<DailyForecastTile> createState() => _DailyForecastTileState();
}

class _DailyForecastTileState extends State<DailyForecastTile> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    final isToday = widget.forecast.date.day == DateTime.now().day;
    final dayName = isToday ? 'Today' : DateFormatter.formatShortDayName(widget.forecast.date);
    final iconData = WeatherUtils.getWeatherIconData(
      widget.forecast.conditionType,
      TimeOfDayPeriod.day,
    );

    final minTempStr = WeatherUtils.formatTemperature(widget.forecast.tempMinC, settings.isCelsius);
    final maxTempStr = WeatherUtils.formatTemperature(widget.forecast.tempMaxC, settings.isCelsius);

    // Temperature bar ratio calculation
    final totalRange = (widget.globalMaxTemp - widget.globalMinTemp) == 0
        ? 1.0
        : (widget.globalMaxTemp - widget.globalMinTemp);

    final startRatio = ((widget.forecast.tempMinC - widget.globalMinTemp) / totalRange).clamp(0.0, 1.0);
    final endRatio = ((widget.forecast.tempMaxC - widget.globalMinTemp) / totalRange).clamp(0.0, 1.0);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        child: Column(
          children: [
            Row(
              children: [
                // Day name
                SizedBox(
                  width: 64,
                  child: Text(
                    dayName,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: isToday ? FontWeight.bold : FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),

                // Icon & Rain Probability
                Row(
                  children: [
                    Icon(iconData, color: Colors.white, size: 24),
                    const SizedBox(width: 8),
                    if (widget.forecast.rainProbability > 20)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.4),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${widget.forecast.rainProbability}%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const Spacer(),

                // Min temp label
                SizedBox(
                  width: 36,
                  child: Text(
                    minTempStr,
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontWeight: FontWeight.w500,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Temperature range visual indicator bar
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      return Stack(
                        children: [
                          Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          Positioned(
                            left: width * startRatio,
                            width: (width * (endRatio - startRatio)).clamp(12.0, width),
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppColors.accentCyan,
                                    AppColors.accentAmber,
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(width: 10),

                // Max temp label
                SizedBox(
                  width: 36,
                  child: Text(
                    maxTempStr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
              ],
            ),

            // Expandable details
            if (_isExpanded) ...[
              const Divider(color: Colors.white24, height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildDetailItem(
                      Icons.air_rounded,
                      'WIND',
                      '${widget.forecast.windKmh.round()} km/h',
                    ),
                    _buildDetailItem(
                      Icons.water_drop_rounded,
                      'HUMIDITY',
                      '${widget.forecast.humidity}%',
                    ),
                    _buildDetailItem(
                      Icons.wb_sunny_rounded,
                      'UV INDEX',
                      '${widget.forecast.uvIndex.toStringAsFixed(1)}',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.forecast.summary,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
