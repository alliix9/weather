import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/weather_utils.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../data/models/city_location.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/saved_cities_provider.dart';

class CityWeatherCard extends StatelessWidget {
  final CityLocation city;
  final VoidCallback onTap;

  const CityWeatherCard({
    super.key,
    required this.city,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final savedCitiesProvider = Provider.of<SavedCitiesProvider>(context, listen: false);

    final tempStr = city.currentTempC != null
        ? WeatherUtils.formatTemperature(city.currentTempC!, settings.isCelsius)
        : '--°';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        onTap: onTap,
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  city.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  city.country,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  city.conditionText ?? 'Partly Cloudy',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  tempStr,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w200,
                    fontSize: 36,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.star_rounded, color: Colors.amber, size: 24),
                  tooltip: 'Remove from Favorites',
                  onPressed: () {
                    savedCitiesProvider.removeCity(city);
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
