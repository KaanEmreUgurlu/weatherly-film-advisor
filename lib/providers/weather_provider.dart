import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';
import '../models/weather_info.dart';
import '../services/location_service.dart';
import '../services/weather_service.dart';

enum WeatherStatus { idle, loading, loaded, error }

class WeatherProvider extends ChangeNotifier {
  static const _cityKey = 'weather.city';

  final LocationService _locationService;
  final WeatherService _weatherService;

  WeatherProvider({
    required LocationService locationService,
    required WeatherService weatherService,
  })  : _locationService = locationService,
        _weatherService = weatherService;

  WeatherStatus status = WeatherStatus.idle;
  WeatherInfo? weather;
  String? errorMessage;

  /// Elle seçilen şehir; null ise cihaz konumu kullanılır.
  City? city;

  String get locationName => city?.name ?? 'Bulunduğun konum';

  /// Sonradan başlayan bir istek, öncekinin sonucunu geçersiz kılar.
  int _request = 0;

  /// Kayıtlı şehir varsa onu, yoksa cihaz konumunu kullanır.
  Future<void> loadWeather() async {
    final request = ++_request;
    _setLoading();
    if (city == null) {
      final saved = await _readCity();
      if (request != _request) return;
      city = saved;
    }
    await _fetch(request);
  }

  Future<void> selectCity(City value) async {
    final request = ++_request;
    city = value;
    _setLoading();
    await _saveCity(value);
    await _fetch(request);
  }

  Future<void> useDeviceLocation() async {
    final request = ++_request;
    city = null;
    _setLoading();
    await _saveCity(null);
    await _fetch(request);
  }

  Future<List<City>> searchCities(String name) =>
      _weatherService.searchCities(name);

  void _setLoading() {
    status = WeatherStatus.loading;
    errorMessage = null;
    notifyListeners();
  }

  /// Kayıt başarısız olsa da hava durumu yüklenmeye devam eder.
  Future<void> _saveCity(City? value) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      if (value == null) {
        await preferences.remove(_cityKey);
      } else {
        await preferences.setString(_cityKey, jsonEncode(value.toJson()));
      }
    } catch (e) {
      debugPrint('Şehir kaydedilemedi: $e');
    }
  }

  Future<City?> _readCity() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(_cityKey);
      if (raw == null) return null;
      return City.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> _fetch(int request) async {
    if (request != _request) return;
    try {
      final selected = city;
      final double latitude;
      final double longitude;
      if (selected != null) {
        latitude = selected.latitude;
        longitude = selected.longitude;
      } else {
        final position = await _locationService.getCurrentPosition();
        latitude = position.latitude;
        longitude = position.longitude;
      }
      final result = await _weatherService.fetchCurrentWeather(
        latitude: latitude,
        longitude: longitude,
      );
      if (request != _request) return;
      weather = result;
      status = WeatherStatus.loaded;
    } catch (e) {
      if (request != _request) return;
      errorMessage = e.toString();
      status = WeatherStatus.error;
    }
    notifyListeners();
  }
}
