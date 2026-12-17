import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../data/services/api_config.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/weather_provider.dart';

enum MapLayerType { precipitation, clouds, temperature, wind }

class WeatherMapScreen extends StatefulWidget {
  const WeatherMapScreen({super.key});

  @override
  State<WeatherMapScreen> createState() => _WeatherMapScreenState();
}

class _WeatherMapScreenState extends State<WeatherMapScreen> {
  final MapController _mapController = MapController();
  MapLayerType _selectedLayer = MapLayerType.precipitation;

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);
    final currentWeather = weatherProvider.currentWeather;
    final apiReady = settings.apiStatusMessage == 'Connected to OpenWeatherMap';

    final initialCenter = LatLng(
      currentWeather?.latitude ?? AppConstants.defaultLat,
      currentWeather?.longitude ?? AppConstants.defaultLon,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('WEATHER MAPS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location_rounded),
            tooltip: 'Center Map',
            onPressed: () {
              _mapController.move(initialCenter, 8.0);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // OpenStreetMap / Weather Map Layer
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: initialCenter,
              initialZoom: 6.0,
              minZoom: 3.0,
              maxZoom: 14.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.weather',
                tileBuilder: (context, tileWidget, tile) {
                  // Apply Liquid Dark Filter tint overlay on base map
                  return ColorFiltered(
                    colorFilter: const ColorFilter.matrix([
                      -0.6,
                      0.0,
                      0.0,
                      0.0,
                      255.0,
                      0.0,
                      -0.6,
                      0.0,
                      0.0,
                      255.0,
                      0.0,
                      0.0,
                      -0.6,
                      0.0,
                      255.0,
                      0.0,
                      0.0,
                      0.0,
                      1.0,
                      0.0,
                    ]),
                    child: tileWidget,
                  );
                },
              ),

              // OpenWeatherMap Live Radar Tile Layer overlay (if API key is present)
              if (apiReady)
                TileLayer(
                  urlTemplate:
                      'https://tile.openweathermap.org/map/${_getLayerCode(_selectedLayer)}/{z}/{x}/{y}.png?appid=${ApiConfig.apiKey}',
                  userAgentPackageName: 'com.example.weather',
                ),

              // Location Marker
              MarkerLayer(
                markers: [
                  Marker(
                    point: initialCenter,
                    width: 60,
                    height: 60,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.primaryBlue.withOpacity(0.3),
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Layer Selector Overlay Card
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              borderRadius: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildLayerChip(
                    MapLayerType.precipitation,
                    'Rain',
                    Icons.grain_rounded,
                  ),
                  _buildLayerChip(
                    MapLayerType.clouds,
                    'Clouds',
                    Icons.cloud_rounded,
                  ),
                  _buildLayerChip(
                    MapLayerType.temperature,
                    'Temp',
                    Icons.thermostat_rounded,
                  ),
                  _buildLayerChip(MapLayerType.wind, 'Wind', Icons.air_rounded),
                ],
              ),
            ),
          ),

          // Map Legend / Note Overlay Card
          Positioned(
            bottom: 100,
            left: 16,
            right: 16,
            child: GlassCard(
              padding: const EdgeInsets.all(12),
              borderRadius: 18,
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Colors.white70,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      apiReady
                          ? 'Showing live ${_selectedLayer.name} radar overlay.'
                          : 'Live radar unavailable. Check the OpenWeatherMap status in Settings.',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLayerChip(MapLayerType type, String label, IconData icon) {
    final isSelected = _selectedLayer == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedLayer = type;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryBlue.withOpacity(0.4)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: isSelected ? Border.all(color: Colors.white, width: 1) : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : Colors.white70,
              size: 18,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getLayerCode(MapLayerType type) {
    switch (type) {
      case MapLayerType.precipitation:
        return 'precipitation_new';
      case MapLayerType.clouds:
        return 'clouds_new';
      case MapLayerType.temperature:
        return 'temp_new';
      case MapLayerType.wind:
        return 'wind_new';
    }
  }
}
