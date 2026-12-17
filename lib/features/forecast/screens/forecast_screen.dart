import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/weather_provider.dart';
import '../widgets/daily_forecast_tile.dart';
import '../widgets/weekly_trend_chart.dart';

class ForecastScreen extends StatelessWidget {
  const ForecastScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final dailyForecast = weatherProvider.dailyForecast;

    if (dailyForecast.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: Text(
            'No 7-day forecast available',
            style: TextStyle(color: Colors.white70),
          ),
        ),
      );
    }

    final globalMin = dailyForecast
        .map((e) => e.tempMinC)
        .reduce((a, b) => a < b ? a : b);
    final globalMax = dailyForecast
        .map((e) => e.tempMaxC)
        .reduce((a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('7-DAY FORECAST'),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            WeeklyTrendChart(dailyForecast: dailyForecast),
            const SizedBox(height: 8),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: dailyForecast.length,
              itemBuilder: (context, index) {
                final item = dailyForecast[index];
                return DailyForecastTile(
                  forecast: item,
                  globalMinTemp: globalMin,
                  globalMaxTemp: globalMax,
                );
              },
            ),
            const SizedBox(height: 100), // Space for bottom nav
          ],
        ),
      ),
    );
  }
}
