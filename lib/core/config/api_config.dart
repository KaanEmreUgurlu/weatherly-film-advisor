/// Uygulamanın bağlandığı Supabase projesinin adresleri.
///
/// Buradaki "publishable" anahtar herkese açık olacak şekilde tasarlanmıştır:
/// verileri koruyan şey bu anahtar değil, veritabanındaki RLS kurallarıdır.
/// Gizli olan TMDB anahtarı uygulamada değil, Supabase sunucusunda durur.
class ApiConfig {
  ApiConfig._();

  static const supabaseUrl = 'https://bhprfqbltswjpqibrvee.supabase.co';
  static const supabaseKey = 'sb_publishable_fOhPOQ2orXxmsyLI3weF8Q_ovfEKEsa';

  /// Film verisini TMDB'den getiren ara sunucu.
  static const tmdbUrl = '$supabaseUrl/functions/v1/tmdb';

  /// TMDB görselinin ara sunucudaki adresi; görsel yoksa null döner.
  static String? imageUrl(String size, String? path) =>
      path == null ? null : '$supabaseUrl/functions/v1/tmdb-image/$size$path';
}
