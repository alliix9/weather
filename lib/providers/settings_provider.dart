import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../data/services/api_config.dart';
import '../data/services/weather_service.dart';

class SettingsProvider with ChangeNotifier {
  bool _isCelsius = true;
  String _windUnit = 'kmh'; // 'kmh' or 'mph'
  String _apiKey = ApiConfig.apiKey;
  ApiProvider _apiProvider = ApiConfig.provider;
  String _apiStatusMessage = 'Checking API key...';

  bool get isCelsius => _isCelsius;
  String get windUnit => _windUnit;
  String get apiKey => _apiKey;
  ApiProvider get apiProvider => _apiProvider;
  String get apiStatusMessage => _apiStatusMessage;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isCelsius = prefs.getBool(AppConstants.prefIsCelsius) ?? true;
    _windUnit = prefs.getString(AppConstants.prefWindUnit) ?? 'kmh';
    _apiKey = ApiConfig.apiKey;
    _apiProvider = ApiProvider.openWeatherMap;
    ApiConfig.apiKey = _apiKey;
    ApiConfig.provider = _apiProvider;

    await prefs.remove(AppConstants.prefApiKey);
    await prefs.remove(AppConstants.prefApiProvider);
    _apiStatusMessage = await WeatherService().validateApiKey();
    notifyListeners();
  }

  Future<void> toggleTemperatureUnit() async {
    _isCelsius = !_isCelsius;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.prefIsCelsius, _isCelsius);
  }

  Future<void> setWindUnit(String unit) async {
    _windUnit = unit;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefWindUnit, _windUnit);
  }

  Future<void> setApiKey(String key, ApiProvider provider) async {
    _apiKey = key.trim();
    _apiProvider = provider;
    ApiConfig.apiKey = _apiKey;
    ApiConfig.provider = _apiProvider;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.prefApiKey, _apiKey);
    await prefs.setString(
      AppConstants.prefApiProvider,
      provider == ApiProvider.weatherApi ? 'weatherApi' : 'openWeatherMap',
    );
  }
}
