import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'animations/weather_bg_painter.dart';
import 'core/theme/liquid_glass_theme.dart';
import 'core/utils/weather_utils.dart';
import 'features/home/screens/home_screen.dart';
import 'features/forecast/screens/forecast_screen.dart';
import 'features/maps/screens/weather_map_screen.dart';
import 'features/saved_cities/screens/saved_cities_screen.dart';
import 'features/settings/screens/settings_screen.dart';
import 'providers/saved_cities_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/weather_provider.dart';

class SkyCastApp extends StatelessWidget {
  const SkyCastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => SavedCitiesProvider()),
        ChangeNotifierProvider(create: (_) => WeatherProvider()),
      ],
      child: MaterialApp(
        title: 'SkyCast Weather',
        debugShowCheckedModeBanner: false,
        theme: LiquidGlassTheme.theme,
        home: const MainNavigationContainer(),
      ),
    );
  }
}

class MainNavigationContainer extends StatefulWidget {
  const MainNavigationContainer({super.key});

  @override
  State<MainNavigationContainer> createState() =>
      _MainNavigationContainerState();
}

class _MainNavigationContainerState extends State<MainNavigationContainer> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final currentWeather = weatherProvider.currentWeather;

    final condition = currentWeather?.conditionType ?? WeatherConditionType.sunny;
    final period = WeatherUtils.getPeriodOfDay(
      DateTime.now(),
      currentWeather?.sunrise,
      currentWeather?.sunset,
    );

    final pages = [
      HomeScreen(
        onOpenSearch: () {
          setState(() {
            _currentIndex = 3; // Switch to Saved Cities / Search
          });
        },
      ),
      const ForecastScreen(),
      const WeatherMapScreen(),
      SavedCitiesScreen(
        onCitySelected: () {
          setState(() {
            _currentIndex = 0; // Switch to Home on city select
          });
        },
      ),
      const SettingsScreen(),
    ];

    return WeatherBgWidget(
      condition: condition,
      period: period,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: IndexedStack(
          index: _currentIndex,
          children: pages,
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          backgroundColor: Colors.black.withOpacity(0.25),
          indicatorColor: Colors.white.withOpacity(0.25),
          elevation: 0,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.home_rounded, color: Colors.white),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_today_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.calendar_today_rounded, color: Colors.white),
              label: 'Forecast',
            ),
            NavigationDestination(
              icon: Icon(Icons.map_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.map_rounded, color: Colors.white),
              label: 'Maps',
            ),
            NavigationDestination(
              icon: Icon(Icons.location_city_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.location_city_rounded, color: Colors.white),
              label: 'Cities',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined, color: Colors.white70),
              selectedIcon: Icon(Icons.settings_rounded, color: Colors.white),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
