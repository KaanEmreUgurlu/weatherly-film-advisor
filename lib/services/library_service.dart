import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/library_list.dart';
import '../models/movie.dart';
import 'data_exception.dart';

/// Kullanıcının listelerini `saved_movies` tablosunda tutar.
///
/// Sorgularda kullanıcı filtresi yoktur: RLS kuralı sayesinde veritabanı
/// zaten yalnızca oturum sahibinin satırlarını döndürür ve değiştirir.
class LibraryService {
  static const _table = 'saved_movies';

  final SupabaseClient _client;

  LibraryService(this._client);

  /// Bir listedeki filmler, en son eklenen başta.
  Future<List<Movie>> fetch(LibraryList list) => guardData(() async {
    final rows = await _client
        .from(_table)
        .select('movie')
        .eq('list', list.name)
        .order('added_at', ascending: false)
        .limit(list.limit);
    return rows
        .map((row) => Movie.fromJson(row['movie'] as Map<String, dynamic>))
        .toList();
  });

  /// Film listede yoksa ekler, varsa eklenme zamanını yeniler.
  Future<void> save(LibraryList list, Movie movie) => guardData(
    () => _client.from(_table).upsert({
      'list': list.name,
      'movie_id': movie.id,
      'movie': movie.toJson(),
      'added_at': DateTime.now().toUtc().toIso8601String(),
    }),
  );

  Future<void> remove(LibraryList list, int movieId) => guardData(
    () => _client
        .from(_table)
        .delete()
        .eq('list', list.name)
        .eq('movie_id', movieId),
  );

  Future<void> clear(LibraryList list) =>
      guardData(() => _client.from(_table).delete().eq('list', list.name));
}
