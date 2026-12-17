import 'package:flutter/material.dart';

enum WeatherConditionType {
  sunny,
  partlyCloudy,
  cloudy,
  rainy,
  thunderstorm,
  snow,
  foggy,
}

enum TimeOfDayPeriod {
  day,
  sunset,
  night,
}

class WeatherUtils {
  static WeatherConditionType parseCondition(String? conditionText, int? code) {
    final text = (conditionText ?? '').toLowerCase();

    if (text.contains('thunder') || text.contains('lightning') || (code != null && code >= 200 && code < 300)) {
      return WeatherConditionType.thunderstorm;
    }
    if (text.contains('snow') || text.contains('sleet') || text.contains('blizzard') || (code != null && code >= 600 && code < 700)) {
      return WeatherConditionType.snow;
    }
    if (text.contains('rain') || text.contains('drizzle') || text.contains('shower') || (code != null && code >= 300 && code < 600)) {
      return WeatherConditionType.rainy;
    }
    if (text.contains('fog') || text.contains('mist') || text.contains('haze') || (code != null && code >= 700 && code < 800)) {
      return WeatherConditionType.foggy;
    }
    if (text.contains('partly') || text.contains('few clouds') || text.contains('scattered') || (code != null && code == 801 || code == 802)) {
      return WeatherConditionType.partlyCloudy;
    }
    if (text.contains('cloud') || text.contains('overcast') || (code != null && code > 802)) {
      return WeatherConditionType.cloudy;
    }
    return WeatherConditionType.sunny;
  }

  static TimeOfDayPeriod getPeriodOfDay(DateTime date, DateTime? sunrise, DateTime? sunset) {
    final hour = date.hour;
    if (sunrise != null && sunset != null) {
      final sunsetStart = sunset.subtract(const Duration(minutes: 45));
      final sunsetEnd = sunset.add(const Duration(minutes: 45));
      if (date.isAfter(sunsetStart) && date.isBefore(sunsetEnd)) {
        return TimeOfDayPeriod.sunset;
      }
      if (date.isAfter(sunrise) && date.isBefore(sunsetStart)) {
        return TimeOfDayPeriod.day;
      }
      return TimeOfDayPeriod.night;
    }

    // Fallback based on hour
    if (hour >= 6 && hour < 17) return TimeOfDayPeriod.day;
    if (hour >= 17 && hour < 19) return TimeOfDayPeriod.sunset;
    return TimeOfDayPeriod.night;
  }

  static IconData getWeatherIconData(WeatherConditionType condition, TimeOfDayPeriod period) {
    switch (condition) {
      case WeatherConditionType.sunny:
        return period == TimeOfDayPeriod.night
            ? Icons.nights_stay_rounded
            : Icons.wb_sunny_rounded;
      case WeatherConditionType.partlyCloudy:
        return period == TimeOfDayPeriod.night
            ? Icons.nights_stay_outlined
            : Icons.wb_cloudy_rounded;
      case WeatherConditionType.cloudy:
        return Icons.cloud_rounded;
      case WeatherConditionType.rainy:
        return Icons.grain_rounded;
      case WeatherConditionType.thunderstorm:
        return Icons.thunderstorm_rounded;
      case WeatherConditionType.snow:
        return Icons.ac_unit_rounded;
      case WeatherConditionType.foggy:
        return Icons.blur_on_rounded;
    }
  }

  static String getUvIndexDescription(double uvIndex) {
    if (uvIndex <= 2) return 'Low';
    if (uvIndex <= 5) return 'Moderate';
    if (uvIndex <= 7) return 'High';
    if (uvIndex <= 10) return 'Very High';
    return 'Extreme';
  }

  static double celsiusToFahrenheit(double celsius) {
    return (celsius * 9 / 5) + 32;
  }

  static double fahrenheitToCelsius(double fahrenheit) {
    return (fahrenheit - 32) * 5 / 9;
  }

  static String formatTemperature(double tempInCelsius, bool isCelsius) {
    final value = isCelsius ? tempInCelsius : celsiusToFahrenheit(tempInCelsius);
    return '${value.round()}°';
  }

  static String getWindDirectionText(double degree) {
    const directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    final index = ((degree + 22.5) % 360 / 45).floor();
    return directions[index];
  }
}
