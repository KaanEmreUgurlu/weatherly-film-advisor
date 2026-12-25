import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/models/questionnaire_answers.dart';
import 'package:weatherly_film_advisor/models/weather_info.dart';
import 'package:weatherly_film_advisor/services/recommendation_engine.dart';

void main() {
  group('RecommendationEngine', () {
    test('explicit genre preference outranks weather/mood-derived genres', () {
      const answers = QuestionnaireAnswers(
        mood: Mood.sad,
        genrePreference: GenrePreference.documentary,
        company: Company.alone,
      );
      const weather = WeatherInfo(
        temperatureC: 18,
        condition: WeatherCondition.clear,
        isDay: true,
      );

      final genreIds = RecommendationEngine.buildGenreIds(answers, weather);

      expect(genreIds.first, GenrePreference.documentary.tmdbGenreId);
    });

    test('family company excludes horror and thriller even if scored highest', () {
      const answers = QuestionnaireAnswers(
        mood: Mood.stressed,
        genrePreference: GenrePreference.horror,
        company: Company.family,
      );
      const weather = WeatherInfo(
        temperatureC: 5,
        condition: WeatherCondition.thunderstorm,
        isDay: false,
      );

      final genreIds = RecommendationEngine.buildGenreIds(answers, weather);

      expect(genreIds.contains(27), isFalse); // horror
      expect(genreIds.contains(53), isFalse); // thriller
    });
  });
}
