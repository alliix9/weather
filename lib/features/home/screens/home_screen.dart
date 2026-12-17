import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/glass_button.dart';
import '../../../providers/weather_provider.dart';
import '../widgets/current_weather_hero.dart';
import '../widgets/hourly_forecast_list.dart';
import '../widgets/weather_metrics_grid.dart';
import '../widgets/weather_chart_card.dart';
import '../widgets/sun_phase_card.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenSearch;

  const HomeScreen({super.key, required this.onOpenSearch});

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);

    if (weatherProvider.isLoading) {
      return const Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 16),
              Text(
                'Fetching SkyCast Weather...',
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    final weather = weatherProvider.currentWeather;

    if (weather == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded, color: Colors.white70, size: 64),
              const SizedBox(height: 16),
              Text(
                weatherProvider.errorMessage ?? 'Unable to load weather data',
                style: const TextStyle(color: Colors.white, fontSize: 16),
              ),
              const SizedBox(height: 20),
              GlassButton(
                onPressed: () => weatherProvider.refresh(),
                child: const Text('Try Again', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('SKYCAST'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location_rounded, color: Colors.white),
            tooltip: 'Use Current GPS Location',
            onPressed: () => weatherProvider.fetchWeatherForGpsLocation(),
          ),
          IconButton(
            icon: const Icon(Icons.search_rounded, color: Colors.white),
            tooltip: 'Search City',
            onPressed: onOpenSearch,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => weatherProvider.refresh(),
        color: Colors.blueAccent,
        backgroundColor: Colors.black87,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Column(
            children: [
              CurrentWeatherHero(weather: weather),
              const SizedBox(height: 24),
              HourlyForecastList(forecast: weatherProvider.hourlyForecast),
              const SizedBox(height: 16),
              WeatherChartCard(hourlyForecast: weatherProvider.hourlyForecast),
              const SizedBox(height: 8),
              WeatherMetricsGrid(weather: weather),
              SunPhaseCard(weather: weather),
              const SizedBox(height: 100), // Space for floating bottom nav
            ],
          ),
        ),
      ),
    );
  }
}
