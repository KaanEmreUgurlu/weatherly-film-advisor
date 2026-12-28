/// Kullanıcının film listeleri. Adları veritabanındaki `list` sütunuyla aynıdır.
enum LibraryList {
  favorites(limit: 500),
  watchlist(limit: 500),
  history(limit: 50);

  /// Ekranda gösterilecek en fazla film sayısı.
  final int limit;

  const LibraryList({required this.limit});
}
