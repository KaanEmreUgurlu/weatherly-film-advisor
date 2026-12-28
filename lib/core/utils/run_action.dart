import 'package:flutter/material.dart';

/// Kaydetme gibi bir işlemi çalıştırır; hata olursa mesajını ekranın altında
/// gösterir. İşlem başarılıysa true döner.
Future<bool> runAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    await action();
    return true;
  } catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$e')));
    return false;
  }
}
