import 'package:flutter_dotenv/flutter_dotenv.dart';

enum ApiProvider { openWeatherMap, weatherApi }

class ApiConfig {
  static String apiKey = dotenv.env['WEATHER_API_KEY'] ?? '';

  static ApiProvider provider = ApiProvider.openWeatherMap;

  // Base URLs
  static const String openWeatherMapBaseUrl =
      'https://api.openweathermap.org/data/2.5';
  static const String weatherApiBaseUrl = 'https://api.weatherapi.com/v1';

  static bool get hasValidKey => apiKey.trim().isNotEmpty;
}
