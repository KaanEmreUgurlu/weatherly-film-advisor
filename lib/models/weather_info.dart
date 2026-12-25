/// Basit hava durumu kategorileri. Open-Meteo'nun WMO weather code'undan türetilir.
enum WeatherCondition { clear, cloudy, fog, rain, snow, thunderstorm }

extension WeatherConditionX on WeatherCondition {
  String get label {
    switch (this) {
      case WeatherCondition.clear:
        return 'Açık';
      case WeatherCondition.cloudy:
        return 'Bulutlu';
      case WeatherCondition.fog:
        return 'Sisli';
      case WeatherCondition.rain:
        return 'Yağmurlu';
      case WeatherCondition.snow:
        return 'Karlı';
      case WeatherCondition.thunderstorm:
        return 'Fırtınalı';
    }
  }

  /// Konum bilgisi olmadan da anlaşılır olması için emoji kullanıyoruz.
  String get emoji {
    switch (this) {
      case WeatherCondition.clear:
        return '☀️';
      case WeatherCondition.cloudy:
        return '☁️';
      case WeatherCondition.fog:
        return '🌫️';
      case WeatherCondition.rain:
        return '🌧️';
      case WeatherCondition.snow:
        return '❄️';
      case WeatherCondition.thunderstorm:
        return '⛈️';
    }
  }

  /// WMO weather interpretation code -> WeatherCondition.
  /// https://open-meteo.com/en/docs adresindeki tabloya göre.
  static WeatherCondition fromWmoCode(int code) {
    if (code == 0 || code == 1) return WeatherCondition.clear;
    if (code == 2 || code == 3) return WeatherCondition.cloudy;
    if (code >= 45 && code <= 48) return WeatherCondition.fog;
    if (code >= 51 && code <= 67) return WeatherCondition.rain;
    if (code >= 80 && code <= 82) return WeatherCondition.rain;
    if (code >= 71 && code <= 77) return WeatherCondition.snow;
    if (code == 85 || code == 86) return WeatherCondition.snow;
    if (code >= 95 && code <= 99) return WeatherCondition.thunderstorm;
    return WeatherCondition.cloudy;
  }
}

class WeatherInfo {
  final double temperatureC;
  final WeatherCondition condition;
  final bool isDay;

  const WeatherInfo({
    required this.temperatureC,
    required this.condition,
    required this.isDay,
  });

  factory WeatherInfo.fromOpenMeteoJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    final code = (current['weather_code'] as num).toInt();
    return WeatherInfo(
      temperatureC: (current['temperature_2m'] as num).toDouble(),
      condition: WeatherConditionX.fromWmoCode(code),
      isDay: (current['is_day'] as num).toInt() == 1,
    );
  }
}
