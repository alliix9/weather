import 'dart:math';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/weather_utils.dart';
import 'sun_painter.dart';
import 'rain_painter.dart';
import 'cloud_painter.dart';
import 'snow_painter.dart';
import 'star_painter.dart';

class WeatherBgWidget extends StatefulWidget {
  final WeatherConditionType condition;
  final TimeOfDayPeriod period;
  final Widget child;

  const WeatherBgWidget({
    super.key,
    required this.condition,
    required this.period,
    required this.child,
  });

  @override
  State<WeatherBgWidget> createState() => _WeatherBgWidgetState();
}

class _WeatherBgWidgetState extends State<WeatherBgWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Particle seeds
  late List<RainDrop> _rainDrops;
  late List<Flake> _snowFlakes;
  late List<Star> _stars;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();

    _initParticles();
  }

  void _initParticles() {
    final rand = Random();
    _rainDrops = List.generate(60, (_) {
      return RainDrop(
        x: rand.nextDouble() * 400,
        y: rand.nextDouble() * 800,
        length: 12 + rand.nextDouble() * 16,
        speed: 1.0 + rand.nextDouble() * 1.5,
        opacity: 0.3 + rand.nextDouble() * 0.5,
      );
    });

    _snowFlakes = List.generate(45, (_) {
      return Flake(
        x: rand.nextDouble() * 400,
        y: rand.nextDouble() * 800,
        radius: 2 + rand.nextDouble() * 4,
        speed: 0.3 + rand.nextDouble() * 0.6,
        opacity: 0.4 + rand.nextDouble() * 0.5,
      );
    });

    _stars = List.generate(50, (_) {
      return Star(
        x: rand.nextDouble(),
        y: rand.nextDouble(),
        size: 1.0 + rand.nextDouble() * 2.5,
        alpha: 0.4 + rand.nextDouble() * 0.6,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<Color> _getGradientColors() {
    if (widget.period == TimeOfDayPeriod.night) {
      return AppColors.sunnyGradientNight;
    }
    if (widget.period == TimeOfDayPeriod.sunset) {
      return AppColors.sunnyGradientSunset;
    }

    switch (widget.condition) {
      case WeatherConditionType.sunny:
        return AppColors.sunnyGradientDay;
      case WeatherConditionType.partlyCloudy:
      case WeatherConditionType.cloudy:
        return AppColors.cloudyGradient;
      case WeatherConditionType.rainy:
        return AppColors.rainyGradient;
      case WeatherConditionType.thunderstorm:
        return AppColors.thunderstormGradient;
      case WeatherConditionType.snow:
        return AppColors.snowGradient;
      case WeatherConditionType.foggy:
        return AppColors.foggyGradient;
    }
  }

  @override
  Widget build(BuildContext context) {
    final gradientColors = _getGradientColors();

    return AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradientColors,
        ),
      ),
      child: Stack(
        children: [
          // Background Painter Layer
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: _buildWeatherPainter(),
                );
              },
            ),
          ),
          // Child Content (App screens & UI)
          widget.child,
        ],
      ),
    );
  }

  CustomPainter _buildWeatherPainter() {
    final progress = _controller.value;

    if (widget.period == TimeOfDayPeriod.night) {
      return StarPainter(progress: progress, stars: _stars);
    }

    switch (widget.condition) {
      case WeatherConditionType.sunny:
        return SunPainter(
          progress: progress,
          isSunset: widget.period == TimeOfDayPeriod.sunset,
        );
      case WeatherConditionType.partlyCloudy:
        return CloudPainter(progress: progress, isDark: false);
      case WeatherConditionType.cloudy:
        return CloudPainter(progress: progress, isDark: true);
      case WeatherConditionType.rainy:
        return RainPainter(progress: progress, drops: _rainDrops);
      case WeatherConditionType.thunderstorm:
        return RainPainter(
          progress: progress,
          drops: _rainDrops,
          isThunder: true,
        );
      case WeatherConditionType.snow:
        return SnowPainter(progress: progress, flakes: _snowFlakes);
      case WeatherConditionType.foggy:
        return CloudPainter(progress: progress, isDark: true);
    }
  }
}
