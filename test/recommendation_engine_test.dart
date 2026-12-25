import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/models/questionnaire_answers.dart';
import 'package:weatherly_film_advisor/models/weather_info.dart';
import 'package:weatherly_film_advisor/services/recommendation_engine.dart';

const _storm = WeatherInfo(
  temperatureC: 5,
  condition: WeatherCondition.thunderstorm,
  isDay: false,
);

RecommendationQuery _build(GenrePreference genre, Company company,
        [Mood mood = Mood.sad]) =>
    RecommendationEngine.buildQuery(
      QuestionnaireAnswers(
          mood: mood, genrePreference: genre, company: company),
      _storm,
    );

void main() {
  test('chosen genre is always required', () {
    final query = _build(GenrePreference.documentary, Company.alone);
    expect(query.requiredGenreId, GenrePreference.documentary.tmdbGenreId);
    expect(query.excludedGenreIds, isEmpty);
    expect(query.genreReplaced, isFalse);
  });

  test('mood and weather only boost ranking', () {
    final query = _build(GenrePreference.documentary, Company.alone);
    expect(query.boostWeights[18], 2); // hüzünlü -> dram
    expect(query.boostWeights[53], 1); // fırtına -> gerilim
    expect(query.boostWeights.containsKey(99), isFalse);
  });

  test('family company excludes horror and thriller from the results', () {
    final query = _build(GenrePreference.comedy, Company.family);
    expect(query.excludedGenreIds, containsAll([27, 53]));
    expect(query.boostWeights.containsKey(27), isFalse);
    expect(query.boostWeights.containsKey(53), isFalse);
  });

  test('family company replaces a horror choice with family films', () {
    final query = _build(GenrePreference.horror, Company.family);
    expect(query.requiredGenreId, 10751);
    expect(query.genreReplaced, isTrue);
  });
}
