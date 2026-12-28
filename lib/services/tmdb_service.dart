import 'package:http/http.dart' as http;

import '../core/api_config.dart';
import '../core/get_json.dart';
import '../models/movie.dart';
import 'recommendation_query.dart';

/// Film verisini TMDB'den (The Movie Database) getirir.
///
/// İstekler doğrudan TMDB'ye değil, Supabase'deki ara sunucuya gider. TMDB
/// anahtarını ara sunucu ekler; o da yalnızca giriş yapmış kullanıcıya yanıt
/// verdiği için istekte oturum jetonu gönderilir.
class TmdbService {
  final http.Client _client;
  final String? Function() accessToken;

  TmdbService({http.Client? client, required this.accessToken})
    : _client = client ?? http.Client();

  Future<List<Movie>> fetchRecommendations(RecommendationQuery query) async {
    final uri = Uri.parse('${ApiConfig.tmdbUrl}/discover/movie').replace(
      queryParameters: {
        'language': 'tr-TR',
        'sort_by': 'popularity.desc',
        'include_adult': 'false',
        'vote_count.gte': '75',
        'with_genres': '${query.requiredGenre}',
        if (query.excludedGenres.isNotEmpty)
          'without_genres': query.excludedGenres.join(','),
      },
    );
    final json = await getJson(
      _client,
      uri,
      headers: {
        'apikey': ApiConfig.supabaseKey,
        'Authorization': 'Bearer ${accessToken()}',
      },
    );
    final movies = (json['results'] as List<dynamic>)
        .map((e) => Movie.fromJson(e as Map<String, dynamic>))
        .toList();
    return query.rank(movies);
  }
}
