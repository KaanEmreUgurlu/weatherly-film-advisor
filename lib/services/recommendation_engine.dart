import '../models/questionnaire_answers.dart';
import '../models/weather_info.dart';

/// TMDB genre id sabitleri (kullanılanlar).
class _Genre {
  static const action = 28;
  static const adventure = 12;
  static const animation = 16;
  static const comedy = 35;
  static const drama = 18;
  static const family = 10751;
  static const horror = 27;
  static const mystery = 9648;
  static const romance = 10749;
  static const thriller = 53;
}

/// TMDB araması için gereken tür bilgisi.
class RecommendationQuery {
  /// Her sonuçta bulunması gereken tür.
  final int requiredGenreId;

  /// Sonuçlarda hiç bulunmaması gereken türler.
  final Set<int> excludedGenreIds;

  /// Hava, ruh hali ve eşlik durumuna göre sıralamada öne çıkaran ağırlıklar.
  final Map<int, int> boostWeights;

  /// Seçilen tür aile için uygun olmadığından değiştirildiyse true.
  final bool genreReplaced;

  const RecommendationQuery({
    required this.requiredGenreId,
    required this.excludedGenreIds,
    required this.boostWeights,
    required this.genreReplaced,
  });

  int scoreOf(List<int> genreIds) =>
      genreIds.fold(0, (sum, id) => sum + (boostWeights[id] ?? 0));
}

/// Hava durumu, ruh hali, tür tercihi ve eşlik durumunu birleştirir.
class RecommendationEngine {
  static const _weatherGenres = {
    WeatherCondition.clear: [_Genre.adventure, _Genre.comedy],
    WeatherCondition.cloudy: [_Genre.mystery, _Genre.drama],
    WeatherCondition.fog: [_Genre.mystery, _Genre.thriller],
    WeatherCondition.rain: [_Genre.drama, _Genre.romance],
    WeatherCondition.snow: [_Genre.family, _Genre.animation],
    WeatherCondition.thunderstorm: [_Genre.horror, _Genre.thriller],
  };

  static const _moodGenres = {
    Mood.happy: [_Genre.comedy, _Genre.adventure],
    Mood.sad: [_Genre.drama, _Genre.romance],
    Mood.calm: [_Genre.drama, _Genre.family],
    Mood.energetic: [_Genre.action, _Genre.adventure],
    Mood.stressed: [_Genre.comedy, _Genre.animation],
  };

  static const _companyGenres = {
    Company.alone: <int>[],
    Company.partner: [_Genre.romance],
    Company.family: [_Genre.family, _Genre.animation],
    Company.friends: [_Genre.comedy, _Genre.action],
  };

  /// Aile ile izlerken önerilmesi uygun olmayan türler.
  static const _familyUnsuitable = {_Genre.horror, _Genre.thriller};

  static RecommendationQuery buildQuery(
    QuestionnaireAnswers answers,
    WeatherInfo weather,
  ) {
    final excluded = answers.company == Company.family
        ? _familyUnsuitable
        : const <int>{};
    final replaced = excluded.contains(answers.genrePreference.tmdbGenreId);
    final required = replaced
        ? _Genre.family
        : answers.genrePreference.tmdbGenreId;

    final weights = <int, int>{};
    void add(List<int>? ids, int weight) {
      for (final id in ids ?? const <int>[]) {
        if (id == required || excluded.contains(id)) continue;
        weights[id] = (weights[id] ?? 0) + weight;
      }
    }

    add(_moodGenres[answers.mood], 2);
    add(_weatherGenres[weather.condition], 1);
    add(_companyGenres[answers.company], 1);

    return RecommendationQuery(
      requiredGenreId: required,
      excludedGenreIds: excluded,
      boostWeights: weights,
      genreReplaced: replaced,
    );
  }
}
