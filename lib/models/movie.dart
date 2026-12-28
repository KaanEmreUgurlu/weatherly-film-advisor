import '../core/api_config.dart';

class Movie {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final double voteAverage;
  final String releaseDate;
  final List<int> genreIds;

  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.voteAverage,
    required this.releaseDate,
    required this.genreIds,
  });

  /// Afişin ara sunucudaki adresi; afiş yoksa null.
  String? get posterUrl =>
      posterPath == null ? null : '${ApiConfig.imageUrl}/w500$posterPath';

  String get year => releaseDate.split('-').first;

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'] as int,
      title: (json['title'] as String?) ?? 'Bilinmeyen Film',
      overview: (json['overview'] as String?) ?? '',
      posterPath: json['poster_path'] as String?,
      voteAverage: ((json['vote_average'] as num?) ?? 0).toDouble(),
      releaseDate: (json['release_date'] as String?) ?? '',
      genreIds: ((json['genre_ids'] as List<dynamic>?) ?? [])
          .map((e) => e as int)
          .toList(),
    );
  }

  /// TMDB yanıtıyla aynı biçim; veritabanında saklamak için.
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'overview': overview,
    'poster_path': posterPath,
    'vote_average': voteAverage,
    'release_date': releaseDate,
    'genre_ids': genreIds,
  };
}
