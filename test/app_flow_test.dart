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

Widget _app(FakeAuthService auth) => WeatherlyFilmAdvisorApp(
  authService: auth,
  libraryService: FakeLibraryService(() => auth.currentUser?.id),
  reviewService: FakeReviewService(() => auth.currentUser?.id),
  locationService: _DeniedLocation(),
  tmdbService: TmdbService(
    accessToken: () => auth.accessToken,
    client: MockClient(
      (request) async => request.url.path.endsWith('/discover/movie')
          ? jsonResponse({
              'results': [movieJson(1), movieJson(2)],
              'total_pages': 1,
            })
          : jsonResponse(movieJson(1)),
    ),
  ),
  weatherService: WeatherService(
    client: MockClient(
      (request) async => request.url.host.startsWith('geocoding')
          ? jsonResponse({
              'results': [
                {'name': 'İzmir', 'latitude': 38.4, 'longitude': 27.1},
              ],
            })
          : jsonResponse({
              'current': {
                'temperature_2m': 9.0,
                'weather_code': 61,
                'is_day': 1,
              },
            }),
    ),
  ),
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Future<void> _start(
  WidgetTester tester,
  FakeAuthService auth, [
  Size size = const Size(360, 740),
]) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(_app(auth));
  await tester.pumpAndSettle();
}

Future<void> _register(WidgetTester tester, String email) async {
  await _tap(tester, find.text('Hesabın yok mu? Kayıt ol'));
  await tester.enterText(_field('Ad'), 'Ada');
  await tester.enterText(_field('E-posta'), email);
  await tester.enterText(_field('Şifre'), 'deneme123');
  await tester.enterText(_field('Şifre tekrarı'), 'deneme123');
  await _tap(tester, find.widgetWithText(FilledButton, 'Kayıt ol'));
}

Future<void> _signOut(WidgetTester tester) async {
  await _tap(tester, find.text('Profil'));
  await _tap(tester, find.widgetWithText(OutlinedButton, 'Çıkış yap'));
  await _tap(tester, find.widgetWithText(FilledButton, 'Çıkış yap'));
}

Future<void> _flow(WidgetTester tester, Size size) async {
  await _start(tester, FakeAuthService(), size);
  await _register(tester, 'ada@example.com');

  // Konum reddedilince şehir seçilebilmeli.
  await _tap(tester, find.text('Şehir seç'));
  await tester.enterText(find.byType(TextField), 'izm');
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pumpAndSettle();
  await _tap(tester, find.text('İzmir'));

  await _tap(tester, find.text('Mutlu'));
  await _tap(tester, find.text('Komedi'));
  await _tap(tester, find.text('Yalnız'));

  // Bir filmi aç, favorilere ekle.
  await _tap(tester, find.text('Film 1'));
  await _tap(tester, find.text('Favori'));

  // Puan seçmeden kaydedilemez; seçince kaydolur ve düzenlenebilir.
  await _tap(tester, find.text('Puanla ve not ekle'));
  await _tap(tester, find.text('Kaydet'));
  expect(find.text('Bir puan seç.'), findsOneWidget);
  await _tap(tester, find.widgetWithText(ChoiceChip, '7'));
  expect(find.text('Bir puan seç.'), findsNothing);
  await tester.enterText(find.byType(TextFormField), 'Güzeldi');
  await _tap(tester, find.text('Kaydet'));
  expect(find.text('Puanın: 7/10'), findsOneWidget);
  await _tap(tester, find.text('Puanın: 7/10'));
  await _tap(tester, find.widgetWithText(ChoiceChip, '9'));
  await _tap(tester, find.text('Güncelle'));
  expect(find.text('Puanın: 9/10'), findsOneWidget);
  await tester.pageBack();
  await tester.pumpAndSettle();

  // Baştan başlayınca ilk soru gelmeli.
  await _tap(tester, find.byTooltip('Baştan başla'));
  expect(find.text('Bugün nasıl hissediyorsun?'), findsOneWidget);

  // Film favorilerde, puanlananlarda ve geçmişte görünmeli.
  await _tap(tester, find.text('Listelerim'));
  expect(find.text('Film 1'), findsOneWidget);
  await _tap(tester, find.text('Puanladıklarım'));
  expect(find.textContaining('Güzeldi'), findsOneWidget);
  await _tap(tester, find.text('Geçmiş'));
  expect(find.text('Film 1'), findsOneWidget);

  // Başka bir hesap bu filmi görmemeli.
  await _signOut(tester);
  expect(find.text('Giriş yap'), findsOneWidget);
  await _register(tester, 'baska@example.com');
  await _tap(tester, find.text('Listelerim'));
  expect(find.text('Henüz favori filmin yok.'), findsOneWidget);

  // İlk hesaba dönünce veriler yerinde olmalı.
  await _signOut(tester);
  await tester.enterText(_field('E-posta'), 'ada@example.com');
  await tester.enterText(_field('Şifre'), 'deneme123');
  await _tap(tester, find.widgetWithText(FilledButton, 'Giriş yap'));
  await _tap(tester, find.text('Listelerim'));
  expect(find.text('Film 1'), findsOneWidget);
  expect(tester.takeException(), isNull);
}

void main() {
  testWidgets(
    'full flow on a phone-sized screen',
    (tester) => _flow(tester, const Size(360, 740)),
  );

  testWidgets(
    'full flow on a wide desktop screen',
    (tester) => _flow(tester, const Size(1600, 800)),
  );

  testWidgets('invalid sign-up shows an error under each field', (
    tester,
  ) async {
    final auth = FakeAuthService();
    await _start(tester, auth);
    await _tap(tester, find.text('Hesabın yok mu? Kayıt ol'));
    await tester.enterText(_field('E-posta'), 'ada@');
    await tester.enterText(_field('Şifre'), 'kisa');
    await tester.enterText(_field('Şifre tekrarı'), 'baska');
    await _tap(tester, find.widgetWithText(FilledButton, 'Kayıt ol'));
    expect(find.text('Adını yaz.'), findsOneWidget);
    expect(find.text('Geçerli bir e-posta adresi yaz.'), findsOneWidget);
    expect(find.text('Şifre en az 8 karakter olmalı.'), findsOneWidget);
    expect(find.text('Şifreler aynı değil.'), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets('a wrong password is explained on the sign-in screen', (
    tester,
  ) async {
    await _start(tester, FakeAuthService());
    await tester.enterText(_field('E-posta'), 'ada@example.com');
    await tester.enterText(_field('Şifre'), 'yanlis123');
    await _tap(tester, find.widgetWithText(FilledButton, 'Giriş yap'));
    expect(find.text('E-posta veya şifre hatalı.'), findsOneWidget);
  });
}
