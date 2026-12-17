import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_typography.dart';
import '../../../core/utils/weather_utils.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/weather_model.dart';
import '../../../providers/settings_provider.dart';

class CurrentWeatherHero extends StatelessWidget {
  final WeatherModel weather;

  const CurrentWeatherHero({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final isCelsius = settings.isCelsius;

    final tempStr = WeatherUtils.formatTemperature(weather.tempC, isCelsius);
    final feelsStr = WeatherUtils.formatTemperature(weather.feelsLikeC, isCelsius);
    final maxStr = WeatherUtils.formatTemperature(weather.tempMaxC, isCelsius);
    final minStr = WeatherUtils.formatTemperature(weather.tempMinC, isCelsius);

    final period = WeatherUtils.getPeriodOfDay(
      DateTime.now(),
      weather.sunrise,
      weather.sunset,
    );
    final iconData = WeatherUtils.getWeatherIconData(weather.conditionType, period);

    return Column(
      children: [
        const SizedBox(height: 12),
        // Location & Time Badge
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_on_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 6),
            Text(
              '${weather.cityName}${weather.country.isNotEmpty ? ', ${weather.country}' : ''}',
              style: AppTypography.titleLarge,
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          DateFormatter.formatFullDate(DateTime.now()),
          style: AppTypography.bodyMedium,
        ),
        const SizedBox(height: 24),

        // Hero Temperature Display with Animated Weather Icon
        Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            // Background ambient glow behind temperature
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.12),
                    blurRadius: 50,
                    spreadRadius: 10,
                  ),
                ],
              ),
            ),

            Column(
              children: [
                // Animated Weather Icon
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.8, end: 1.0),
                  duration: const Duration(seconds: 2),
                  curve: Curves.easeInOutBack,
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.15),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          iconData,
                          size: 64,
                          color: Colors.white,
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 16),
                // Main Temperature
                Text(
                  tempStr,
                  style: AppTypography.heroTemperature,
                ),
                // Condition Text
                Text(
                  weather.conditionText.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // High / Low & Feels Like Pills
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Text(
                'H: $maxStr  L: $minStr',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white.withOpacity(0.2)),
              ),
              child: Text(
                'Feels like $feelsStr',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
