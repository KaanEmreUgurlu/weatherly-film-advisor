import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherly_film_advisor/models/movie.dart';
import 'package:weatherly_film_advisor/providers/library_provider.dart';

import 'fakes.dart';

final _a = Movie.fromJson(movieJson(1));
final _b = Movie.fromJson(movieJson(2));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('favorites and watchlist survive a restart', () async {
    final library = LibraryProvider();
    await library.load();
    await library.toggle(LibraryList.favorites, _a);
    await library.toggle(LibraryList.watchlist, _b);

    final restored = LibraryProvider();
    await restored.load();
    expect(restored.moviesIn(LibraryList.favorites).single.id, 1);
    expect(restored.moviesIn(LibraryList.watchlist).single.title, 'Film 2');
  });

  test('toggling twice removes the movie', () async {
    final library = LibraryProvider();
    await library.toggle(LibraryList.favorites, _a);
    await library.toggle(LibraryList.favorites, _a);
    expect(library.contains(LibraryList.favorites, 1), isFalse);
  });

  test('history keeps the latest viewed first without duplicates', () async {
    final library = LibraryProvider();
    await library.addToHistory(_a);
    await library.addToHistory(_b);
    await library.addToHistory(_a);
    expect(library.moviesIn(LibraryList.history).map((m) => m.id), [1, 2]);
  });

  test('corrupt stored data does not break loading', () async {
    SharedPreferences.setMockInitialValues({'library.favorites': 'bozuk'});
    final library = LibraryProvider();
    await library.load();
    expect(library.moviesIn(LibraryList.favorites), isEmpty);
  });
}
