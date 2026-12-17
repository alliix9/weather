import '../../core/utils/weather_utils.dart';

class WeatherModel {
  final String cityName;
  final String country;
  final double tempC;
  final double feelsLikeC;
  final double tempMinC;
  final double tempMaxC;
  final String conditionText;
  final int conditionCode;
  final WeatherConditionType conditionType;
  final int humidity;
  final double windKmh;
  final double windDegree;
  final String windDirection;
  final double pressureHpa;
  final double visibilityKm;
  final double uvIndex;
  final int cloudiness;
  final double dewPointC;
  final int rainProbability;
  final DateTime dateTime;
  final DateTime? sunrise;
  final DateTime? sunset;
  final double latitude;
  final double longitude;

  WeatherModel({
    required this.cityName,
    required this.country,
    required this.tempC,
    required this.feelsLikeC,
    required this.tempMinC,
    required this.tempMaxC,
    required this.conditionText,
    required this.conditionCode,
    required this.conditionType,
    required this.humidity,
    required this.windKmh,
    required this.windDegree,
    required this.windDirection,
    required this.pressureHpa,
    required this.visibilityKm,
    required this.uvIndex,
    required this.cloudiness,
    required this.dewPointC,
    required this.rainProbability,
    required this.dateTime,
    this.sunrise,
    this.sunset,
    required this.latitude,
    required this.longitude,
  });

  // Safe parsing helper from OpenWeatherMap json
  factory WeatherModel.fromOpenWeatherMapJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>? ?? {};
    final weatherList = json['weather'] as List? ?? [];
    final weather = weatherList.isNotEmpty
        ? weatherList[0] as Map<String, dynamic>
        : <String, dynamic>{};
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final sys = json['sys'] as Map<String, dynamic>? ?? {};
    final clouds = json['clouds'] as Map<String, dynamic>? ?? {};
    final coord = json['coord'] as Map<String, dynamic>? ?? {};

    final temp = (main['temp'] as num?)?.toDouble() ?? 20.0;
    final feels = (main['feels_like'] as num?)?.toDouble() ?? temp;
    final tempMin = (main['temp_min'] as num?)?.toDouble() ?? (temp - 3);
    final tempMax = (main['temp_max'] as num?)?.toDouble() ?? (temp + 3);
    final condText = weather['main']?.toString() ?? 'Clear';
    final condCode = (weather['id'] as num?)?.toInt() ?? 800;

    final windDeg = (wind['deg'] as num?)?.toDouble() ?? 0.0;
    final windSpeedMps = (wind['speed'] as num?)?.toDouble() ?? 0.0;

    final sunriseSec = (sys['sunrise'] as num?)?.toInt();
    final sunsetSec = (sys['sunset'] as num?)?.toInt();

    return WeatherModel(
      cityName: json['name']?.toString() ?? 'Unknown',
      country: sys['country']?.toString() ?? '',
      tempC: temp,
      feelsLikeC: feels,
      tempMinC: tempMin,
      tempMaxC: tempMax,
      conditionText: condText,
      conditionCode: condCode,
      conditionType: WeatherUtils.parseCondition(condText, condCode),
      humidity: (main['humidity'] as num?)?.toInt() ?? 50,
      windKmh: windSpeedMps * 3.6,
      windDegree: windDeg,
      windDirection: WeatherUtils.getWindDirectionText(windDeg),
      pressureHpa: (main['pressure'] as num?)?.toDouble() ?? 1013.0,
      visibilityKm: ((json['visibility'] as num?)?.toDouble() ?? 10000) / 1000.0,
      uvIndex: 5.0, // Default OWM current doesn't supply UV
      cloudiness: (clouds['all'] as num?)?.toInt() ?? 20,
      dewPointC: temp - ((100 - ((main['humidity'] as num?)?.toInt() ?? 50)) / 5),
      rainProbability: 20,
      dateTime: DateTime.now(),
      sunrise: sunriseSec != null
          ? DateTime.fromMillisecondsSinceEpoch(sunriseSec * 1000)
          : null,
      sunset: sunsetSec != null
          ? DateTime.fromMillisecondsSinceEpoch(sunsetSec * 1000)
          : null,
      latitude: (coord['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (coord['lon'] as num?)?.toDouble() ?? 0.0,
    );
  }

  // Safe parsing helper from WeatherAPI.com json
  factory WeatherModel.fromWeatherApiJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>? ?? {};
    final current = json['current'] as Map<String, dynamic>? ?? {};
    final condition = current['condition'] as Map<String, dynamic>? ?? {};

    final temp = (current['temp_c'] as num?)?.toDouble() ?? 20.0;
    final condText = condition['text']?.toString() ?? 'Clear';
    final condCode = (condition['code'] as num?)?.toInt() ?? 1000;
    final windDeg = (current['wind_degree'] as num?)?.toDouble() ?? 0.0;

    return WeatherModel(
      cityName: location['name']?.toString() ?? 'Unknown',
      country: location['country']?.toString() ?? '',
      tempC: temp,
      feelsLikeC: (current['feelslike_c'] as num?)?.toDouble() ?? temp,
      tempMinC: temp - 3,
      tempMaxC: temp + 4,
      conditionText: condText,
      conditionCode: condCode,
      conditionType: WeatherUtils.parseCondition(condText, condCode),
      humidity: (current['humidity'] as num?)?.toInt() ?? 50,
      windKmh: (current['wind_kph'] as num?)?.toDouble() ?? 10.0,
      windDegree: windDeg,
      windDirection: current['wind_dir']?.toString() ?? 'N',
      pressureHpa: (current['pressure_mb'] as num?)?.toDouble() ?? 1013.0,
      visibilityKm: (current['vis_km'] as num?)?.toDouble() ?? 10.0,
      uvIndex: (current['uv'] as num?)?.toDouble() ?? 5.0,
      cloudiness: (current['cloud'] as num?)?.toInt() ?? 10,
      dewPointC: temp - 4,
      rainProbability: 15,
      dateTime: DateTime.now(),
      sunrise: DateTime.now().copyWith(hour: 6, minute: 30),
      sunset: DateTime.now().copyWith(hour: 19, minute: 45),
      latitude: (location['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (location['lon'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
