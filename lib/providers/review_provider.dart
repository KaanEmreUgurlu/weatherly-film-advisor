import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import '../models/movie.dart';
import '../models/movie_review.dart';
import '../services/review_service.dart';

/// Kullanıcının puan ve notları.
class ReviewProvider extends ChangeNotifier {
  final ReviewService _service;

  List<MovieReview> reviews = [];
  bool loading = true;
  String? error;

  ReviewProvider(this._service);

  MovieReview? reviewOf(Movie movie) =>
      reviews.where((r) => r.movie.id == movie.id).firstOrNull;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      reviews = await _service.fetchAll();
    } catch (e) {
      error = '$e';
    }
    loading = false;
    notifyListeners();
  }

  /// Film daha önce puanlandıysa günceller, puanlanmadıysa ekler.
  Future<void> save(MovieReview review) async {
    // Eski puanlar okunamadıysa ekleme mi güncelleme mi gerektiği bilinemez.
    if (loading || error != null) await load();
    if (error != null) throw AppException(error!);

    if (reviewOf(review.movie) == null) {
      await _service.create(review);
    } else {
      await _service.update(review);
    }
    reviews = [review, ..._others(review.movie)];
    notifyListeners();
  }

  Future<void> delete(Movie movie) async {
    await _service.delete(movie.id);
    reviews = [..._others(movie)];
    notifyListeners();
  }

  Iterable<MovieReview> _others(Movie movie) =>
      reviews.where((r) => r.movie.id != movie.id);
}
