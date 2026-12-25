/// Soru 1: "Bugün nasıl hissediyorsun?"
enum Mood { happy, sad, calm, energetic, stressed }

extension MoodX on Mood {
  String get label {
    switch (this) {
      case Mood.happy:
        return 'Mutlu';
      case Mood.sad:
        return 'Hüzünlü';
      case Mood.calm:
        return 'Sakin';
      case Mood.energetic:
        return 'Enerjik';
      case Mood.stressed:
        return 'Stresli / Gergin';
    }
  }

  String get emoji {
    switch (this) {
      case Mood.happy:
        return '😄';
      case Mood.sad:
        return '😢';
      case Mood.calm:
        return '😌';
      case Mood.energetic:
        return '⚡';
      case Mood.stressed:
        return '😩';
    }
  }
}

/// Soru 2: "Ne tür bir film izlemek istersin?"
/// Değerler doğrudan TMDB genre id'lerine karşılık gelir.
enum GenrePreference {
  action(28, 'Aksiyon', '💥'),
  comedy(35, 'Komedi', '😂'),
  drama(18, 'Dram', '🎭'),
  horror(27, 'Korku', '👻'),
  romance(10749, 'Romantik', '💕'),
  sciFi(878, 'Bilim Kurgu', '🚀'),
  animation(16, 'Animasyon', '🎨'),
  documentary(99, 'Belgesel', '🌍'),
  thriller(53, 'Gerilim', '🔪'),
  fantasy(14, 'Fantastik', '🐉');

  final int tmdbGenreId;
  final String label;
  final String emoji;

  const GenrePreference(this.tmdbGenreId, this.label, this.emoji);
}

/// Soru 3 (opsiyonel): "Kimlerle izleyeceksin?"
enum Company { alone, partner, family, friends }

extension CompanyX on Company {
  String get label {
    switch (this) {
      case Company.alone:
        return 'Yalnız';
      case Company.partner:
        return 'Sevgilimle';
      case Company.family:
        return 'Ailemle';
      case Company.friends:
        return 'Arkadaşlarımla';
    }
  }

  String get emoji {
    switch (this) {
      case Company.alone:
        return '🧑';
      case Company.partner:
        return '💑';
      case Company.family:
        return '👨‍👩‍👧‍👦';
      case Company.friends:
        return '🧑‍🤝‍🧑';
    }
  }
}

/// Kullanıcının 3 soruya verdiği cevapları tutar.
class QuestionnaireAnswers {
  final Mood mood;
  final GenrePreference genrePreference;
  final Company company;

  const QuestionnaireAnswers({
    required this.mood,
    required this.genrePreference,
    required this.company,
  });
}
