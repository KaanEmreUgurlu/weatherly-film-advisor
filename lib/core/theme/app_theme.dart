import 'package:flutter/material.dart';

import '../../models/weather_info.dart';

class AppTheme {
  AppTheme._();

  static const _seed = Color(0xFF4F5BD5);

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    return base.copyWith(
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        scrolledUnderElevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerHigh,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
      textTheme: base.textTheme.copyWith(
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  /// Hava durumuna ve gündüz/geceye göre üst panel renkleri.
  /// Üzerine beyaz yazı yazıldığı için koyu tonlar kullanılır.
  static List<Color> weatherGradient(WeatherCondition? condition, bool isDay) {
    if (condition == null) {
      return const [Color(0xFF3B46A8), Color(0xFF6A4FB3)];
    }
    if (!isDay) {
      return switch (condition) {
        WeatherCondition.clear => const [Color(0xFF0F1B4C), Color(0xFF3A2E6E)],
        WeatherCondition.thunderstorm => const [
          Color(0xFF17122B),
          Color(0xFF3C2A55),
        ],
        _ => const [Color(0xFF151C2E), Color(0xFF34415C)],
      };
    }
    return switch (condition) {
      WeatherCondition.clear => const [Color(0xFF1565C0), Color(0xFFB45309)],
      WeatherCondition.cloudy => const [Color(0xFF455A74), Color(0xFF6D7F99)],
      WeatherCondition.fog => const [Color(0xFF55636B), Color(0xFF7D8A90)],
      WeatherCondition.rain => const [Color(0xFF1E3A5F), Color(0xFF3F6C8C)],
      WeatherCondition.snow => const [Color(0xFF3C6E91), Color(0xFF6C8FB0)],
      WeatherCondition.thunderstorm => const [
        Color(0xFF2B2350),
        Color(0xFF575081),
      ],
    };
  }
}
