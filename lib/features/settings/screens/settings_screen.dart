import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('SETTINGS')),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            // 1. Units Section
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Material(
                color: Colors.transparent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'UNITS & PREFERENCES',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text(
                        'Temperature Unit',
                        style: TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        settings.isCelsius ? 'Celsius (°C)' : 'Fahrenheit (°F)',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      value: settings.isCelsius,
                      activeColor: Colors.blueAccent,
                      onChanged: (val) {
                        settings.toggleTemperatureUnit();
                      },
                    ),
                    const Divider(color: Colors.white24),
                    ListTile(
                      title: const Text(
                        'Wind Speed Unit',
                        style: TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        settings.windUnit == 'kmh'
                            ? 'Kilometers per hour (km/h)'
                            : 'Miles per hour (mph)',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      trailing: DropdownButton<String>(
                        dropdownColor: Colors.black87,
                        value: settings.windUnit,
                        items: const [
                          DropdownMenuItem(
                            value: 'kmh',
                            child: Text(
                              'km/h',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                          DropdownMenuItem(
                            value: 'mph',
                            child: Text(
                              'mph',
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) settings.setWindUnit(val);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 2. API Integration Section
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Material(
                color: Colors.transparent,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'WEATHER DATA & API KEY',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      leading: Icon(
                        settings.apiStatusMessage.startsWith('Connected')
                            ? Icons.cloud_done_rounded
                            : Icons.cloud_off_rounded,
                        color: settings.apiStatusMessage.startsWith('Connected')
                            ? Colors.greenAccent
                            : Colors.orangeAccent,
                      ),
                      title: const Text(
                        'OpenWeatherMap',
                        style: TextStyle(color: Colors.white),
                      ),
                      subtitle: Text(
                        settings.apiStatusMessage,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color:
                              settings.apiStatusMessage.startsWith('Connected')
                              ? Colors.greenAccent
                              : Colors.orangeAccent,
                        ),
                      ),
                      isThreeLine: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 3. About Application Section
            GlassCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.15),
                    ),
                    child: const Icon(
                      Icons.cloud_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    AppConstants.appName,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    AppConstants.appSubtitle,
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Version ${AppConstants.appVersion}',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.5),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Crafted with Flutter & Apple Liquid Glass UI Design.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 100), // Space for bottom nav
          ],
        ),
      ),
    );
  }
}
