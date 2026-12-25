import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';
import 'demo_movies.dart';
import 'recommendation_engine.dart';

class TmdbServiceException implements Exception {
  final String message;
  const TmdbServiceException(this.message);

  @override
  String toString() => message;
}

class MoviePage {
  final List<Movie> movies;
  final int totalPages;

  const MoviePage({required this.movies, required this.totalPages});
}

/// TMDB (The Movie Database) API istemcisi.
///
/// API anahtarı yoksa uygulama örnek (kurgusal) verilerle "demo modu"nda
/// çalışır, bkz. README.md.
class TmdbService {
  static const _baseUrl = 'https://api.themoviedb.org/3';

  final http.Client _client;
  final String? _apiKey;

  TmdbService({http.Client? client, String? apiKey})
      : _client = client ?? http.Client(),
        _apiKey = apiKey;

  String get _key => _apiKey ?? ApiConfig.tmdbApiKey;

  bool get isDemo => _key.isEmpty;

  Future<MoviePage> discoverMovies({
    required RecommendationQuery query,
    int page = 1,
  }) async {
    if (isDemo) return DemoMovies.discover(query, page);

    final json = await _get('/discover/movie', {
      'sort_by': 'popularity.desc',
      'include_adult': 'false',
      'vote_count.gte': '75',
      'with_genres': '${query.requiredGenreId}',
      if (query.excludedGenreIds.isNotEmpty)
        'without_genres': query.excludedGenreIds.join(','),
      'page': '$page',
    });
    final movies = (json['results'] as List<dynamic>? ?? [])
        .map((e) => Movie.fromJson(e as Map<String, dynamic>))
        .toList();
    return MoviePage(
      movies: movies,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
    );
  }

  Future<MovieDetail> getMovieDetail(int movieId) async {
    if (isDemo) return DemoMovies.detail(movieId);

    final json = await _get('/movie/$movieId', {
      'append_to_response': 'videos,credits,watch/providers',
      'include_video_language': 'tr,en,null',
    });
    return MovieDetail.fromJson(json);
  }

  Future<Map<String, dynamic>> _get(
    String path,
    Map<String, String> parameters,
  ) async {
    final uri = Uri.parse('$_baseUrl$path').replace(queryParameters: {
      'api_key': _key,
      'language': 'tr-TR',
      ...parameters,
    });

    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 15));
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
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
