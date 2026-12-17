import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/weather_utils.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../data/models/forecast_model.dart';
import '../../../providers/settings_provider.dart';

class HourlyForecastList extends StatelessWidget {
  final List<HourlyForecast> forecast;

  const HourlyForecastList({super.key, required this.forecast});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    if (forecast.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            children: [
              Icon(Icons.access_time_rounded, color: Colors.white, size: 18),
              SizedBox(width: 8),
              Text(
                'HOURLY FORECAST',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 145,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: forecast.length,
            itemBuilder: (context, index) {
              final item = forecast[index];
              final isCurrentHour = index == 0;
              final hourStr = isCurrentHour ? 'Now' : DateFormatter.formatHour(item.time);
              final tempStr = WeatherUtils.formatTemperature(item.tempC, settings.isCelsius);
              final period = WeatherUtils.getPeriodOfDay(item.time, null, null);
              final iconData = WeatherUtils.getWeatherIconData(item.conditionType, period);

              return Container(
                width: 85,
                margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  hasGlow: isCurrentHour,
                  borderRadius: 20,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        hourStr,
                        style: TextStyle(
                          color: isCurrentHour ? Colors.white : Colors.white.withOpacity(0.8),
                          fontWeight: isCurrentHour ? FontWeight.bold : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                      Icon(
                        iconData,
                        color: isCurrentHour ? AppColors.accentAmber : Colors.white,
                        size: 26,
                      ),
                      if (item.rainProbability > 20)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primaryBlue.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${item.rainProbability}%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 14),
                      Text(
                        tempStr,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: isCurrentHour ? FontWeight.w800 : FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
