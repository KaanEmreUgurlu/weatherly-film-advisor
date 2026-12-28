import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_user.dart';

class AuthServiceException implements Exception {
  final String message;
  const AuthServiceException(this.message);

  @override
  String toString() => message;
}

/// Kayıt, giriş ve çıkış işlemleri (Supabase Auth).
///
/// Şifre cihazda saklanmaz. Supabase giriş yapana bir jeton (JWT) verir;
/// paket bu jetonu cihazda tutar ve süresi dolunca kendisi yeniler.
class AuthService {
  final GoTrueClient _auth;

  AuthService(this._auth);

  AppUser? get currentUser => _toUser(_auth.currentUser);

  String? get accessToken => _auth.currentSession?.accessToken;

  /// Giriş ve çıkışlarda yeni kullanıcıyı (çıkışta null) bildirir.
  Stream<AppUser?> get userChanges =>
      _auth.onAuthStateChange.map((state) => _toUser(state.session?.user));

  Future<void> signIn({required String email, required String password}) =>
      _guard(() => _auth.signInWithPassword(email: email, password: password));

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _guard(
      () =>
          _auth.signUp(email: email, password: password, data: {'name': name}),
    );
    // E-posta doğrulaması açıksa hesap oluşur ama oturum açılmaz.
    if (response.session == null) {
      throw const AuthServiceException(
        'Hesabın oluşturuldu. Giriş yapmadan önce e-postana gelen '
        'bağlantıya tıkla.',
      );
    }
  }

  /// Yalnızca bu cihazdaki oturumu kapatır.
  Future<void> signOut() async {
    try {
      await _auth.signOut(scope: SignOutScope.local);
    } catch (_) {
      // Cihazdaki oturum önce silinir; sunucuya ulaşılamasa da çıkış yapılmıştır.
    }
  }

  Future<T> _guard<T>(Future<T> Function() request) async {
    try {
      return await request();
    } on AuthRetryableFetchException {
      throw const AuthServiceException(
        'Sunucuya ulaşılamadı. İnternet bağlantını kontrol et.',
      );
    } on AuthException catch (e) {
      throw AuthServiceException(messageFor(e.code));
    } catch (_) {
      throw const AuthServiceException(
        'Sunucuya ulaşılamadı. İnternet bağlantını kontrol et.',
      );
    }
  }

  /// Supabase hata kodunun Türkçe karşılığı.
  static String messageFor(String? code) => switch (code) {
    'invalid_credentials' => 'E-posta veya şifre hatalı.',
    'user_already_exists' ||
    'email_exists' => 'Bu e-posta ile zaten bir hesap var. Giriş yapmayı dene.',
    'email_not_confirmed' =>
      'E-posta adresin henüz doğrulanmamış. Gelen kutunu kontrol et.',
    'email_address_invalid' ||
    'validation_failed' => 'Bu e-posta adresi kabul edilmedi.',
    'weak_password' => 'Bu şifre çok zayıf. Daha güçlü bir şifre seç.',
    'over_request_rate_limit' || 'over_email_send_rate_limit' =>
      'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.',
    _ => 'İşlem tamamlanamadı. Lütfen tekrar dene.',
  };

  static AppUser? _toUser(User? user) {
    if (user == null) return null;
    final email = user.email ?? '';
    final name = (user.userMetadata?['name'] as String?)?.trim() ?? '';
    return AppUser(
      id: user.id,
      email: email,
      name: name.isEmpty ? email.split('@').first : name,
    );
  }
}
