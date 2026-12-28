import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Kullanıcıya gösterilecek Türkçe mesajı taşıyan hata.
class AppException implements Exception {
  final String message;
  const AppException(this.message);

  @override
  String toString() => message;
}

const connectionError = AppException(
  'Sunucuya ulaşılamadı. İnternet bağlantını kontrol et.',
);

/// Veritabanı isteğini çalıştırır, hataları anlaşılır mesaja çevirir.
Future<T> guardData<T>(Future<T> Function() request) async {
  try {
    return await request().timeout(const Duration(seconds: 15));
  } on PostgrestException {
    throw const AppException(
      'İşlem tamamlanamadı. Tekrar dene veya yeniden giriş yap.',
    );
  } catch (_) {
    throw connectionError;
  }
}
