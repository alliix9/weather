import '../../core/utils/weather_utils.dart';

class HourlyForecast {
  final DateTime time;
  final double tempC;
  final String conditionText;
  final int conditionCode;
  final WeatherConditionType conditionType;
  final int rainProbability;
  final double windKmh;
  final int humidity;

  HourlyForecast({
    required this.time,
    required this.tempC,
    required this.conditionText,
    required this.conditionCode,
    required this.conditionType,
    required this.rainProbability,
    required this.windKmh,
    required this.humidity,
  });

  factory HourlyForecast.fromOpenWeatherJson(Map<String, dynamic> json) {
    final dt = (json['dt'] as num?)?.toInt() ?? 0;
    final main = json['main'] as Map<String, dynamic>? ?? {};
    final weatherList = json['weather'] as List? ?? [];
    final weather = weatherList.isNotEmpty
        ? weatherList[0] as Map<String, dynamic>
        : <String, dynamic>{};
    final wind = json['wind'] as Map<String, dynamic>? ?? {};
    final pop = (json['pop'] as num?)?.toDouble() ?? 0.0;

    final condText = weather['main']?.toString() ?? 'Clear';
    final condCode = (weather['id'] as num?)?.toInt() ?? 800;

    return HourlyForecast(
      time: DateTime.fromMillisecondsSinceEpoch(dt * 1000),
      tempC: (main['temp'] as num?)?.toDouble() ?? 20.0,
      conditionText: condText,
      conditionCode: condCode,
      conditionType: WeatherUtils.parseCondition(condText, condCode),
      rainProbability: (pop * 100).round(),
      windKmh: ((wind['speed'] as num?)?.toDouble() ?? 0.0) * 3.6,
      humidity: (main['humidity'] as num?)?.toInt() ?? 50,
    );
  }
}

class DailyForecast {
  final DateTime date;
  final String conditionText;
  final int conditionCode;
  final WeatherConditionType conditionType;
  final double tempMaxC;
  final double tempMinC;
  final int rainProbability;
  final int humidity;
  final double windKmh;
  final double uvIndex;
  final String summary;

  DailyForecast({
    required this.date,
    required this.conditionText,
    required this.conditionCode,
    required this.conditionType,
    required this.tempMaxC,
    required this.tempMinC,
    required this.rainProbability,
    required this.humidity,
    required this.windKmh,
    required this.uvIndex,
    required this.summary,
  });
}
