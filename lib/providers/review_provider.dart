import 'package:flutter/foundation.dart';

import '../models/load_status.dart';
import '../models/movie_review.dart';
import '../services/data_exception.dart';
import '../services/review_service.dart';

/// Kullanıcının puan ve notları.
class ReviewProvider extends ChangeNotifier {
  final ReviewService _service;

  ReviewProvider(this._service);

  List<MovieReview> _reviews = [];
  LoadStatus status = LoadStatus.loading;
  String? errorMessage;
  bool _disposed = false;

  List<MovieReview> get reviews => List.unmodifiable(_reviews);

  MovieReview? reviewOf(int movieId) =>
      _reviews.where((r) => r.movie.id == movieId).firstOrNull;

  Future<void> load() async {
    status = LoadStatus.loading;
    errorMessage = null;
    _notify();
    try {
      _reviews = await _service.fetchAll();
      status = LoadStatus.loaded;
    } catch (e) {
      errorMessage = e.toString();
      status = LoadStatus.error;
    }
    _notify();
  }

  /// Film daha önce puanlandıysa günceller, puanlanmadıysa ekler.
  Future<void> save(MovieReview review) async {
    // Eski puan bilinmeden ekleme mi güncelleme mi gerektiği anlaşılamaz.
    if (status != LoadStatus.loaded) await load();
    if (status == LoadStatus.error) throw DataException(errorMessage!);

    final id = review.movie.id;
    if (reviewOf(id) == null) {
      await _service.create(review);
    } else {
      await _service.update(review);
    }
    _reviews = [review, ..._reviews.where((r) => r.movie.id != id)];
    _notify();
  }

  Future<void> delete(int movieId) async {
    await _service.delete(movieId);
    _reviews = _reviews.where((r) => r.movie.id != movieId).toList();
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
