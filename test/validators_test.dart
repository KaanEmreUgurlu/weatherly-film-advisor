import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/core/validators.dart';

void main() {
  test('name', () {
    expect(Validators.name(' A '), isNotNull);
    expect(Validators.name('Ada'), isNull);
  });

  test('email', () {
    for (final bad in ['', 'ada', 'ada@', 'ada@site', 'a b@site.com']) {
      expect(Validators.email(bad), isNotNull, reason: bad);
    }
    expect(Validators.email(' ada@example.com '), isNull);
  });

  test('new password needs length and a digit', () {
    for (final bad in ['', 'kisa1', 'sadeceharf']) {
      expect(Validators.newPassword(bad), isNotNull, reason: bad);
    }
    expect(Validators.newPassword('şifreğü12'), isNull);
  });

  test('rating is required', () {
    expect(Validators.rating(null), isNotNull);
    expect(Validators.rating(10), isNull);
  });
}
