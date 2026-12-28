import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:weatherly_film_advisor/app.dart';
import 'package:weatherly_film_advisor/services/tmdb_service.dart';
import 'package:weatherly_film_advisor/services/weather_service.dart';

import 'fakes.dart';

Widget _app(FakeAuthService auth) => WeatherlyApp(
  authService: auth,
  favoriteService: FakeFavoriteService(() => auth.currentUser?.id),
  reviewService: FakeReviewService(() => auth.currentUser?.id),
  tmdbService: TmdbService(
    accessToken: () => auth.accessToken,
    client: MockClient(
      (_) async => jsonResponse({
        'results': [movieJson(1), movieJson(2)],
      }),
    ),
  ),
  weatherService: WeatherService(
    client: MockClient(
      (request) async => jsonResponse(
        request.url.host.startsWith('geocoding')
            ? {
                'results': [
                  {'name': 'İzmir', 'latitude': 38.4, 'longitude': 27.1},
                ],
              }
            : {
                'current': {'temperature_2m': 9.0, 'weather_code': 61},
              },
      ),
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
  await tester.pumpWidget(_app(auth));
  await tester.pumpAndSettle();
}

Future<void> _register(WidgetTester tester, String email) async {
  await _tap(tester, find.text('Hesabın yok mu? Kayıt ol'));
  await tester.enterText(_field('Ad'), 'Ada');
  await tester.enterText(_field('E-posta'), email);
  await tester.enterText(_field('Şifre'), 'deneme123');
  await _tap(tester, find.widgetWithText(FilledButton, 'Kayıt ol'));
}

Future<void> _chooseRating(WidgetTester tester, int rating) async {
  await _tap(tester, find.byType(DropdownButtonFormField<int>));
  await _tap(tester, find.text('$rating / 10').last);
}

Future<void> _flow(WidgetTester tester, Size size) async {
  await _start(tester, FakeAuthService(), size);
  await _register(tester, 'ada@example.com');
  expect(find.text('Merhaba Ada'), findsOneWidget);

  // Şehir değiştir.
  await _tap(tester, find.text('Ankara (değiştir)'));
  await tester.enterText(find.byType(TextField), 'izm');
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
  await _tap(tester, find.text('İzmir'));
  expect(find.text('İzmir (değiştir)'), findsOneWidget);

  // Önceki soruya dönülebilmeli.
  await _tap(tester, find.textContaining('Hüzünlü'));
  await _tap(tester, find.text('Önceki soru'));
  await _tap(tester, find.textContaining('Mutlu'));
  await _tap(tester, find.textContaining('Komedi'));
  await _tap(tester, find.textContaining('Yalnız'));

  // Bir filmi aç, favorilere ekle.
  await _tap(tester, find.textContaining('Film 1'));
  await _tap(tester, find.byTooltip('Favoriye ekle'));

  // Puan seçmeden kaydedilemez; seçince kaydolur ve düzenlenebilir.
  await _tap(tester, find.text('Puanla ve not ekle'));
  await _tap(tester, find.text('Kaydet'));
  expect(find.text('Bir puan seç.'), findsOneWidget);
  await _chooseRating(tester, 7);
  expect(find.text('Bir puan seç.'), findsNothing);
  await tester.enterText(_field('Notun (isteğe bağlı)'), 'Güzeldi');
  await _tap(tester, find.text('Kaydet'));
  await _tap(tester, find.text('Puanın: 7/10'));
  await _chooseRating(tester, 9);
  await _tap(tester, find.text('Güncelle'));
  expect(find.text('Puanın: 9/10'), findsOneWidget);

  // Ana ekrana dönünce sorular baştan başlamalı.
  await tester.pageBack();
  await tester.pumpAndSettle();
  await tester.pageBack();
  await tester.pumpAndSettle();
  expect(find.text('Bugün nasıl hissediyorsun?'), findsOneWidget);

  // Film favorilerde ve puanlananlarda görünmeli.
  await _tap(tester, find.text('Listelerim'));
  expect(find.textContaining('Film 1'), findsOneWidget);
  await _tap(tester, find.text('Puanladıklarım'));
  expect(find.text('Güzeldi'), findsOneWidget);

  // Puan silinebilmeli.
  await _tap(tester, find.text('Film 1'));
  await _tap(tester, find.text('Puanın: 9/10'));
  await _tap(tester, find.text('Puanımı sil'));
  expect(find.text('Puanla ve not ekle'), findsOneWidget);
  await tester.pageBack();
  await tester.pumpAndSettle();

  // Başka bir hesap bu filmi görmemeli.
  await _tap(tester, find.text('Keşfet'));
  await _tap(tester, find.byTooltip('Çıkış yap'));
  await _register(tester, 'baska@example.com');
  await _tap(tester, find.text('Listelerim'));
  expect(find.text('Henüz favori filmin yok.'), findsOneWidget);

  // İlk hesaba dönünce veriler yerinde olmalı.
  await _tap(tester, find.text('Keşfet'));
  await _tap(tester, find.byTooltip('Çıkış yap'));
  await tester.enterText(_field('E-posta'), 'ada@example.com');
  await tester.enterText(_field('Şifre'), 'deneme123');
  await _tap(tester, find.widgetWithText(FilledButton, 'Giriş yap'));
  await _tap(tester, find.text('Listelerim'));
  expect(find.textContaining('Film 1'), findsOneWidget);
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
    await _tap(tester, find.widgetWithText(FilledButton, 'Kayıt ol'));
    expect(find.text('Ad en az 2 harf olmalı.'), findsOneWidget);
    expect(find.text('Geçerli bir e-posta adresi yaz.'), findsOneWidget);
    expect(find.text('Şifre en az 8 karakter olmalı.'), findsOneWidget);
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
