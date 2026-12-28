import 'movie.dart';

/// Kullanıcının bir filme verdiği puan ve not.
class MovieReview {
  final Movie movie;
  final int rating;
  final String note;

  const MovieReview({
    required this.movie,
    required this.rating,
    this.note = '',
  });

  factory MovieReview.fromJson(Map<String, dynamic> json) => MovieReview(
    movie: Movie.fromJson(json['movie'] as Map<String, dynamic>),
    rating: json['rating'] as int,
    note: json['note'] as String,
  );

  /// `movie_reviews` tablosunun sütunları. Kullanıcı kimliğini veritabanı
  /// oturumdan kendisi ekler.
  Map<String, dynamic> toJson() => {
    'movie_id': movie.id,
    'movie': movie.toJson(),
    'rating': rating,
    'note': note,
  };
}
