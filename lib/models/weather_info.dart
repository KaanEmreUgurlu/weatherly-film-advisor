import 'genre.dart';

/// Hava durumları ve her birinde öne çıkarılan film türleri.
enum WeatherCondition {
  clear('Açık', '☀️', [Genre.adventure, Genre.comedy]),
  cloudy('Bulutlu', '☁️', [Genre.mystery, Genre.drama]),
  fog('Sisli', '🌫️', [Genre.mystery, Genre.thriller]),
  rain('Yağmurlu', '🌧️', [Genre.drama, Genre.romance]),
  snow('Karlı', '❄️', [Genre.family, Genre.animation]),
  storm('Fırtınalı', '⛈️', [Genre.horror, Genre.thriller]);

  final String label;
  final String emoji;
  final List<int> genres;

  const WeatherCondition(this.label, this.emoji, this.genres);

  /// Open-Meteo'nun hava kodunu (WMO) kategoriye çevirir.
  static WeatherCondition fromCode(int code) => switch (code) {
    0 || 1 => clear,
    45 || 48 => fog,
    >= 51 && <= 67 || >= 80 && <= 82 => rain,
    >= 71 && <= 77 || 85 || 86 => snow,
    >= 95 => storm,
    _ => cloudy,
  };
}

class WeatherInfo {
  final double temperature;
  final WeatherCondition condition;

  const WeatherInfo({required this.temperature, required this.condition});

  factory WeatherInfo.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return WeatherInfo(
      temperature: (current['temperature_2m'] as num).toDouble(),
      condition: WeatherCondition.fromCode(current['weather_code'] as int),
    );
  }
}
