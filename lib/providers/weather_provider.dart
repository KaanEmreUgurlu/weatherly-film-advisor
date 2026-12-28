import 'package:flutter/foundation.dart';

import '../models/city.dart';
import '../models/weather_info.dart';
import '../services/weather_service.dart';

/// Seçili şehir ve hava durumu. `weather` ve `error` null ise yükleniyordur.
class WeatherProvider extends ChangeNotifier {
  final WeatherService _service;

  City city = const City('Ankara', 'Türkiye', 39.92, 32.85);
  WeatherInfo? weather;
  String? error;

  WeatherProvider(this._service);

  Future<void> selectCity(City value) {
    city = value;
    return load();
  }

  Future<void> load() async {
    final requested = city;
    weather = null;
    error = null;
    notifyListeners();
    try {
      final result = await _service.fetchWeather(requested);
      // Beklerken başka şehir seçildiyse bu sonuç artık geçersizdir.
      if (requested != city) return;
      weather = result;
    } catch (e) {
      if (requested != city) return;
      error = '$e';
    }
    notifyListeners();
  }

  Future<List<City>> searchCities(String name) => _service.searchCities(name);
}
