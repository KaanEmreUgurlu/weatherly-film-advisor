import 'package:flutter/foundation.dart';

import '../models/movie.dart';
import '../services/favorite_service.dart';

/// Favori filmler. Kalıcı kopyası veritabanındadır.
class FavoriteProvider extends ChangeNotifier {
  final FavoriteService _service;

  List<Movie> movies = [];
  bool loading = true;
  String? error;

  FavoriteProvider(this._service);

  bool contains(Movie movie) => movies.any((m) => m.id == movie.id);

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      movies = await _service.fetchAll();
    } catch (e) {
      error = '$e';
    }
    loading = false;
    notifyListeners();
  }

  /// Film favorideyse çıkarır, değilse ekler.
  Future<void> toggle(Movie movie) async {
    final others = movies.where((m) => m.id != movie.id);
    if (contains(movie)) {
      await _service.remove(movie.id);
      movies = [...others];
    } else {
      await _service.add(movie);
      movies = [movie, ...others];
    }
    notifyListeners();
  }
}
