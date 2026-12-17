import 'dart:math';
import '../../core/utils/weather_utils.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../models/city_location.dart';

class MockWeatherService {
  static final Map<String, Map<String, dynamic>> _presetCities = {
    'new york': {
      'name': 'New York',
      'country': 'United States',
      'lat': 40.7128,
      'lon': -74.0060,
      'temp': 22.5,
      'condText': 'Partly Cloudy',
      'condCode': 801,
      'humidity': 62,
      'wind': 14.5,
      'uv': 6.2,
    },
    'london': {
      'name': 'London',
      'country': 'United Kingdom',
      'lat': 51.5074,
      'lon': -0.1278,
      'temp': 16.0,
      'condText': 'Light Rain',
      'condCode': 500,
      'humidity': 82,
      'wind': 18.2,
      'uv': 3.1,
    },
    'tokyo': {
      'name': 'Tokyo',
      'country': 'Japan',
      'lat': 35.6762,
      'lon': 139.6503,
      'temp': 26.8,
      'condText': 'Sunny',
      'condCode': 800,
      'humidity': 55,
      'wind': 9.0,
      'uv': 8.5,
    },
    'paris': {
      'name': 'Paris',
      'country': 'France',
      'lat': 48.8566,
      'lon': 2.3522,
      'temp': 21.0,
      'condText': 'Clear',
      'condCode': 800,
      'humidity': 58,
      'wind': 12.0,
      'uv': 5.8,
    },
    'sydney': {
      'name': 'Sydney',
      'country': 'Australia',
      'lat': -33.8688,
      'lon': 151.2093,
      'temp': 24.5,
      'condText': 'Sunny',
      'condCode': 800,
      'humidity': 60,
      'wind': 16.0,
      'uv': 7.9,
    },
    'dubai': {
      'name': 'Dubai',
      'country': 'United Arab Emirates',
      'lat': 25.2048,
      'lon': 55.2708,
      'temp': 36.2,
      'condText': 'Sunny',
      'condCode': 800,
      'humidity': 40,
      'wind': 11.5,
      'uv': 10.5,
    },
    'cairo': {
      'name': 'Cairo',
      'country': 'Egypt',
      'lat': 30.0444,
      'lon': 31.2357,
      'temp': 31.0,
      'condText': 'Sunny',
      'condCode': 800,
      'humidity': 35,
      'wind': 13.0,
      'uv': 9.2,
    },
    'toronto': {
      'name': 'Toronto',
      'country': 'Canada',
      'lat': 43.6532,
      'lon': -79.3832,
      'temp': 18.4,
      'condText': 'Overcast',
      'condCode': 804,
      'humidity': 70,
      'wind': 15.0,
      'uv': 4.0,
    },
    'reykjavik': {
      'name': 'Reykjavik',
      'country': 'Iceland',
      'lat': 64.1466,
      'lon': -21.9426,
      'temp': 2.5,
      'condText': 'Snow',
      'condCode': 600,
      'humidity': 88,
      'wind': 25.0,
      'uv': 1.0,
    },
  };

  static WeatherModel getMockWeather({
    double lat = 40.7128,
    double lon = -74.0060,
    String? cityName,
  }) {
    final query = (cityName ?? 'New York').toLowerCase();
    final preset = _presetCities[query] ??
        {
          'name': cityName ?? 'New York',
          'country': 'Weather Location',
          'lat': lat,
          'lon': lon,
          'temp': 23.0 + Random().nextDouble() * 4 - 2,
          'condText': 'Partly Cloudy',
          'condCode': 801,
          'humidity': 65,
          'wind': 12.0,
          'uv': 6.0,
        };

    final temp = (preset['temp'] as num).toDouble();
    final condText = preset['condText'] as String;
    final condCode = preset['condCode'] as int;

    final now = DateTime.now();
    final sunrise = DateTime(now.year, now.month, now.day, 6, 15);
    final sunset = DateTime(now.year, now.month, now.day, 19, 45);

    return WeatherModel(
      cityName: preset['name'] as String,
      country: preset['country'] as String,
      tempC: temp,
      feelsLikeC: temp + 1.2,
      tempMinC: temp - 4.5,
      tempMaxC: temp + 5.0,
      conditionText: condText,
      conditionCode: condCode,
      conditionType: WeatherUtils.parseCondition(condText, condCode),
      humidity: (preset['humidity'] as num).toInt(),
      windKmh: (preset['wind'] as num).toDouble(),
      windDegree: 215.0,
      windDirection: 'SW',
      pressureHpa: 1014.5,
      visibilityKm: 10.0,
      uvIndex: (preset['uv'] as num).toDouble(),
      cloudiness: 35,
      dewPointC: temp - 5,
      rainProbability: condText.contains('Rain') ? 75 : 15,
      dateTime: now,
      sunrise: sunrise,
      sunset: sunset,
      latitude: (preset['lat'] as num).toDouble(),
      longitude: (preset['lon'] as num).toDouble(),
    );
  }

  static List<HourlyForecast> getMockHourlyForecast(double baseTempC) {
    final now = DateTime.now();
    return List.generate(24, (index) {
      final hourTime = now.add(Duration(hours: index));
      // Temperature curve simulation over 24 hours
      final hourFactor = sin((hourTime.hour - 6) / 24 * 2 * pi);
      final temp = baseTempC + (hourFactor * 4) + (Random().nextDouble() - 0.5);

      final isRainy = (index % 7 == 3);
      final condText = isRainy ? 'Shower' : (hourTime.hour > 19 || hourTime.hour < 6 ? 'Clear Night' : 'Sunny');

      return HourlyForecast(
        time: hourTime,
        tempC: temp,
        conditionText: condText,
        conditionCode: isRainy ? 500 : 800,
        conditionType: WeatherUtils.parseCondition(condText, isRainy ? 500 : 800),
        rainProbability: isRainy ? 65 : 10 + (index * 3) % 40,
        windKmh: 10.0 + (index % 5) * 2,
        humidity: 50 + (index % 10) * 3,
      );
    });
  }

  static List<DailyForecast> getMockDailyForecast(double baseTempC) {
    final now = DateTime.now();
    final conditions = [
      'Sunny',
      'Partly Cloudy',
      'Light Rain',
      'Thunderstorm',
      'Clear',
      'Mostly Cloudy',
      'Windy',
    ];

    return List.generate(7, (index) {
      final dayDate = now.add(Duration(days: index));
      final condText = conditions[index % conditions.length];
      final condCode = condText == 'Light Rain'
          ? 500
          : (condText == 'Thunderstorm' ? 200 : 800);

      final maxTemp = baseTempC + 3 + (index % 3);
      final minTemp = baseTempC - 4 - (index % 2);

      return DailyForecast(
        date: dayDate,
        conditionText: condText,
        conditionCode: condCode,
        conditionType: WeatherUtils.parseCondition(condText, condCode),
        tempMaxC: maxTemp,
        tempMinC: minTemp,
        rainProbability: condText.contains('Rain') ? 80 : (index * 12) % 50,
        humidity: 55 + (index * 4) % 30,
        windKmh: 12.0 + (index * 2),
        uvIndex: 6.0 + (index % 4),
        summary: 'Expect $condText with temperatures between ${minTemp.round()}° and ${maxTemp.round()}°.',
      );
    });
  }

  static List<CityLocation> searchCities(String query) {
    if (query.trim().isEmpty) return [];
    final q = query.trim().toLowerCase();
    final results = <CityLocation>[];

    _presetCities.forEach((key, val) {
      final name = val['name'] as String;
      final country = val['country'] as String;
      if (name.toLowerCase().contains(q) || country.toLowerCase().contains(q)) {
        results.add(
          CityLocation(
            name: name,
            country: country,
            lat: (val['lat'] as num).toDouble(),
            lon: (val['lon'] as num).toDouble(),
            currentTempC: (val['temp'] as num).toDouble(),
            conditionText: val['condText'] as String,
          ),
        );
      }
    });

    if (results.isEmpty) {
      // Dynamic fallback for any search query
      results.add(
        CityLocation(
          name: query.trim(),
          country: 'Global Location',
          lat: 40.0 + Random().nextDouble() * 10,
          lon: -70.0 + Random().nextDouble() * 10,
          currentTempC: 22.0,
          conditionText: 'Partly Cloudy',
        ),
      );
    }

    return results;
  }
}
