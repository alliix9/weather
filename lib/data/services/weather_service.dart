import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'mock_weather_service.dart';
import '../../core/utils/weather_utils.dart';
import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../models/city_location.dart';

class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<String> validateApiKey() async {
    if (!ApiConfig.hasValidKey) return 'No API key found in .env';

    final uri = Uri.https('api.openweathermap.org', '/data/2.5/weather', {
      'q': 'Islamabad,PK',
      'appid': ApiConfig.apiKey,
    });

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return 'Connected to OpenWeatherMap';
      }
      if (response.statusCode == 401) {
        return 'OpenWeatherMap rejected this key (401). Check the key and confirm API access is activated.';
      }
      if (response.statusCode == 429) {
        return 'OpenWeatherMap request limit reached (429). Check your plan and usage.';
      }
      return 'OpenWeatherMap returned HTTP ${response.statusCode}.';
    } on Exception {
      return 'Could not reach OpenWeatherMap. Check your internet connection.';
    }
  }

  Future<WeatherModel> getCurrentWeather({
    required double lat,
    required double lon,
    String? cityName,
  }) async {
    if (!ApiConfig.hasValidKey) {
      return MockWeatherService.getMockWeather(
        lat: lat,
        lon: lon,
        cityName: cityName,
      );
    }

    try {
      if (ApiConfig.provider == ApiProvider.openWeatherMap) {
        final url = Uri.parse(
          '${ApiConfig.openWeatherMapBaseUrl}/weather?lat=$lat&lon=$lon&units=metric&appid=${ApiConfig.apiKey}',
        );
        final response = await _client
            .get(url)
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          final json = jsonDecode(response.body);
          return WeatherModel.fromOpenWeatherMapJson(json);
        }
        throw WeatherApiException(_apiErrorMessage(response.statusCode));
      } else {
        final queryParam = cityName ?? '$lat,$lon';
        final url = Uri.parse(
          '${ApiConfig.weatherApiBaseUrl}/current.json?key=${ApiConfig.apiKey}&q=$queryParam',
        );
        final response = await _client
            .get(url)
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          final json = jsonDecode(response.body);
          return WeatherModel.fromWeatherApiJson(json);
        }
        throw WeatherApiException(
          'WeatherAPI returned HTTP ${response.statusCode}. Check the key and API access.',
        );
      }
    } on WeatherApiException {
      rethrow;
    } on Exception {
      throw WeatherApiException(
        'Could not reach the weather service. Check your internet connection.',
      );
    }
  }

  String _apiErrorMessage(int statusCode) {
    if (statusCode == 401) {
      return 'OpenWeatherMap rejected the API key (401). Check .env and confirm the key is activated.';
    }
    if (statusCode == 429) {
      return 'OpenWeatherMap request limit reached (429). Check your plan and usage.';
    }
    return 'OpenWeatherMap returned HTTP $statusCode.';
  }

  Future<List<HourlyForecast>> getHourlyForecast({
    required double lat,
    required double lon,
    required double baseTempC,
  }) async {
    if (!ApiConfig.hasValidKey) {
      return MockWeatherService.getMockHourlyForecast(baseTempC);
    }

    try {
      if (ApiConfig.provider == ApiProvider.openWeatherMap) {
        final url = Uri.parse(
          '${ApiConfig.openWeatherMapBaseUrl}/forecast?lat=$lat&lon=$lon&units=metric&appid=${ApiConfig.apiKey}',
        );
        final response = await _client
            .get(url)
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          final json = jsonDecode(response.body);
          final list = json['list'] as List? ?? [];
          return list
              .take(24)
              .map((item) => HourlyForecast.fromOpenWeatherJson(item))
              .toList();
        }
      }
    } catch (_) {}

    return MockWeatherService.getMockHourlyForecast(baseTempC);
  }

  Future<List<DailyForecast>> getDailyForecast({
    required double lat,
    required double lon,
    required double baseTempC,
  }) async {
    if (!ApiConfig.hasValidKey) {
      return MockWeatherService.getMockDailyForecast(baseTempC);
    }

    try {
      if (ApiConfig.provider == ApiProvider.openWeatherMap) {
        final oneCallUrl = Uri.parse(
          'https://api.openweathermap.org/data/3.0/onecall'
          '?lat=$lat&lon=$lon&exclude=current,minutely,hourly,alerts'
          '&units=metric&appid=${ApiConfig.apiKey}',
        );
        final oneCallResponse = await _client
            .get(oneCallUrl)
            .timeout(const Duration(seconds: 10));
        if (oneCallResponse.statusCode == 200) {
          final json = jsonDecode(oneCallResponse.body);
          final daily = json['daily'] as List?;
          if (daily != null && daily.isNotEmpty) {
            return daily.take(7).map((item) {
              final map = item as Map<String, dynamic>;
              final temp = map['temp'] as Map<String, dynamic>? ?? {};
              final weatherList = map['weather'] as List? ?? [];
              final weather = weatherList.isNotEmpty
                  ? weatherList.first as Map<String, dynamic>
                  : <String, dynamic>{};
              final min = (temp['min'] as num?)?.toDouble() ?? baseTempC - 3;
              final max = (temp['max'] as num?)?.toDouble() ?? baseTempC + 3;
              final pop = (map['pop'] as num?)?.toDouble() ?? 0.0;
              final code = (weather['id'] as num?)?.toInt() ?? 800;
              final text = weather['main']?.toString() ?? 'Clear';
              final dt = (map['dt'] as num?)?.toInt() ?? 0;
              final wind = (map['wind_speed'] as num?)?.toDouble() ?? 0.0;
              final humidity = (map['humidity'] as num?)?.toInt() ?? 50;
              final uv = (map['uvi'] as num?)?.toDouble() ?? 0.0;
              return DailyForecast(
                date: DateTime.fromMillisecondsSinceEpoch(dt * 1000),
                conditionText: text,
                conditionCode: code,
                conditionType: WeatherUtils.parseCondition(text, code),
                tempMaxC: max,
                tempMinC: min,
                rainProbability: (pop * 100).round(),
                humidity: humidity,
                windKmh: wind * 3.6,
                uvIndex: uv,
                summary:
                    'Expect $text with temperatures between ${min.round()}° and ${max.round()}°.',
              );
            }).toList();
          }
        }

        // Fallback to the 5-day / 3-hour forecast endpoint.
        final forecastUrl = Uri.parse(
          '${ApiConfig.openWeatherMapBaseUrl}/forecast'
          '?lat=$lat&lon=$lon&units=metric&appid=${ApiConfig.apiKey}',
        );
        final forecastResponse = await _client
            .get(forecastUrl)
            .timeout(const Duration(seconds: 10));
        if (forecastResponse.statusCode == 200) {
          final json = jsonDecode(forecastResponse.body);
          final list = json['list'] as List? ?? [];
          final grouped = <String, List<Map<String, dynamic>>>{};
          for (final item in list) {
            final map = item as Map<String, dynamic>;
            final dt = (map['dt'] as num?)?.toInt() ?? 0;
            final date = DateTime.fromMillisecondsSinceEpoch(dt * 1000);
            final key =
                '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
            grouped.putIfAbsent(key, () => []).add(map);
          }

          final forecast = grouped.entries
              .map((entry) {
                final items = entry.value;
                final temps = items
                    .map(
                      (item) =>
                          ((item['main'] as Map<String, dynamic>?)?['temp']
                                  as num?)
                              ?.toDouble() ??
                          baseTempC,
                    )
                    .toList();
                final representative = items[items.length ~/ 2];
                final weatherList = representative['weather'] as List? ?? [];
                final weather = weatherList.isNotEmpty
                    ? weatherList.first as Map<String, dynamic>
                    : <String, dynamic>{};
                final text = weather['main']?.toString() ?? 'Clear';
                final code = (weather['id'] as num?)?.toInt() ?? 800;
                final dt = (representative['dt'] as num?)?.toInt() ?? 0;
                final main =
                    representative['main'] as Map<String, dynamic>? ?? {};
                final wind =
                    representative['wind'] as Map<String, dynamic>? ?? {};
                final pop = (representative['pop'] as num?)?.toDouble() ?? 0.0;
                final min = temps.reduce((a, b) => a < b ? a : b);
                final max = temps.reduce((a, b) => a > b ? a : b);
                return DailyForecast(
                  date: DateTime.fromMillisecondsSinceEpoch(dt * 1000),
                  conditionText: text,
                  conditionCode: code,
                  conditionType: WeatherUtils.parseCondition(text, code),
                  tempMaxC: max,
                  tempMinC: min,
                  rainProbability: (pop * 100).round(),
                  humidity: (main['humidity'] as num?)?.toInt() ?? 50,
                  windKmh: ((wind['speed'] as num?)?.toDouble() ?? 0.0) * 3.6,
                  uvIndex: 5.0,
                  summary:
                      'Expect $text with temperatures between ${min.round()}° and ${max.round()}°.',
                );
              })
              .take(7)
              .toList();
          if (forecast.isNotEmpty) return forecast;
        }
      } else {
        final url = Uri.parse(
          '${ApiConfig.weatherApiBaseUrl}/forecast.json'
          '?key=${ApiConfig.apiKey}&q=$lat,$lon&days=7',
        );
        final response = await _client
            .get(url)
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 200) {
          final json = jsonDecode(response.body);
          final forecastDay = json['forecast']?['forecastday'] as List?;
          if (forecastDay != null) {
            return forecastDay.map((item) {
              final map = item as Map<String, dynamic>;
              final day = map['day'] as Map<String, dynamic>? ?? {};
              final condition = day['condition'] as Map<String, dynamic>? ?? {};
              final text = condition['text']?.toString() ?? 'Clear';
              final code = (condition['code'] as num?)?.toInt() ?? 1000;
              final dateParts = (map['date']?.toString() ?? '')
                  .split('-')
                  .map((part) => int.tryParse(part) ?? 0)
                  .toList();
              final date = dateParts.length == 3
                  ? DateTime(dateParts[0], dateParts[1], dateParts[2])
                  : DateTime.now();
              final min =
                  (day['mintemp_c'] as num?)?.toDouble() ?? baseTempC - 3;
              final max =
                  (day['maxtemp_c'] as num?)?.toDouble() ?? baseTempC + 3;
              final chance =
                  (day['daily_chance_of_rain'] as num?)?.toInt() ?? 0;
              return DailyForecast(
                date: date,
                conditionText: text,
                conditionCode: code,
                conditionType: WeatherUtils.parseCondition(text, code),
                tempMaxC: max,
                tempMinC: min,
                rainProbability: chance,
                humidity: (day['avghumidity'] as num?)?.toInt() ?? 50,
                windKmh: (day['maxwind_kph'] as num?)?.toDouble() ?? 10,
                uvIndex: (day['uv'] as num?)?.toDouble() ?? 5,
                summary:
                    'Expect $text with temperatures between ${min.round()}° and ${max.round()}°.',
              );
            }).toList();
          }
        }
      }
    } catch (_) {}

    return MockWeatherService.getMockDailyForecast(baseTempC);
  }

  Future<List<CityLocation>> searchCities(String query) async {
    if (query.trim().isEmpty) return [];

    if (!ApiConfig.hasValidKey) {
      return MockWeatherService.searchCities(query);
    }

    try {
      if (ApiConfig.provider == ApiProvider.openWeatherMap) {
        final url = Uri.parse(
          'https://api.openweathermap.org/geo/1.0/direct?q=$query&limit=5&appid=${ApiConfig.apiKey}',
        );
        final response = await _client
            .get(url)
            .timeout(const Duration(seconds: 8));
        if (response.statusCode == 200) {
          final list = jsonDecode(response.body) as List;
          return list.map((item) {
            return CityLocation(
              name: item['name'] ?? '',
              country: item['country'] ?? '',
              region: item['state'],
              lat: (item['lat'] as num).toDouble(),
              lon: (item['lon'] as num).toDouble(),
            );
          }).toList();
        }
      } else {
        final url = Uri.parse(
          '${ApiConfig.weatherApiBaseUrl}/search.json'
          '?key=${ApiConfig.apiKey}&q=$query',
        );
        final response = await _client
            .get(url)
            .timeout(const Duration(seconds: 8));
        if (response.statusCode == 200) {
          final list = jsonDecode(response.body) as List;
          return list.map((item) {
            return CityLocation(
              name: item['name']?.toString() ?? '',
              country: item['country']?.toString() ?? '',
              region: item['region']?.toString(),
              lat: (item['lat'] as num).toDouble(),
              lon: (item['lon'] as num).toDouble(),
            );
          }).toList();
        }
      }
    } catch (_) {}

    return MockWeatherService.searchCities(query);
  }
}

class WeatherApiException implements Exception {
  final String message;

  const WeatherApiException(this.message);

  @override
  String toString() => message;
}
