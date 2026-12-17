import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../data/models/city_location.dart';

class SavedCitiesProvider with ChangeNotifier {
  List<CityLocation> _savedCities = [];

  List<CityLocation> get savedCities => _savedCities;

  SavedCitiesProvider() {
    _loadSavedCities();
  }

  Future<void> _loadSavedCities() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(AppConstants.prefSavedCities);
    if (list != null && list.isNotEmpty) {
      _savedCities = list.map((jsonStr) => CityLocation.fromJson(jsonStr)).toList();
    } else {
      // Default default saved cities
      _savedCities = [
        CityLocation(
          name: 'New York',
          country: 'United States',
          lat: 40.7128,
          lon: -74.0060,
          isFavorite: true,
          currentTempC: 22.5,
          conditionText: 'Partly Cloudy',
        ),
        CityLocation(
          name: 'London',
          country: 'United Kingdom',
          lat: 51.5074,
          lon: -0.1278,
          isFavorite: true,
          currentTempC: 16.0,
          conditionText: 'Light Rain',
        ),
        CityLocation(
          name: 'Tokyo',
          country: 'Japan',
          lat: 35.6762,
          lon: 139.6503,
          isFavorite: true,
          currentTempC: 26.8,
          conditionText: 'Sunny',
        ),
      ];
      _persistSavedCities();
    }
    notifyListeners();
  }

  Future<void> _persistSavedCities() async {
    final prefs = await SharedPreferences.getInstance();
    final list = _savedCities.map((city) => city.toJson()).toList();
    await prefs.setStringList(AppConstants.prefSavedCities, list);
  }

  bool isCitySaved(String cityName) {
    return _savedCities.any(
      (c) => c.name.toLowerCase() == cityName.toLowerCase(),
    );
  }

  Future<void> toggleSaveCity(CityLocation city) async {
    final index = _savedCities.indexWhere(
      (c) => c.name.toLowerCase() == city.name.toLowerCase(),
    );

    if (index >= 0) {
      _savedCities.removeAt(index);
    } else {
      _savedCities.add(city.copyWith(isFavorite: true));
    }

    notifyListeners();
    await _persistSavedCities();
  }

  Future<void> removeCity(CityLocation city) async {
    _savedCities.removeWhere(
      (c) => c.name.toLowerCase() == city.name.toLowerCase(),
    );
    notifyListeners();
    await _persistSavedCities();
  }
}
