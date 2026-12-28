import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';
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

/// Film verisini TMDB'den (The Movie Database) getirir.
///
/// İstekler doğrudan TMDB'ye değil, Supabase'deki ara sunucuya gider. TMDB
/// anahtarını ara sunucu ekler; o da yalnızca giriş yapmış kullanıcıya yanıt
/// verdiği için her istekte oturum jetonu gönderilir.
class TmdbService {
  final http.Client _client;
  final String? Function() _accessToken;

  TmdbService({http.Client? client, required String? Function() accessToken})
    : _client = client ?? http.Client(),
      _accessToken = accessToken;

  Future<MoviePage> discoverMovies({
    required RecommendationQuery query,
    int page = 1,
  }) async {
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
    final uri = Uri.parse(
      '${ApiConfig.tmdbUrl}$path',
    ).replace(queryParameters: {'language': 'tr-TR', ...parameters});

    final http.Response response;
    try {
      response = await _client
          .get(
            uri,
            headers: {
              'apikey': ApiConfig.supabaseKey,
              'Authorization': 'Bearer ${_accessToken() ?? ''}',
            },
          )
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const TmdbServiceException(
        'Film servisine ulaşılamadı. İnternet bağlantını kontrol et.',
      );
    }

    if (response.statusCode == 401) {
      throw const TmdbServiceException(
        'Oturumun sona ermiş. Çıkış yapıp yeniden giriş yap.',
      );
    }
    if (response.statusCode != 200) {
      throw TmdbServiceException(
        'Film servisi hata döndürdü (${response.statusCode}).',
      );
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
