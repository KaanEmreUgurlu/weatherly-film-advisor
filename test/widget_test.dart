import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:weatherly_film_advisor/app.dart';

void main() {
  testWidgets('Home screen renders app title and weather card',
      (WidgetTester tester) async {
    await tester.pumpWidget(const WeatherlyFilmAdvisorApp());
    await tester.pump();

    expect(find.text('Weatherly Film Advisor'), findsOneWidget);
    expect(find.byType(Card), findsOneWidget);
  });
}
