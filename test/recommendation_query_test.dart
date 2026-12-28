import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/models/answers.dart';
import 'package:weatherly_film_advisor/models/genre.dart';
import 'package:weatherly_film_advisor/models/weather_info.dart';
import 'package:weatherly_film_advisor/services/recommendation_query.dart';

import 'fakes.dart';

RecommendationQuery _query(GenreChoice genre, Company company) =>
    RecommendationQuery(
      mood: Mood.sad,
      genre: genre,
      company: company,
      weather: WeatherCondition.rain,
    );

void main() {
  test('chosen genre is always required', () {
    final query = _query(GenreChoice.documentary, Company.alone);
    expect(query.requiredGenre, Genre.documentary);
    expect(query.excludedGenres, isEmpty);
  });

  test('films matching mood and weather come first', () {
    final query = _query(GenreChoice.comedy, Company.alone);
    final drama = movie(2, genres: [Genre.comedy, Genre.drama]);
    expect(query.scoreOf(drama), 3);
    expect(query.rank([movie(1), drama]).map((m) => m.id), [2, 1]);
  });

  test('family excludes horror unless it was chosen', () {
    expect(_query(GenreChoice.comedy, Company.family).excludedGenres, [
      Genre.horror,
      Genre.thriller,
    ]);
    expect(_query(GenreChoice.horror, Company.family).excludedGenres, isEmpty);
  });
}
