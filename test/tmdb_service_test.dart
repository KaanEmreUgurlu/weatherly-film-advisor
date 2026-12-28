import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weatherly_film_advisor/services/tmdb_service.dart';

import 'fakes.dart';

void main() {
  test('requests go to the proxy with the session token', () async {
    late http.Request sent;
    final service = TmdbService(
      accessToken: () => 'jeton',
      client: MockClient((request) async {
        sent = request;
        return jsonResponse({'id': 5, 'title': 'Film 5'});
      }),
    );
    final detail = await service.getMovieDetail(5);
    expect(detail.title, 'Film 5');
    expect(sent.url.path, '/functions/v1/tmdb/movie/5');
    expect(sent.headers['Authorization'], 'Bearer jeton');
    expect(sent.url.queryParameters.containsKey('api_key'), isFalse);
  });

  test('an expired session gives a clear message', () {
    final service = TmdbService(
      accessToken: () => null,
      client: MockClient((_) async => http.Response('{}', 401)),
    );
    expect(
      service.getMovieDetail(5),
      throwsA(
        isA<TmdbServiceException>().having(
          (e) => '$e',
          'mesaj',
          contains('yeniden giriş yap'),
        ),
      ),
    );
  });
}
