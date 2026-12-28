import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_exception.dart';
import '../models/movie_review.dart';

/// Puan ve notları `movie_reviews` tablosunda ekler, okur, günceller ve siler.
class ReviewService {
  static const _table = 'movie_reviews';

  final SupabaseClient _client;

  ReviewService(this._client);

  Future<List<MovieReview>> fetchAll() => guardData(() async {
    final rows = await _client
        .from(_table)
        .select('movie, rating, note')
        .order('updated_at', ascending: false);
    return rows.map(MovieReview.fromJson).toList();
  });

  Future<void> create(MovieReview review) =>
      guardData(() => _client.from(_table).insert(review.toJson()));

  /// `single()`, güncellenecek satır bulunamazsa hata verilmesini sağlar.
  Future<void> update(MovieReview review) => guardData(
    () => _client
        .from(_table)
        .update({
          'rating': review.rating,
          'note': review.note,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('movie_id', review.movie.id)
        .select('movie_id')
        .single(),
  );

  Future<void> delete(int movieId) =>
      guardData(() => _client.from(_table).delete().eq('movie_id', movieId));
}
