import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/providers/auth_provider.dart';
import 'package:weatherly_film_advisor/services/auth_service.dart';

import 'fakes.dart';

void main() {
  test('sign up opens a session and sign out closes it', () async {
    final auth = AuthProvider(FakeAuthService());
    await auth.signUp(
      name: ' Ada ',
      email: ' ada@example.com ',
      password: 'deneme123',
    );
    await pumpEventQueue();
    expect(auth.user?.name, 'Ada');
    expect(auth.user?.email, 'ada@example.com');

    await auth.signOut();
    await pumpEventQueue();
    expect(auth.isSignedIn, isFalse);
  });

  test('sign out closes the screen even without a notification', () async {
    final service = FakeAuthService()
      ..addAccount('Ada', 'ada@example.com', 'deneme123')
      ..silentSignOut = true;
    await service.signIn(email: 'ada@example.com', password: 'deneme123');
    final auth = AuthProvider(service);
    await auth.signOut();
    expect(auth.isSignedIn, isFalse);
  });

  test('wrong password shows an error and stays signed out', () async {
    final service = FakeAuthService()
      ..addAccount('Ada', 'ada@example.com', 'deneme123');
    final auth = AuthProvider(service);
    await auth.signIn(email: 'ada@example.com', password: 'yanlis');
    expect(auth.errorMessage, 'E-posta veya şifre hatalı.');
    expect(auth.busy, isFalse);
    expect(auth.isSignedIn, isFalse);
  });

  test('an existing session is restored at start', () async {
    final service = FakeAuthService()
      ..addAccount('Ada', 'ada@example.com', 'deneme123');
    await service.signIn(email: 'ada@example.com', password: 'deneme123');
    expect(AuthProvider(service).isSignedIn, isTrue);
  });

  test('server error codes have Turkish messages', () {
    expect(AuthService.messageFor('invalid_credentials'), contains('hatalı'));
    expect(AuthService.messageFor('user_already_exists'), contains('zaten'));
    expect(AuthService.messageFor(null), isNotEmpty);
  });
}
