import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/providers/auth_provider.dart';

import 'fakes.dart';

void main() {
  test('sign up opens a session and sign out closes it', () async {
    final auth = AuthProvider(FakeAuthService());
    await auth.signUp(' Ada ', ' ada@example.com ', 'deneme123');
    expect(auth.user?.name, 'Ada');
    expect(auth.user?.id, 'id-ada@example.com');
    await auth.signOut();
    expect(auth.user, isNull);
  });

  test('wrong password shows an error and stays signed out', () async {
    final auth = AuthProvider(FakeAuthService());
    await auth.signIn('ada@example.com', 'yanlis');
    expect(auth.error, 'E-posta veya şifre hatalı.');
    expect(auth.busy, isFalse);
    expect(auth.user, isNull);
  });

  test('an existing session is restored at start', () async {
    final service = FakeAuthService();
    await service.signUp('Ada', 'ada@example.com', 'deneme123');
    expect(AuthProvider(service).user, isNotNull);
  });
}
