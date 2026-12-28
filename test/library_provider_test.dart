import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/models/library_list.dart';
import 'package:weatherly_film_advisor/models/load_status.dart';
import 'package:weatherly_film_advisor/models/movie.dart';
import 'package:weatherly_film_advisor/providers/library_provider.dart';
import 'package:weatherly_film_advisor/services/data_exception.dart';

import 'fakes.dart';

final _a = Movie.fromJson(movieJson(1));
final _b = Movie.fromJson(movieJson(2));

void main() {
  test('favorites and watchlist survive a restart', () async {
    final service = FakeLibraryService();
    final library = LibraryProvider(service);
    await library.toggle(LibraryList.favorites, _a);
    await library.toggle(LibraryList.watchlist, _b);

    final restored = LibraryProvider(service);
    await restored.load();
    expect(restored.moviesIn(LibraryList.favorites).single.id, 1);
    expect(restored.moviesIn(LibraryList.watchlist).single.title, 'Film 2');
  });

  test('toggling twice removes the movie', () async {
    final library = LibraryProvider(FakeLibraryService());
    await library.toggle(LibraryList.favorites, _a);
    await library.toggle(LibraryList.favorites, _a);
    expect(library.contains(LibraryList.favorites, 1), isFalse);
  });

  test('a double tap changes the list only once', () async {
    final library = LibraryProvider(FakeLibraryService());
    await Future.wait([
      library.toggle(LibraryList.favorites, _a),
      library.toggle(LibraryList.favorites, _a),
    ]);
    expect(library.contains(LibraryList.favorites, 1), isTrue);
  });

  test('history keeps the latest first and can be cleared', () async {
    final library = LibraryProvider(FakeLibraryService());
    await library.addToHistory(_a);
    await library.addToHistory(_b);
    await library.addToHistory(_a);
    expect(library.moviesIn(LibraryList.history).map((m) => m.id), [1, 2]);
    await library.clearHistory();
    expect(library.moviesIn(LibraryList.history), isEmpty);
  });

  test('a failed save restores the previous list', () async {
    final service = FakeLibraryService();
    final library = LibraryProvider(service);
    await library.load();
    service.failing = true;
    await expectLater(
      library.toggle(LibraryList.favorites, _a),
      throwsA(isA<DataException>()),
    );
    expect(library.contains(LibraryList.favorites, 1), isFalse);
  });

  test('a failed load shows an error and can be retried', () async {
    final service = FakeLibraryService()..failing = true;
    final library = LibraryProvider(service);
    await library.load();
    expect(library.status, LoadStatus.error);
    service.failing = false;
    await library.retry();
    expect(library.status, LoadStatus.loaded);
  });

  test('simultaneous loads read the database once', () async {
    final service = FakeLibraryService();
    final library = LibraryProvider(service);
    await Future.wait([library.load(), library.load()]);
    expect(service.reads, LibraryList.values.length);
  });
}
