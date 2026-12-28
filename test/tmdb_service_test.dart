import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weatherly_film_advisor/models/answers.dart';
import 'package:weatherly_film_advisor/models/weather_info.dart';
import 'package:weatherly_film_advisor/services/recommendation_query.dart';
import 'package:weatherly_film_advisor/services/tmdb_service.dart';

import 'fakes.dart';

const _query = RecommendationQuery(
  mood: Mood.happy,
  genre: GenreChoice.comedy,
  company: Company.family,
  weather: WeatherCondition.clear,
);

void main() {
  test('requests go to the proxy with the session token', () async {
    late http.Request sent;
    final service = TmdbService(
      accessToken: () => 'jeton',
      client: MockClient((request) async {
        sent = request;
        return jsonResponse({
          'results': [movieJson(5)],
        });
      }),
    );
    final movies = await service.fetchRecommendations(_query);
    expect(movies.single.title, 'Film 5');
    expect(sent.url.path, '/functions/v1/tmdb/discover/movie');
    expect(sent.url.queryParameters['with_genres'], '35');
    expect(sent.url.queryParameters['without_genres'], '27,53');
    expect(sent.url.queryParameters.containsKey('api_key'), isFalse);
    expect(sent.headers['Authorization'], 'Bearer jeton');
  });

  for (final (name, client, message) in [
    (
      'expired session',
      MockClient((_) async => http.Response('{}', 401)),
      'yeniden giriş yap',
    ),
    ('server error', MockClient((_) async => http.Response('{}', 502)), '502'),
    (
      'no connection',
      MockClient((_) async => throw http.ClientException('yok')),
      'İnternet',
    ),
  ]) {
    test('$name gives a clear message', () {
      final service = TmdbService(accessToken: () => null, client: client);
      expect(
        service.fetchRecommendations(_query),
        throwsA(predicate((e) => '$e'.contains(message))),
      );
    });
  }
}
