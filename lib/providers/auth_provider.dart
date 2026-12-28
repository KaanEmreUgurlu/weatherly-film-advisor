import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

/// Oturum durumunu tutar; giriş ve çıkışta dinleyen ekranları günceller.
class AuthProvider extends ChangeNotifier {
  final AuthService _service;
  late final StreamSubscription<AppUser?> _subscription;

  AppUser? user;
  bool busy = false;
  String? errorMessage;

  AuthProvider(this._service) {
    user = _service.currentUser;
    _subscription = _service.userChanges.listen(
      _onUserChanged,
      // Arka planda jeton yenilenemezse mevcut oturum ekranda kalır.
      onError: (Object e) => debugPrint('Oturum güncellenemedi: $e'),
    );
  }

  bool get isSignedIn => user != null;

  Future<void> signIn({required String email, required String password}) =>
      _run(() => _service.signIn(email: email.trim(), password: password));

  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) => _run(
    () => _service.signUp(
      name: name.trim(),
      email: email.trim(),
      password: password,
    ),
  );

  Future<void> signOut() => _run(() async {
    await _service.signOut();
    // Bildirim gelmese bile ekran gerçek oturum durumunu göstersin.
    _onUserChanged(_service.currentUser);
  });

  void clearError() {
    if (errorMessage == null) return;
    errorMessage = null;
    notifyListeners();
  }

  void _onUserChanged(AppUser? value) {
    // Jeton yenilenince de haber gelir; kullanıcı aynıysa ekran değişmez.
    if (value?.id == user?.id) return;
    user = value;
    notifyListeners();
  }

  Future<void> _run(Future<void> Function() action) async {
    if (busy) return;
    busy = true;
    errorMessage = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      errorMessage = e.toString();
    }
    busy = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
