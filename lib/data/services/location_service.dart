import 'package:geolocator/geolocator.dart';

import '../../core/constants/app_constants.dart';
import '../models/city_location.dart';

class LocationService {
  Future<CityLocation> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return _getDefaultLocation();
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return _getDefaultLocation();
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return _getDefaultLocation();
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 5),
        ),
      );

      return CityLocation(
        name: 'Current Location',
        country: 'GPS',
        lat: position.latitude,
        lon: position.longitude,
      );
    } catch (_) {
      return _getDefaultLocation();
    }
  }

  CityLocation _getDefaultLocation() {
    return CityLocation(
      name: AppConstants.defaultCityName,
      country: 'Pakistan',
      lat: AppConstants.defaultLat,
      lon: AppConstants.defaultLon,
    );
  }
}
