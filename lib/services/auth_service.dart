import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_exception.dart';
import '../models/app_user.dart';

/// Kayıt, giriş ve çıkış işlemleri (Supabase Auth).
///
/// Şifre cihazda saklanmaz. Supabase giriş yapana bir jeton (JWT) verir;
/// paket bu jetonu cihazda tutar ve süresi dolunca kendisi yeniler.
class AuthService {
  final GoTrueClient _auth;

  AuthService(this._auth);

  AppUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AppUser(id: user.id, name: '${user.userMetadata?['name'] ?? ''}');
  }

  String? get accessToken => _auth.currentSession?.accessToken;

  Future<void> signIn(String email, String password) =>
      _guard(() => _auth.signInWithPassword(email: email, password: password));

  Future<void> signUp(String name, String email, String password) => _guard(
    () => _auth.signUp(email: email, password: password, data: {'name': name}),
  );

  Future<void> signOut() =>
      _guard(() => _auth.signOut(scope: SignOutScope.local));

  /// Supabase hatalarını Türkçe mesaja çevirir.
  Future<void> _guard(Future<void> Function() request) async {
    try {
      await request();
    } on AuthRetryableFetchException {
      throw connectionError;
    } on AuthException catch (e) {
      throw AppException(switch (e.code) {
        'invalid_credentials' => 'E-posta veya şifre hatalı.',
        'user_already_exists' => 'Bu e-posta ile zaten bir hesap var.',
        _ => 'İşlem tamamlanamadı. Lütfen tekrar dene.',
      });
    } catch (_) {
      throw connectionError;
    }
  }
}
