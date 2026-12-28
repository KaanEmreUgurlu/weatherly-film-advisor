import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_exception.dart';
import '../models/movie.dart';

/// Favori filmleri `saved_movies` tablosunda tutar.
///
/// Sorgularda kullanıcı filtresi yoktur: RLS kuralı sayesinde veritabanı
/// zaten yalnızca oturum sahibinin satırlarını döndürür ve değiştirir.
class FavoriteService {
  static const _table = 'saved_movies';
  static const _list = 'favorites';

  final SupabaseClient _client;

  FavoriteService(this._client);

  Future<List<Movie>> fetchAll() => guardData(() async {
    final rows = await _client
        .from(_table)
        .select('movie')
        .eq('list', _list)
        .order('added_at', ascending: false);
    return rows
        .map((row) => Movie.fromJson(row['movie'] as Map<String, dynamic>))
        .toList();
  });

  /// Film listede yoksa ekler, varsa üzerine yazar.
  Future<void> add(Movie movie) => guardData(
    () => _client.from(_table).upsert({
      'list': _list,
      'movie_id': movie.id,
      'movie': movie.toJson(),
    }),
  );

  Future<void> remove(int movieId) => guardData(
    () =>
        _client.from(_table).delete().eq('list', _list).eq('movie_id', movieId),
  );
}
