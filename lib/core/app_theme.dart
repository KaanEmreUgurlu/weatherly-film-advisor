import 'package:flutter/material.dart';

const _seed = Color(0xFF4F5BD5);

/// Hava durumu ve giriş panelinin arka planı.
const panelDecoration = BoxDecoration(
  borderRadius: BorderRadius.all(Radius.circular(24)),
  gradient: LinearGradient(colors: [Color(0xFF3B46A8), Color(0xFF6A4FB3)]),
);

/// Açık veya koyu temayı tek ana renkten üretir.
ThemeData buildTheme(Brightness brightness) => ThemeData(
  colorScheme: ColorScheme.fromSeed(seedColor: _seed, brightness: brightness),
  inputDecorationTheme: const InputDecorationTheme(
    filled: true,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(14)),
    ),
  ),
);
