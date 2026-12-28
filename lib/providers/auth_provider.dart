import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../services/auth_service.dart';

/// Oturum durumunu tutar; giriş ve çıkışta dinleyen ekranları günceller.
class AuthProvider extends ChangeNotifier {
  final AuthService _service;

  AppUser? user;
  bool busy = false;
  String? error;

  AuthProvider(this._service) : user = _service.currentUser;

  Future<void> signIn(String email, String password) =>
      _run(() => _service.signIn(email.trim(), password));

  Future<void> signUp(String name, String email, String password) =>
      _run(() => _service.signUp(name.trim(), email.trim(), password));

  Future<void> signOut() => _run(_service.signOut);

  void clearError() {
    error = null;
    notifyListeners();
  }

  /// İşlem sürerken `busy` olur; bitince kullanıcı servisten yeniden okunur.
  Future<void> _run(Future<void> Function() action) async {
    busy = true;
    error = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      error = '$e';
    }
    user = _service.currentUser;
    busy = false;
    notifyListeners();
  }
}
