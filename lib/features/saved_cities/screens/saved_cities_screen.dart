import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/glass_text_field.dart';
import '../../../data/models/city_location.dart';
import '../../../providers/saved_cities_provider.dart';
import '../../../providers/weather_provider.dart';
import '../widgets/city_weather_card.dart';

class SavedCitiesScreen extends StatefulWidget {
  final VoidCallback onCitySelected;

  const SavedCitiesScreen({super.key, required this.onCitySelected});

  @override
  State<SavedCitiesScreen> createState() => _SavedCitiesScreenState();
}

class _SavedCitiesScreenState extends State<SavedCitiesScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final savedCitiesProvider = Provider.of<SavedCitiesProvider>(context);
    final weatherProvider = Provider.of<WeatherProvider>(context);

    final savedCities = savedCitiesProvider.savedCities;
    final searchResults = weatherProvider.searchResults;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('SAVED CITIES'),
      ),
      body: Column(
        children: [
          // Search Input Field
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: GlassTextField(
              controller: _searchController,
              hintText: 'Search city worldwide...',
              onChanged: (query) {
                weatherProvider.searchCities(query);
              },
              onClear: () {
                weatherProvider.clearSearch();
              },
            ),
          ),

          // Search Results Overlay / Dropdown
          if (_searchController.text.isNotEmpty)
            Expanded(
              child: weatherProvider.isSearching
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : searchResults.isEmpty
                      ? const Center(
                          child: Text(
                            'No cities found',
                            style: TextStyle(color: Colors.white70),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: searchResults.length,
                          itemBuilder: (context, index) {
                            final city = searchResults[index];
                            final isSaved = savedCitiesProvider.isCitySaved(city.name);

                            return Container(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: GlassCard(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          city.name,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          city.country,
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(0.7),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Spacer(),
                                    IconButton(
                                      icon: Icon(
                                        isSaved ? Icons.star_rounded : Icons.star_border_rounded,
                                        color: isSaved ? Colors.amber : Colors.white70,
                                      ),
                                      onPressed: () {
                                        savedCitiesProvider.toggleSaveCity(city);
                                      },
                                    ),
                                    const SizedBox(width: 8),
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white.withOpacity(0.2),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                      ),
                                      onPressed: () {
                                        weatherProvider.fetchWeatherForCity(city);
                                        _searchController.clear();
                                        weatherProvider.clearSearch();
                                        widget.onCitySelected();
                                      },
                                      child: const Text('Select'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            )
          else
            // Saved Favorite Cities List
            Expanded(
              child: savedCities.isEmpty
                  ? const Center(
                      child: Text(
                        'No saved cities yet.\nUse search above to add cities.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: savedCities.length,
                      itemBuilder: (context, index) {
                        final city = savedCities[index];
                        return CityWeatherCard(
                          city: city,
                          onTap: () {
                            weatherProvider.fetchWeatherForCity(city);
                            widget.onCitySelected();
                          },
                        );
                      },
                    ),
            ),
          const SizedBox(height: 100), // Space for bottom nav
        ],
      ),
    );
  }
}
