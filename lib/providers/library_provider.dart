import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/movie.dart';

enum LibraryList { favorites, watchlist, history }

/// Favoriler, izleme listesi ve geçmişi cihazda saklar.
class LibraryProvider extends ChangeNotifier {
  static const _historyLimit = 50;

  final Map<LibraryList, List<Movie>> _lists = {
    for (final list in LibraryList.values) list: <Movie>[],
  };

  Future<void>? _loading;

  List<Movie> moviesIn(LibraryList list) => List.unmodifiable(_lists[list]!);

  bool contains(LibraryList list, int movieId) =>
      _lists[list]!.any((m) => m.id == movieId);

  /// Birden fazla çağrılsa da depodan yalnızca bir kez okur.
  Future<void> load() => _loading ??= _read();

  Future<void> toggle(LibraryList list, Movie movie) async {
    await load();
    final movies = _lists[list]!;
    if (contains(list, movie.id)) {
      movies.removeWhere((m) => m.id == movie.id);
    } else {
      movies.insert(0, movie);
    }
    notifyListeners();
    await _write(list);
  }

  Future<void> addToHistory(Movie movie) async {
    await load();
    final history = _lists[LibraryList.history]!
      ..removeWhere((m) => m.id == movie.id)
      ..insert(0, movie);
    if (history.length > _historyLimit) {
      history.removeRange(_historyLimit, history.length);
    }
    notifyListeners();
    await _write(LibraryList.history);
  }

  Future<void> clearHistory() async {
    await load();
    _lists[LibraryList.history]!.clear();
    notifyListeners();
    await _write(LibraryList.history);
  }

  String _key(LibraryList list) => 'library.${list.name}';

  Future<void> _read() async {
    final preferences = await SharedPreferences.getInstance();
    for (final list in LibraryList.values) {
      try {
        final raw = preferences.getString(_key(list));
        if (raw == null) continue;
        _lists[list]!.addAll((jsonDecode(raw) as List<dynamic>)
            .map((e) => Movie.fromJson(e as Map<String, dynamic>)));
      } catch (_) {
        // Bozuk kayıt yok sayılır.
      }
    }
    notifyListeners();
  }

  Future<void> _write(LibraryList list) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _key(list),
      jsonEncode(_lists[list]!.map((m) => m.toJson()).toList()),
    );
  }
}
