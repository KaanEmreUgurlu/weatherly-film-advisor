import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/library_provider.dart';
import 'providers/recommendation_provider.dart';
import 'providers/review_provider.dart';
import 'providers/weather_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/root_screen.dart';
import 'services/auth_service.dart';
import 'services/library_service.dart';
import 'services/location_service.dart';
import 'services/review_service.dart';
import 'services/tmdb_service.dart';
import 'services/weather_service.dart';

/// Uygulamanın kökü. Servisler dışarıdan verilir; testlerde sahteleri
/// kullanılabilir.
class WeatherlyFilmAdvisorApp extends StatelessWidget {
  final AuthService authService;
  final LibraryService libraryService;
  final ReviewService reviewService;
  final LocationService locationService;
  final WeatherService weatherService;
  final TmdbService tmdbService;

  const WeatherlyFilmAdvisorApp({
    super.key,
    required this.authService,
    required this.libraryService,
    required this.reviewService,
    required this.locationService,
    required this.weatherService,
    required this.tmdbService,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(authService),
      // Yalnızca kullanıcı değişince (giriş/çıkış) yeniden kurulur.
      child: Selector<AuthProvider, String?>(
        selector: (_, auth) => auth.user?.id,
        builder: (_, userId, __) => userId == null
            ? _buildApp(const AuthScreen())
            : _buildSignedIn(userId),
      ),
    );
  }

  /// Oturum açıkken gereken veriler. Anahtar (key) kullanıcı kimliği olduğu
  /// için başka biri girince öncekinin verileri ve açık ekranları silinir.
  Widget _buildSignedIn(String userId) {
    return MultiProvider(
      key: ValueKey(userId),
      providers: [
        Provider.value(value: tmdbService),
        ChangeNotifierProvider(
          create: (_) => WeatherProvider(
            locationService: locationService,
            weatherService: weatherService,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RecommendationProvider(tmdbService: tmdbService),
        ),
        ChangeNotifierProvider(
          create: (_) => LibraryProvider(libraryService)..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => ReviewProvider(reviewService)..load(),
        ),
      ],
      child: _buildApp(const RootScreen()),
    );
  }

  Widget _buildApp(Widget home) => MaterialApp(
    title: 'Weatherly',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    home: home,
  );
}
