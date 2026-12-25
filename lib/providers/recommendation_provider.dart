import 'package:flutter/foundation.dart';

import '../models/movie.dart';
import '../models/questionnaire_answers.dart';
import '../models/weather_info.dart';
import '../services/recommendation_engine.dart';
import '../services/tmdb_service.dart';

enum MovieListStatus { idle, loading, loaded, error }

class RecommendationProvider extends ChangeNotifier {
  final TmdbService _tmdbService;

  RecommendationProvider({required TmdbService tmdbService})
      : _tmdbService = tmdbService;

  Mood? mood;
  GenrePreference? genrePreference;
  Company? company;

  MovieListStatus status = MovieListStatus.idle;
  List<Movie> movies = [];
  String? errorMessage;

  bool get hasAllAnswers =>
      mood != null && genrePreference != null && company != null;

  void setMood(Mood value) {
    mood = value;
    notifyListeners();
  }

  void setGenrePreference(GenrePreference value) {
    genrePreference = value;
    notifyListeners();
  }

  void setCompany(Company value) {
    company = value;
    notifyListeners();
  }

  void resetQuestionnaire() {
    mood = null;
    genrePreference = null;
    company = null;
    status = MovieListStatus.idle;
    movies = [];
    errorMessage = null;
    notifyListeners();
  }

  Future<void> fetchRecommendations(WeatherInfo weather) async {
    if (!hasAllAnswers) return;

    final answers = QuestionnaireAnswers(
      mood: mood!,
      genrePreference: genrePreference!,
      company: company!,
    );

    status = MovieListStatus.loading;
    errorMessage = null;
    notifyListeners();

    try {
      final genreIds = RecommendationEngine.buildGenreIds(answers, weather);
      final results = await _tmdbService.discoverMovies(genreIds: genreIds);
      movies = results;
      status = MovieListStatus.loaded;
    } catch (e) {
      errorMessage = e.toString();
      status = MovieListStatus.error;
    }
    notifyListeners();
  }
}
