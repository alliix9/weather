import 'package:flutter/material.dart';

import '../data/models/weather_model.dart';
import '../data/models/forecast_model.dart';
import '../data/models/city_location.dart';
import '../data/repositories/weather_repository.dart';

class WeatherProvider with ChangeNotifier {
  final WeatherRepository _repository;

  WeatherModel? _currentWeather;
  List<HourlyForecast> _hourlyForecast = [];
  List<DailyForecast> _dailyForecast = [];
  CityLocation? _selectedCity;
  List<CityLocation> _searchResults = [];

  bool _isLoading = false;
  bool _isSearching = false;
  String? _errorMessage;

  WeatherModel? get currentWeather => _currentWeather;
  List<HourlyForecast> get hourlyForecast => _hourlyForecast;
  List<DailyForecast> get dailyForecast => _dailyForecast;
  CityLocation? get selectedCity => _selectedCity;
  List<CityLocation> get searchResults => _searchResults;

  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get errorMessage => _errorMessage;

  WeatherProvider({WeatherRepository? repository})
    : _repository = repository ?? WeatherRepository() {
    initWeather();
  }

  Future<void> initWeather() async {
    await fetchWeatherForGpsLocation();
  }

  Future<void> fetchWeatherForGpsLocation() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final gpsLocation = await _repository.getCurrentGpsLocation();
      _selectedCity = gpsLocation;
      await _loadWeatherData(gpsLocation);
    } catch (e) {
      _errorMessage = 'Failed to load weather data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchWeatherForCity(CityLocation city) async {
    _isLoading = true;
    _selectedCity = city;
    _errorMessage = null;
    notifyListeners();

    try {
      await _loadWeatherData(city);
    } catch (error) {
      _errorMessage = 'Failed to load weather for ${city.name}: $error';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadWeatherData(CityLocation location) async {
    _currentWeather = await _repository.getWeatherForLocation(location);
    final baseTemp = _currentWeather?.tempC ?? 22.0;

    _hourlyForecast = await _repository.getHourlyForecast(location, baseTemp);
    _dailyForecast = await _repository.getDailyForecast(location, baseTemp);
  }

  Future<void> searchCities(String query) async {
    if (query.trim().isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      _searchResults = await _repository.searchCities(query);
    } catch (_) {
      _searchResults = [];
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  Future<void> refresh() async {
    if (_selectedCity != null) {
      await fetchWeatherForCity(_selectedCity!);
    } else {
      await fetchWeatherForGpsLocation();
    }
  }
}
