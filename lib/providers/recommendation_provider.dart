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

  static const questionCount = 3;

  Mood? mood;
  GenrePreference? genrePreference;
  Company? company;

  /// Ekrandaki sorunun sırası (0 tabanlı).
  int step = 0;

  MovieListStatus status = MovieListStatus.idle;
  List<Movie> movies = [];
  String? errorMessage;
  String? loadMoreError;
  bool loadingMore = false;
  RecommendationQuery? query;

  int _page = 0;
  int _totalPages = 0;
  int _request = 0;

  bool get isDemo => _tmdbService.isDemo;

  bool get hasMore => _page < _totalPages;

  bool get hasAllAnswers =>
      mood != null && genrePreference != null && company != null;

  void setMood(Mood value) {
    mood = value;
    step = 1;
    notifyListeners();
  }

  void setGenrePreference(GenrePreference value) {
    genrePreference = value;
    step = 2;
    notifyListeners();
  }

  void setCompany(Company value) {
    company = value;
    notifyListeners();
  }

  void previousStep() {
    if (step == 0) return;
    step--;
    notifyListeners();
  }

  void resetQuestionnaire() {
    _request++;
    mood = null;
    genrePreference = null;
    company = null;
    step = 0;
    status = MovieListStatus.idle;
    movies = [];
    query = null;
    errorMessage = null;
    loadMoreError = null;
    loadingMore = false;
    _page = 0;
    _totalPages = 0;
    notifyListeners();
  }

  Future<void> fetchRecommendations(WeatherInfo weather) async {
    if (!hasAllAnswers) return;

    final request = ++_request;
    final current = RecommendationEngine.buildQuery(
      QuestionnaireAnswers(
        mood: mood!,
        genrePreference: genrePreference!,
        company: company!,
      ),
      weather,
    );
    query = current;
    movies = [];
    _page = 0;
    _totalPages = 0;
    status = MovieListStatus.loading;
    errorMessage = null;
    loadMoreError = null;
    loadingMore = false;
    notifyListeners();

    try {
      final result = await _tmdbService.discoverMovies(query: current);
      if (request != _request) return;
      movies = _ranked(current, result.movies);
      _page = 1;
      _totalPages = result.totalPages;
      status = MovieListStatus.loaded;
    } catch (e) {
      if (request != _request) return;
      errorMessage = e.toString();
      status = MovieListStatus.error;
    }
    notifyListeners();
  }

  Future<void> loadMore() async {
    final current = query;
    if (current == null || loadingMore || !hasMore) return;

    final request = _request;
    loadingMore = true;
    loadMoreError = null;
    notifyListeners();

    try {
      final result = await _tmdbService.discoverMovies(
        query: current,
        page: _page + 1,
      );
      if (request != _request) return;
      final known = movies.map((m) => m.id).toSet();
      movies = [
        ...movies,
        ..._ranked(current, result.movies.where((m) => known.add(m.id))),
      ];
      _page++;
      _totalPages = result.totalPages;
    } catch (e) {
      if (request != _request) return;
      loadMoreError = e.toString();
    }
    loadingMore = false;
    notifyListeners();
  }

  /// Puanı yüksek olanlar öne gelir; eşitlikte popülerlik sırası korunur.
  List<Movie> _ranked(RecommendationQuery query, Iterable<Movie> source) {
    final indexed = source.toList().asMap().entries.toList()
      ..sort((a, b) {
        final byScore = query
            .scoreOf(b.value.genreIds)
            .compareTo(query.scoreOf(a.value.genreIds));
        return byScore != 0 ? byScore : a.key.compareTo(b.key);
      });
    return indexed.map((e) => e.value).toList();
  }
}
