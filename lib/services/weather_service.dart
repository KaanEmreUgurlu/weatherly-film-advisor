import 'dart:convert';

import 'package:http/http.dart' as http;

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
  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';

  Future<WeatherInfo> fetchCurrentWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(_baseUrl).replace(queryParameters: {
      'latitude': latitude.toStringAsFixed(4),
      'longitude': longitude.toStringAsFixed(4),
      'current': 'temperature_2m,weather_code,is_day',
      'timezone': 'auto',
    });

    final http.Response response;
    try {
      response = await http.get(uri).timeout(const Duration(seconds: 15));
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

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return WeatherInfo.fromOpenMeteoJson(json);
  }
}
