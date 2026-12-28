/// Form alanlarının kontrolleri.
/// Değer uygunsa null, değilse alanın altında gösterilecek mesajı döndürürler.
class Validators {
  static String? name(String? value) =>
      (value ?? '').trim().length < 2 ? 'Ad en az 2 harf olmalı.' : null;

  static String? email(String? value) {
    final pattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
    return pattern.hasMatch((value ?? '').trim())
        ? null
        : 'Geçerli bir e-posta adresi yaz.';
  }

  /// Girişte yalnızca boş olup olmadığına bakılır.
  static String? existingPassword(String? value) =>
      (value ?? '').isEmpty ? 'Şifreni yaz.' : null;

  static String? newPassword(String? value) {
    final text = value ?? '';
    if (text.length < 8) return 'Şifre en az 8 karakter olmalı.';
    if (!text.contains(RegExp(r'\d'))) return 'Şifrede bir rakam olmalı.';
    return null;
  }

  static String? rating(int? value) => value == null ? 'Bir puan seç.' : null;
}
