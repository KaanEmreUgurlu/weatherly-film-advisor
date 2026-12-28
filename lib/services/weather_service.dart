import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import '../models/weather_info.dart';

class WeatherServiceException implements Exception {
  final String message;
  const WeatherServiceException(this.message);

  @override
  String toString() => message;
}

/// Open-Meteo, API anahtarı gerektirmeyen ücretsiz bir hava durumu servisidir.
/// https://open-meteo.com/en/docs
class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<WeatherInfo> fetchCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    final json = await _get(
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': latitude.toStringAsFixed(4),
        'longitude': longitude.toStringAsFixed(4),
        'current': 'temperature_2m,weather_code,is_day',
        'timezone': 'auto',
      }),
    );
    return WeatherInfo.fromOpenMeteoJson(json);
  }

  Future<List<City>> searchCities(String name) async {
    final json = await _get(
      Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': name,
        'count': '8',
        'language': 'tr',
      }),
    );
    return ((json['results'] as List<dynamic>?) ?? [])
        .map((e) => City.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw const WeatherServiceException(
        'Hava durumu bilgisi alınamadı. İnternet bağlantını kontrol et.',
      );
    }

    if (response.statusCode != 200) {
      throw WeatherServiceException(
        'Hava durumu servisi hata döndürdü (${response.statusCode}).',
      );
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }
}
