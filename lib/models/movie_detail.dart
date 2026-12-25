class CastMember {
  final String name;
  final String character;
  final String? profilePath;

  const CastMember({
    required this.name,
    required this.character,
    this.profilePath,
  });

  String? get profileUrl => profilePath == null
      ? null
      : 'https://image.tmdb.org/t/p/w185$profilePath';
}

/// Türkiye'de filmin izlenebileceği platformlar (kaynak: JustWatch).
class WatchOptions {
  final List<String> streaming;
  final List<String> rent;
  final List<String> buy;
  final String? link;

  const WatchOptions({
    this.streaming = const [],
    this.rent = const [],
    this.buy = const [],
    this.link,
  });

  bool get isEmpty => streaming.isEmpty && rent.isEmpty && buy.isEmpty;

  factory WatchOptions.fromJson(Map<String, dynamic>? json) {
    List<String> names(String key) => ((json?[key] as List<dynamic>?) ?? [])
        .map((e) => (e as Map<String, dynamic>)['provider_name'] as String)
        .toList();

    return WatchOptions(
      streaming: names('flatrate'),
      rent: names('rent'),
      buy: names('buy'),
      link: json?['link'] as String?,
    );
  }
}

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
  final String? trailerUrl;
  final List<CastMember> cast;
  final WatchOptions watch;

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
    this.trailerUrl,
    this.cast = const [],
    this.watch = const WatchOptions(),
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
      trailerUrl: _trailerUrl(json['videos'] as Map<String, dynamic>?),
      cast: (((json['credits'] as Map<String, dynamic>?)?['cast']
                  as List<dynamic>?) ??
              [])
          .take(12)
          .map((e) => e as Map<String, dynamic>)
          .map((e) => CastMember(
                name: (e['name'] as String?) ?? '',
                character: (e['character'] as String?) ?? '',
                profilePath: e['profile_path'] as String?,
              ))
          .toList(),
      watch: WatchOptions.fromJson(
        ((json['watch/providers'] as Map<String, dynamic>?)?['results']
            as Map<String, dynamic>?)?['TR'] as Map<String, dynamic>?,
      ),
    );
  }

  static String? _trailerUrl(Map<String, dynamic>? videos) {
    for (final video in (videos?['results'] as List<dynamic>?) ?? []) {
      final map = video as Map<String, dynamic>;
      if (map['site'] == 'YouTube' && map['type'] == 'Trailer') {
        return 'https://www.youtube.com/watch?v=${Uri.encodeQueryComponent(map['key'] as String)}';
      }
    }
    return null;
  }
}
