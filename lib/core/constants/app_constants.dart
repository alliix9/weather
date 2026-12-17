class AppConstants {
  static const String appName = 'SKYCAST';
  static const String appVersion = '1.0.0';
  static const String appSubtitle = 'Next-Gen Liquid Glass Weather';

  // API Endpoints Placeholder & Config
  static const String defaultOpenWeatherMapBaseUrl =
      'https://api.openweathermap.org/data/2.5';
  static const String defaultWeatherApiBaseUrl =
      'https://api.weatherapi.com/v1';

  // Preference Keys
  static const String prefApiKey = 'skycast_api_key';
  static const String prefApiProvider = 'skycast_api_provider';
  static const String prefIsCelsius = 'skycast_is_celsius';
  static const String prefWindUnit = 'skycast_wind_unit';
  static const String prefSavedCities = 'skycast_saved_cities';
  static const String prefLastCity = 'skycast_last_city';
  static const String prefUseGps = 'skycast_use_gps';

  // Default Location
  static const String defaultCityName = 'Islamabad';
  static const double defaultLat = 33.6844;
  static const double defaultLon = 73.0479;
}
