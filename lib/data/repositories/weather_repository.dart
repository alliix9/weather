import '../models/weather_model.dart';
import '../models/forecast_model.dart';
import '../models/city_location.dart';
import '../services/weather_service.dart';
import '../services/location_service.dart';

class WeatherRepository {
  final WeatherService _weatherService;
  final LocationService _locationService;

  WeatherRepository({
    WeatherService? weatherService,
    LocationService? locationService,
  })  : _weatherService = weatherService ?? WeatherService(),
        _locationService = locationService ?? LocationService();

  Future<CityLocation> getCurrentGpsLocation() {
    return _locationService.getCurrentLocation();
  }

  Future<WeatherModel> getWeatherForLocation(CityLocation location) {
    return _weatherService.getCurrentWeather(
      lat: location.lat,
      lon: location.lon,
      cityName: location.name,
    );
  }

  Future<List<HourlyForecast>> getHourlyForecast(CityLocation location, double baseTempC) {
    return _weatherService.getHourlyForecast(
      lat: location.lat,
      lon: location.lon,
      baseTempC: baseTempC,
    );
  }

  Future<List<DailyForecast>> getDailyForecast(CityLocation location, double baseTempC) {
    return _weatherService.getDailyForecast(
      lat: location.lat,
      lon: location.lon,
      baseTempC: baseTempC,
    );
  }

  Future<List<CityLocation>> searchCities(String query) {
    return _weatherService.searchCities(query);
  }
}
