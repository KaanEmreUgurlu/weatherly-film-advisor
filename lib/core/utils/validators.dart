/// Form alanlarının kontrolleri.
/// Değer uygunsa null, değilse alanın altında gösterilecek mesajı döndürürler.
class Validators {
  Validators._();

  static const minPasswordLength = 8;
  static const maxPasswordLength = 72;
  static const maxNoteLength = 500;

  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
  static final _letter = RegExp(r'\p{L}', unicode: true);
  static final _digit = RegExp(r'\d');

  static String? name(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Adını yaz.';
    if (text.length < 2) return 'Ad en az 2 harf olmalı.';
    return null;
  }

  static String? email(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'E-posta adresini yaz.';
    if (!_email.hasMatch(text)) return 'Geçerli bir e-posta adresi yaz.';
    return null;
  }

  /// Girişte yalnızca boş olup olmadığına bakılır.
  static String? existingPassword(String? value) =>
      (value ?? '').isEmpty ? 'Şifreni yaz.' : null;

  static String? newPassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Bir şifre belirle.';
    if (text.length < minPasswordLength) {
      return 'Şifre en az $minPasswordLength karakter olmalı.';
    }
    if (!_letter.hasMatch(text) || !_digit.hasMatch(text)) {
      return 'Şifrede en az bir harf ve bir rakam olmalı.';
    }
    return null;
  }

  static String? passwordRepeat(String? value, String password) {
    if ((value ?? '').isEmpty) return 'Şifreni tekrar yaz.';
    return value == password ? null : 'Şifreler aynı değil.';
  }

  static String? rating(int? value) {
    if (value == null) return 'Bir puan seç.';
    return value < 1 || value > 10 ? 'Puan 1 ile 10 arasında olmalı.' : null;
  }

  static String? note(String? value) =>
      (value ?? '').trim().length > maxNoteLength
      ? 'Not en fazla $maxNoteLength karakter olabilir.'
      : null;
}
