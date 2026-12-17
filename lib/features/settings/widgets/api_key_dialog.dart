import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/glass_text_field.dart';
import '../../../data/services/api_config.dart';
import '../../../providers/settings_provider.dart';
import '../../../providers/weather_provider.dart';

class ApiKeyDialog extends StatefulWidget {
  const ApiKeyDialog({super.key});

  @override
  State<ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends State<ApiKeyDialog> {
  late TextEditingController _keyController;
  late ApiProvider _selectedProvider;

  @override
  void initState() {
    super.initState();
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    _keyController = TextEditingController(text: settings.apiKey);
    _selectedProvider = settings.apiProvider;
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final weatherProvider = Provider.of<WeatherProvider>(
      context,
      listen: false,
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.key_rounded, color: Colors.amber, size: 24),
                SizedBox(width: 10),
                Text(
                  'CONFIGURE API KEY',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Enter your custom weather API key below to enable live weather data & radar tile maps.',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),

            // Provider Selector
            Row(
              children: [
                const Text(
                  'Provider:',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('OpenWeather'),
                        selected:
                            _selectedProvider == ApiProvider.openWeatherMap,
                        onSelected: (val) {
                          setState(() {
                            _selectedProvider = ApiProvider.openWeatherMap;
                          });
                        },
                      ),
                      ChoiceChip(
                        label: const Text('WeatherAPI'),
                        selected: _selectedProvider == ApiProvider.weatherApi,
                        onSelected: (val) {
                          setState(() {
                            _selectedProvider = ApiProvider.weatherApi;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            GlassTextField(
              controller: _keyController,
              hintText: 'Paste API key here...',
            ),
            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    await settings.setApiKey(
                      _keyController.text,
                      _selectedProvider,
                    );
                    await weatherProvider.refresh();
                    if (mounted) Navigator.pop(context);
                  },
                  child: const Text('Save & Apply'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
