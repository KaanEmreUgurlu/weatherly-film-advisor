import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:weatherly_film_advisor/models/city.dart';
import 'package:weatherly_film_advisor/providers/weather_provider.dart';
import 'package:weatherly_film_advisor/services/location_service.dart';
import 'package:weatherly_film_advisor/services/weather_service.dart';

import 'fakes.dart';

const _izmir =
    City(name: 'İzmir', region: 'Türkiye', latitude: 38.4, longitude: 27.1);

class _BrokenStore extends InMemorySharedPreferencesStore {
  _BrokenStore() : super.empty();

  @override
  Future<bool> setValue(String valueType, String key, Object value) =>
      throw Exception('depolama yok');
}

class _NeverLocation extends LocationService {
  final completer = Completer<Position>();
  int calls = 0;

  @override
  Future<Position> getCurrentPosition() {
    calls++;
    return completer.future;
  }
}

WeatherProvider _provider(LocationService location) => WeatherProvider(
      locationService: location,
      weatherService: WeatherService(
        client: MockClient((_) async => jsonResponse({
              'current': {
                'temperature_2m': 12.0,
                'weather_code': 61,
                'is_day': 1,
              }
            })),
      ),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a chosen city wins over a pending location request', () async {
    final location = _NeverLocation();
    final provider = _provider(location);
    final pending = provider.loadWeather();
    await pumpEventQueue();
    expect(location.calls, 1);
    await provider.selectCity(_izmir);
    location.completer.completeError(const LocationServiceException('geç'));
    await pending;
    expect(provider.status, WeatherStatus.loaded);
    expect(provider.locationName, 'İzmir');
  });

  test('the chosen city is remembered on the next start', () async {
    await _provider(_NeverLocation()).selectCity(_izmir);
    final location = _NeverLocation();
    final provider = _provider(location);
    await provider.loadWeather();
    expect(location.calls, 0);
    expect(provider.locationName, 'İzmir');
  });

  test('city search results are parsed', () async {
    final service = WeatherService(
      client: MockClient((_) async => jsonResponse({
            'results': [
              {
                'name': 'Ankara',
                'admin1': 'Ankara',
                'country': 'Türkiye',
                'latitude': 39.9,
                'longitude': 32.8,
              }
            ]
          })),
    );
    final cities = await service.searchCities('ank');
    expect(cities.single.name, 'Ankara');
    expect(cities.single.region, 'Ankara, Türkiye');
  });

  test('weather still loads when the city cannot be saved', () async {
    SharedPreferences.resetStatic();
    SharedPreferencesStorePlatform.instance = _BrokenStore();
    final provider = _provider(_NeverLocation());
    await provider.selectCity(_izmir);
    expect(provider.status, WeatherStatus.loaded);
  });
}
