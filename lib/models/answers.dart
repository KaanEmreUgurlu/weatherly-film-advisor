import 'genre.dart';

/// Bir sorunun seçeneği: ekrandaki yazısı ve ilgili film türleri.
abstract interface class AnswerOption {
  String get label;
  String get emoji;
  List<int> get genres;
}

/// Soru 1: "Bugün nasıl hissediyorsun?"
enum Mood implements AnswerOption {
  happy('Mutlu', '😄', [Genre.comedy, Genre.adventure]),
  sad('Hüzünlü', '😢', [Genre.drama, Genre.romance]),
  calm('Sakin', '😌', [Genre.drama, Genre.family]),
  energetic('Enerjik', '⚡', [Genre.action, Genre.adventure]),
  stressed('Stresli', '😩', [Genre.comedy, Genre.animation]);

  @override
  final String label;
  @override
  final String emoji;
  @override
  final List<int> genres;

  const Mood(this.label, this.emoji, this.genres);
}

/// Soru 2: "Ne tür bir film izlemek istersin?"
enum GenreChoice implements AnswerOption {
  action('Aksiyon', '💥', [Genre.action]),
  comedy('Komedi', '😂', [Genre.comedy]),
  drama('Dram', '🎭', [Genre.drama]),
  horror('Korku', '👻', [Genre.horror]),
  romance('Romantik', '💕', [Genre.romance]),
  sciFi('Bilim Kurgu', '🚀', [Genre.sciFi]),
  animation('Animasyon', '🎨', [Genre.animation]),
  documentary('Belgesel', '🌍', [Genre.documentary]);

  @override
  final String label;
  @override
  final String emoji;
  @override
  final List<int> genres;

  const GenreChoice(this.label, this.emoji, this.genres);
}

/// Soru 3: "Kimlerle izleyeceksin?"
enum Company implements AnswerOption {
  alone('Yalnız', '🧑', []),
  partner('Sevgilimle', '💑', [Genre.romance]),
  family('Ailemle', '👪', [Genre.family, Genre.animation]),
  friends('Arkadaşlarımla', '🎉', [Genre.comedy, Genre.action]);

  @override
  final String label;
  @override
  final String emoji;
  @override
  final List<int> genres;

  const Company(this.label, this.emoji, this.genres);
}
