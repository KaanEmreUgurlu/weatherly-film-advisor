import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weatherly_film_advisor/app.dart';
import 'package:weatherly_film_advisor/services/location_service.dart';
import 'package:weatherly_film_advisor/services/tmdb_service.dart';
import 'package:weatherly_film_advisor/services/weather_service.dart';

import 'fakes.dart';

class _DeniedLocation extends LocationService {
  @override
  Future<Position> getCurrentPosition() async =>
      throw const LocationServiceException('Konum izni reddedildi.');
}

Widget _app() => WeatherlyFilmAdvisorApp(
      locationService: _DeniedLocation(),
      tmdbService: TmdbService(apiKey: ''),
      weatherService: WeatherService(
        client: MockClient(
            (request) async => request.url.host.startsWith('geocoding')
                ? jsonResponse({
                    'results': [
                      {'name': 'İzmir', 'latitude': 38.4, 'longitude': 27.1}
                    ]
                  })
                : jsonResponse({
                    'current': {
                      'temperature_2m': 9.0,
                      'weather_code': 61,
                      'is_day': 1,
                    }
                  })),
      ),
    );

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _flow(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});

  await tester.pumpWidget(_app());
  await tester.pumpAndSettle();

  // Konum reddedilince şehir seçilebilmeli.
  await _tap(tester, find.text('Şehir seç'));
  await tester.enterText(find.byType(TextField), 'izm');
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
  await _tap(tester, find.text('İzmir'));

  await _tap(tester, find.text('Mutlu'));
  await _tap(tester, find.text('Komedi'));
  await _tap(tester, find.text('Yalnız'));

  // Bir filmi aç, favorilere ekle, geri dön.
  await _tap(tester, find.text('Yağmurdan Sonra'));
  await _tap(tester, find.text('Favori'));
  await tester.pageBack();
  await tester.pumpAndSettle();

  // Baştan başlayınca ilk soru gelmeli.
  await _tap(tester, find.byTooltip('Baştan başla'));
  expect(find.text('Bugün nasıl hissediyorsun?'), findsOneWidget);

  // Film favorilerde ve geçmişte görünmeli.
  await _tap(tester, find.text('Listelerim'));
  expect(find.text('Yağmurdan Sonra'), findsOneWidget);
  await _tap(tester, find.text('Geçmiş'));
  expect(find.text('Yağmurdan Sonra'), findsOneWidget);
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets('full flow on a phone-sized screen',
      (tester) => _flow(tester, const Size(360, 740)));

  testWidgets('full flow on a wide desktop screen',
      (tester) => _flow(tester, const Size(1600, 800)));
}
