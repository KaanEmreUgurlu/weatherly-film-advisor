import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';

class TmdbServiceException implements Exception {
  final String message;
  const TmdbServiceException(this.message);

  @override
  String toString() => message;
}

/// TMDB (The Movie Database) API istemcisi.
/// Ücretsiz bir API anahtarı gerektirir, bkz. README.md.
class TmdbService {
  static const _baseUrl = 'https://api.themoviedb.org/3';

  void _ensureConfigured() {
    if (!ApiConfig.isTmdbConfigured) {
      throw const TmdbServiceException(
        'TMDB API anahtarı ayarlanmamış. .env dosyasına TMDB_API_KEY ekle '
        '(bkz. README.md).',
      );
    }
  }

  /// Verilen tür id'lerinden en az birine sahip, popüler filmleri getirir.
  Future<List<Movie>> discoverMovies({
    required List<int> genreIds,
    int page = 1,
  }) async {
    _ensureConfigured();

    final uri = Uri.parse('$_baseUrl/discover/movie').replace(queryParameters: {
      'api_key': ApiConfig.tmdbApiKey,
      'language': 'tr-TR',
      'sort_by': 'popularity.desc',
      'include_adult': 'false',
      'vote_count.gte': '75',
      'with_genres': genreIds.join('|'),
      'page': page.toString(),
    });

    final response = await _get(uri);
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final results = (json['results'] as List<dynamic>? ?? [])
        .map((e) => Movie.fromJson(e as Map<String, dynamic>))
        .toList();
    return results;
  }

  Future<MovieDetail> getMovieDetail(int movieId) async {
    _ensureConfigured();

    final uri = Uri.parse('$_baseUrl/movie/$movieId').replace(queryParameters: {
      'api_key': ApiConfig.tmdbApiKey,
      'language': 'tr-TR',
    });

    final response = await _get(uri);
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return MovieDetail.fromJson(json);
  }

  Future<http.Response> _get(Uri uri) async {
    final http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const TmdbServiceException(
        'TMDB servisine ulaşılamadı. İnternet bağlantını kontrol et.',
      );
    }

    if (response.statusCode == 401) {
      throw const TmdbServiceException(
        'TMDB API anahtarı geçersiz. .env dosyasındaki TMDB_API_KEY değerini kontrol et.',
      );
    }
    if (response.statusCode != 200) {
      throw TmdbServiceException(
        'TMDB servisi hata döndürdü (${response.statusCode}).',
      );
    }
    return response;
  }
}
