import '../models/answers.dart';
import '../models/genre.dart';
import '../models/movie.dart';
import '../models/weather_info.dart';

/// Üç cevabı ve havayı film aramasına çevirir.
///
/// Seçilen tür her filmde bulunur. Ruh hali (2 puan), hava (1 puan) ve kiminle
/// izlendiği (1 puan) yalnızca sıralamayı etkiler.
class RecommendationQuery {
  final Mood mood;
  final GenreChoice genre;
  final Company company;
  final WeatherCondition weather;

  const RecommendationQuery({
    required this.mood,
    required this.genre,
    required this.company,
    required this.weather,
  });

  int get requiredGenre => genre.genres.first;

  /// Aileyle izlerken, özellikle seçilmediyse korku ve gerilim çıkarılır.
  List<int> get excludedGenres =>
      company == Company.family && genre != GenreChoice.horror
      ? const [Genre.horror, Genre.thriller]
      : const [];

  int scoreOf(Movie movie) {
    var score = 0;
    for (final id in movie.genreIds) {
      if (mood.genres.contains(id)) score += 2;
      if (weather.genres.contains(id)) score += 1;
      if (company.genres.contains(id)) score += 1;
    }
    return score;
  }

  /// Puanı yüksek olan filmler başa gelir.
  List<Movie> rank(List<Movie> movies) =>
      [...movies]..sort((a, b) => scoreOf(b).compareTo(scoreOf(a)));
}
