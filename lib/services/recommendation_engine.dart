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

/// Hava durumu, ruh hali, tür tercihi ve eşlik durumunu birleştirip
/// TMDB'de aranacak tür id listesini üreten basit bir puanlama motoru.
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

  /// En yüksek skorlu 3 tür id'sini döndürür (en fazla).
  static List<int> buildGenreIds(QuestionnaireAnswers answers, WeatherInfo weather) {
    final scores = <int, int>{};

    void add(int genreId, int weight) {
      scores[genreId] = (scores[genreId] ?? 0) + weight;
    }

    // Kullanıcının açıkça seçtiği tür en yüksek ağırlığa sahip.
    add(answers.genrePreference.tmdbGenreId, 3);

    for (final id in _moodGenres[answers.mood] ?? const []) {
      add(id, 2);
    }

    for (final id in _weatherGenres[weather.condition] ?? const []) {
      add(id, 1);
    }

    for (final id in _companyGenres[answers.company] ?? const []) {
      add(id, 1);
    }

    if (answers.company == Company.family) {
      for (final id in _familyUnsuitable) {
        scores.remove(id);
      }
    }

    final sortedIds = scores.keys.toList()
      ..sort((a, b) => (scores[b] ?? 0).compareTo(scores[a] ?? 0));

    return sortedIds.take(3).toList();
  }
}
