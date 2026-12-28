import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/favorite_provider.dart';
import 'providers/review_provider.dart';
import 'providers/weather_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/root_screen.dart';
import 'services/auth_service.dart';
import 'services/favorite_service.dart';
import 'services/review_service.dart';
import 'services/tmdb_service.dart';
import 'services/weather_service.dart';

/// Uygulamanın kökü. Servisler dışarıdan verilir; testlerde sahteleri
/// kullanılabilir.
class WeatherlyApp extends StatelessWidget {
  final AuthService authService;
  final FavoriteService favoriteService;
  final ReviewService reviewService;
  final WeatherService weatherService;
  final TmdbService tmdbService;

  const WeatherlyApp({
    super.key,
    required this.authService,
    required this.favoriteService,
    required this.reviewService,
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
        builder: (_, userId, __) {
          if (userId == null) return _buildApp(const AuthScreen());
          return MultiProvider(
            // Başka biri girince öncekinin verileri silinir.
            key: ValueKey(userId),
            providers: [
              Provider.value(value: tmdbService),
              ChangeNotifierProvider(
                create: (_) => WeatherProvider(weatherService)..load(),
              ),
              ChangeNotifierProvider(
                create: (_) => FavoriteProvider(favoriteService)..load(),
              ),
              ChangeNotifierProvider(
                create: (_) => ReviewProvider(reviewService)..load(),
              ),
            ],
            child: _buildApp(const RootScreen()),
          );
        },
      ),
    );
  }

  Widget _buildApp(Widget home) => MaterialApp(
    title: 'Weatherly',
    debugShowCheckedModeBanner: false,
    theme: buildTheme(Brightness.light),
    darkTheme: buildTheme(Brightness.dark),
    home: home,
  );
}
