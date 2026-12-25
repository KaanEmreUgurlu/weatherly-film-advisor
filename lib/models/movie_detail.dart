class MovieDetail {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? backdropPath;
  final double voteAverage;
  final String releaseDate;
  final int runtimeMinutes;
  final List<String> genres;
  final String tagline;

  const MovieDetail({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.voteAverage,
    required this.releaseDate,
    required this.runtimeMinutes,
    required this.genres,
    required this.tagline,
  });

  String? get posterUrl =>
      posterPath == null ? null : 'https://image.tmdb.org/t/p/w500$posterPath';

  String? get backdropUrl => backdropPath == null
      ? null
      : 'https://image.tmdb.org/t/p/w780$backdropPath';

  factory MovieDetail.fromJson(Map<String, dynamic> json) {
    return MovieDetail(
      id: json['id'] as int,
      title: (json['title'] as String?) ?? 'Bilinmeyen Film',
      overview: (json['overview'] as String?) ?? '',
      posterPath: json['poster_path'] as String?,
      backdropPath: json['backdrop_path'] as String?,
      voteAverage: ((json['vote_average'] as num?) ?? 0).toDouble(),
      releaseDate: (json['release_date'] as String?) ?? '',
      runtimeMinutes: ((json['runtime'] as num?) ?? 0).toInt(),
      genres: ((json['genres'] as List<dynamic>?) ?? [])
          .map((e) => (e as Map<String, dynamic>)['name'] as String)
          .toList(),
      tagline: (json['tagline'] as String?) ?? '',
    );
  }
}
