import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/models/movie_detail.dart';

void main() {
  test('parses trailer, cast and watch providers', () {
    final detail = MovieDetail.fromJson({
      'id': 1,
      'title': 'Film',
      'videos': {
        'results': [
          {'site': 'YouTube', 'type': 'Teaser', 'key': 'teaser'},
          {'site': 'YouTube', 'type': 'Trailer', 'key': 'abc'},
        ],
      },
      'credits': {
        'cast': [
          {'name': 'Oyuncu', 'character': 'Rol', 'profile_path': null},
        ],
      },
      'watch/providers': {
        'results': {
          'TR': {
            'link': 'https://example.com/izle',
            'flatrate': [
              {'provider_name': 'Servis A'},
            ],
            'rent': [
              {'provider_name': 'Servis B'},
            ],
          },
        },
      },
    });

    expect(detail.trailerUrl, 'https://www.youtube.com/watch?v=abc');
    expect(detail.cast.single.name, 'Oyuncu');
    expect(detail.watch.streaming, ['Servis A']);
    expect(detail.watch.rent, ['Servis B']);
    expect(detail.watch.buy, isEmpty);
  });

  test('missing extras give empty values', () {
    final detail = MovieDetail.fromJson({'id': 1});
    expect(detail.trailerUrl, isNull);
    expect(detail.cast, isEmpty);
    expect(detail.watch.isEmpty, isTrue);
  });
}
