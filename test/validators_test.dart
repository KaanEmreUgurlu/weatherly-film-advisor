import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/core/utils/validators.dart';

void main() {
  test('name', () {
    expect(Validators.name('  '), isNotNull);
    expect(Validators.name('A'), isNotNull);
    expect(Validators.name('Ada'), isNull);
  });

  test('email', () {
    for (final bad in ['', 'ada', 'ada@', 'ada@site', 'a b@site.com']) {
      expect(Validators.email(bad), isNotNull, reason: bad);
    }
    expect(Validators.email(' ada@example.com '), isNull);
  });

  test('new password needs length, a letter and a digit', () {
    for (final bad in ['', 'kisa1', 'sadeceharf', '1234567890']) {
      expect(Validators.newPassword(bad), isNotNull, reason: bad);
    }
    expect(Validators.newPassword('şifreğü12'), isNull);
  });

  test('password repeat must match', () {
    expect(Validators.passwordRepeat('', 'abc'), isNotNull);
    expect(Validators.passwordRepeat('abd', 'abc'), isNotNull);
    expect(Validators.passwordRepeat('abc', 'abc'), isNull);
  });

  test('rating and note limits', () {
    expect(Validators.rating(null), isNotNull);
    expect(Validators.rating(0), isNotNull);
    expect(Validators.rating(11), isNotNull);
    expect(Validators.rating(10), isNull);
    expect(Validators.note('a' * 500), isNull);
    expect(Validators.note('a' * 501), isNotNull);
  });
}
