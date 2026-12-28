import 'package:http/http.dart' as http;

import '../core/get_json.dart';
import '../models/city.dart';
import '../models/weather_info.dart';

/// Hava durumunu ve şehirleri Open-Meteo'dan getirir (anahtar gerekmez).
class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<WeatherInfo> fetchWeather(City city) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '${city.latitude}',
      'longitude': '${city.longitude}',
      'current': 'temperature_2m,weather_code',
    });
    return WeatherInfo.fromJson(await getJson(_client, uri));
  }

  Future<List<City>> searchCities(String name) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': name,
      'language': 'tr',
    });
    final json = await getJson(_client, uri);
    return ((json['results'] as List<dynamic>?) ?? [])
        .map((e) => City.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
