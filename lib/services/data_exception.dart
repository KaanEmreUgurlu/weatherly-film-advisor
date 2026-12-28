import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Veritabanı işlemlerinde kullanıcıya gösterilecek hata.
class DataException implements Exception {
  final String message;
  const DataException(this.message);

  @override
  String toString() => message;
}

/// Veritabanı isteğini çalıştırır, hataları anlaşılır mesaja çevirir.
Future<T> guardData<T>(Future<T> Function() request) async {
  try {
    return await request().timeout(const Duration(seconds: 15));
  } on PostgrestException catch (e) {
    // 42501: yetki yok, PGRST301/303: oturum jetonu geçersiz veya süresi dolmuş.
    if (const ['42501', 'PGRST301', 'PGRST303'].contains(e.code)) {
      throw const DataException(
        'Bu işlem için yetkin yok. Çıkış yapıp yeniden giriş yapmayı dene.',
      );
    }
    throw const DataException('İşlem kaydedilemedi. Lütfen tekrar dene.');
  } on AuthException {
    throw const DataException('Oturumun sona ermiş. Yeniden giriş yap.');
  } catch (_) {
    throw const DataException(
      'Sunucuya ulaşılamadı. İnternet bağlantını kontrol et.',
    );
  }
}
