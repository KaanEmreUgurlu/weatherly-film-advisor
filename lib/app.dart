import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/library_provider.dart';
import 'providers/recommendation_provider.dart';
import 'providers/weather_provider.dart';
import 'screens/root_screen.dart';
import 'services/location_service.dart';
import 'services/tmdb_service.dart';
import 'services/weather_service.dart';

class WeatherlyFilmAdvisorApp extends StatelessWidget {
  final LocationService? locationService;
  final WeatherService? weatherService;
  final TmdbService? tmdbService;

  const WeatherlyFilmAdvisorApp({
    super.key,
    this.locationService,
    this.weatherService,
    this.tmdbService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => tmdbService ?? TmdbService()),
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(
            locationService: locationService ?? LocationService(),
            weatherService: weatherService ?? WeatherService(),
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => RecommendationProvider(
            tmdbService: ctx.read<TmdbService>(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => LibraryProvider()..load()),
      ],
      child: MaterialApp(
        title: 'Weatherly',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: const RootScreen(),
      ),
    );
  }
}
