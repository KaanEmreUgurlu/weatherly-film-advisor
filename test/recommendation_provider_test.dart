import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/models/questionnaire_answers.dart';
import 'package:weatherly_film_advisor/models/weather_info.dart';
import 'package:weatherly_film_advisor/providers/recommendation_provider.dart';
import 'package:weatherly_film_advisor/services/tmdb_service.dart';

import 'fakes.dart';

const _weather = WeatherInfo(
  temperatureC: 20,
  condition: WeatherCondition.rain,
  isDay: true,
);

RecommendationProvider _provider(Map<int, List<Map<String, dynamic>>> pages) =>
    RecommendationProvider(
        tmdbService: TmdbService(
          client: pagedTmdb(pages),
          accessToken: () => 'test',
        ),
      )
      ..setMood(Mood.sad)
      ..setGenrePreference(GenrePreference.comedy)
      ..setCompany(Company.alone);

void main() {
  test('answering advances the step and reset returns to the first one', () {
    final provider = _provider({});
    expect(provider.step, 2);
    provider.resetQuestionnaire();
    expect(provider.step, 0);
    expect(provider.mood, isNull);
  });

  test('back goes to the previous question', () {
    final provider = _provider({})..previousStep();
    expect(provider.step, 1);
  });

  test('films matching mood and weather come first', () async {
    final provider = _provider({
      1: [
        movieJson(1),
        movieJson(2, genres: [35, 18]),
      ],
    });
    await provider.fetchRecommendations(_weather);
    expect(provider.movies.map((m) => m.id), [2, 1]);
  });

  test('loadMore appends the next page without duplicates', () async {
    final provider = _provider({
      1: [movieJson(1), movieJson(2)],
      2: [movieJson(2), movieJson(3)],
    });
    await provider.fetchRecommendations(_weather);
    expect(provider.hasMore, isTrue);
    await provider.loadMore();
    expect(provider.movies.map((m) => m.id), [1, 2, 3]);
    expect(provider.hasMore, isFalse);
  });

  test('a response arriving after reset is ignored', () async {
    final provider = _provider({
      1: [movieJson(1)],
    });
    final pending = provider.fetchRecommendations(_weather);
    provider.resetQuestionnaire();
    await pending;
    expect(provider.movies, isEmpty);
    expect(provider.status, MovieListStatus.idle);
  });
}
