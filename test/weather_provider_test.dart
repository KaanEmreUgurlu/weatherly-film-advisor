import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weatherly_film_advisor/models/city.dart';
import 'package:weatherly_film_advisor/models/weather_info.dart';
import 'package:weatherly_film_advisor/providers/weather_provider.dart';
import 'package:weatherly_film_advisor/services/weather_service.dart';

import 'fakes.dart';

http.Response _weather(double temperature) => jsonResponse({
  'current': {'temperature_2m': temperature, 'weather_code': 61},
});

void main() {
  test('weather of the chosen city is loaded', () async {
    final provider = WeatherProvider(
      WeatherService(
        client: MockClient((request) async {
          expect(request.url.queryParameters['latitude'], '38.4');
          return _weather(9);
        }),
      ),
    );
    await provider.selectCity(const City('İzmir', '', 38.4, 27.1));
    expect(provider.weather?.temperature, 9);
    expect(provider.weather?.condition, WeatherCondition.rain);
  });

  test('a late answer for the previous city is ignored', () async {
    final first = Completer<http.Response>();
    final provider = WeatherProvider(
      WeatherService(
        client: MockClient(
          (request) => request.url.queryParameters['latitude'] == '39.92'
              ? first.future
              : Future.value(_weather(20)),
        ),
      ),
    );
    final late = provider.load();
    await provider.selectCity(const City('İzmir', '', 38.4, 27.1));
    first.complete(_weather(1));
    await late;
    expect(provider.weather?.temperature, 20);
  });

  test('a failed request shows an error', () async {
    final provider = WeatherProvider(
      WeatherService(client: MockClient((_) async => http.Response('', 500))),
    );
    await provider.load();
    expect(provider.weather, isNull);
    expect(provider.error, isNotNull);
  });

  test('weather codes map to conditions', () {
    const expected = {
      0: WeatherCondition.clear,
      3: WeatherCondition.cloudy,
      45: WeatherCondition.fog,
      82: WeatherCondition.rain,
      75: WeatherCondition.snow,
      95: WeatherCondition.storm,
    };
    expected.forEach(
      (code, condition) => expect(WeatherCondition.fromCode(code), condition),
    );
  });
}
