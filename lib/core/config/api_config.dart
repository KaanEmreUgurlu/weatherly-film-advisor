import 'package:flutter_dotenv/flutter_dotenv.dart';

/// TMDB API anahtarını .env dosyasından okur.
///
/// Kurulum için proje köküne bir `.env` dosyası ekleyip içine
/// `TMDB_API_KEY=senin_api_anahtarin` yazman yeterli.
/// Detaylar için README.md dosyasına bak.
class ApiConfig {
  ApiConfig._();

  static String get tmdbApiKey => dotenv.env['TMDB_API_KEY'] ?? '';

  static bool get isTmdbConfigured => tmdbApiKey.isNotEmpty;
}
