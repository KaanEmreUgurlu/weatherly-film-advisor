import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/recommendation_provider.dart';
import 'providers/weather_provider.dart';
import 'screens/home_screen.dart';
import 'services/location_service.dart';
import 'services/tmdb_service.dart';
import 'services/weather_service.dart';

class WeatherlyFilmAdvisorApp extends StatelessWidget {
  const WeatherlyFilmAdvisorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => LocationService()),
        Provider(create: (_) => WeatherService()),
        Provider(create: (_) => TmdbService()),
        ChangeNotifierProvider(
          create: (ctx) => WeatherProvider(
            locationService: ctx.read<LocationService>(),
            weatherService: ctx.read<WeatherService>(),
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => RecommendationProvider(
            tmdbService: ctx.read<TmdbService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Weatherly Film Advisor',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    );
  }
}
