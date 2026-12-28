import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/api_config.dart';
import 'services/auth_service.dart';
import 'services/favorite_service.dart';
import 'services/review_service.dart';
import 'services/tmdb_service.dart';
import 'services/weather_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Cihazda kayıtlı oturum varsa burada geri yüklenir.
  await Supabase.initialize(
    url: ApiConfig.supabaseUrl,
    publishableKey: ApiConfig.supabaseKey,
  );

  final client = Supabase.instance.client;
  final authService = AuthService(client.auth);
  runApp(
    WeatherlyApp(
      authService: authService,
      favoriteService: FavoriteService(client),
      reviewService: ReviewService(client),
      weatherService: WeatherService(),
      tmdbService: TmdbService(accessToken: () => authService.accessToken),
    ),
  );
}
