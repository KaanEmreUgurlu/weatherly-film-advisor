import 'package:flutter/foundation.dart';

import '../models/library_list.dart';
import '../models/load_status.dart';
import '../models/movie.dart';
import '../services/data_exception.dart';
import '../services/library_service.dart';

/// Favoriler, izlenecekler ve geçmiş. Kalıcı kopyası veritabanındadır.
class LibraryProvider extends ChangeNotifier {
  final LibraryService _service;

  LibraryProvider(this._service);

  Map<LibraryList, List<Movie>> _lists = {
    for (final list in LibraryList.values) list: <Movie>[],
  };

  LoadStatus status = LoadStatus.loading;
  String? errorMessage;

  Future<void>? _loading;
  bool _disposed = false;

  /// Sonucu beklenen işlemler; aynı düğmeye üst üste basılmasını engeller.
  final _pending = <(LibraryList, int)>{};

  List<Movie> moviesIn(LibraryList list) => List.unmodifiable(_lists[list]!);

  bool contains(LibraryList list, int movieId) =>
      _lists[list]!.any((m) => m.id == movieId);

  /// Aynı anda birden fazla çağrılsa da veritabanından bir kez okur.
  Future<void> load() => _loading ??= _read();

  Future<void> retry() {
    _loading = null;
    return load();
  }

  /// Film listedeyse çıkarır, değilse ekler.
  Future<void> toggle(LibraryList list, Movie movie) async {
    if (!_pending.add((list, movie.id))) return;
    try {
      await _requireLoaded();
      if (contains(list, movie.id)) {
        await _change(
          list,
          (movies) => movies..removeWhere((m) => m.id == movie.id),
          () => _service.remove(list, movie.id),
        );
      } else {
        await _add(list, movie);
      }
    } finally {
      _pending.remove((list, movie.id));
    }
  }

  Future<void> addToHistory(Movie movie) async {
    await _requireLoaded();
    await _add(LibraryList.history, movie);
  }

  Future<void> clearHistory() async {
    await _requireLoaded();
    await _change(
      LibraryList.history,
      (movies) => movies..clear(),
      () => _service.clear(LibraryList.history),
    );
  }

  Future<void> _add(LibraryList list, Movie movie) => _change(
    list,
    (movies) => [
      movie,
      ...movies.where((m) => m.id != movie.id),
    ].take(list.limit).toList(),
    () => _service.save(list, movie),
  );

  /// Ekranı hemen günceller; kayıt başarısız olursa eski haline döndürür.
  Future<void> _change(
    LibraryList list,
    List<Movie> Function(List<Movie> movies) edit,
    Future<void> Function() save,
  ) async {
    final previous = _lists[list]!;
    _lists[list] = edit([...previous]);
    _notify();
    try {
      await save();
    } catch (_) {
      _lists[list] = previous;
      _notify();
      rethrow;
    }
  }

  Future<void> _requireLoaded() async {
    if (status == LoadStatus.error) await retry();
    await load();
    if (status == LoadStatus.error) {
      throw DataException(errorMessage!);
    }
  }

  Future<void> _read() async {
    status = LoadStatus.loading;
    errorMessage = null;
    _notify();
    try {
      final results = await Future.wait(LibraryList.values.map(_service.fetch));
      _lists = Map.fromIterables(LibraryList.values, results);
      status = LoadStatus.loaded;
    } catch (e) {
      errorMessage = e.toString();
      status = LoadStatus.error;
    }
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
