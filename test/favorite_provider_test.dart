import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/core/app_exception.dart';
import 'package:weatherly_film_advisor/providers/favorite_provider.dart';

import 'fakes.dart';

void main() {
  test('toggle adds, is read back, then removes', () async {
    final service = FakeFavoriteService();
    final favorites = FavoriteProvider(service);
    await favorites.load();
    await favorites.toggle(movie(1));
    expect(favorites.contains(movie(1)), isTrue);

    final restored = FavoriteProvider(service);
    await restored.load();
    expect(restored.movies.single.title, 'Film 1');
    await restored.toggle(movie(1));
    expect(restored.movies, isEmpty);
  });

  test('a failed save changes nothing on screen', () async {
    final service = FakeFavoriteService();
    final favorites = FavoriteProvider(service);
    await favorites.load();
    service.table.failing = true;
    await expectLater(favorites.toggle(movie(1)), throwsA(isA<AppException>()));
    expect(favorites.movies, isEmpty);
  });

  test('a failed load can be retried', () async {
    final service = FakeFavoriteService()..table.failing = true;
    final favorites = FavoriteProvider(service);
    await favorites.load();
    expect(favorites.error, isNotNull);
    service.table.failing = false;
    await favorites.load();
    expect(favorites.error, isNull);
    expect(favorites.loading, isFalse);
  });
}
