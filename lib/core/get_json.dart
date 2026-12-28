import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_exception.dart';

/// REST API'ye GET isteği atar ve JSON yanıtını Map olarak döndürür.
Future<Map<String, dynamic>> getJson(
  http.Client client,
  Uri uri, {
  Map<String, String>? headers,
}) async {
  final http.Response response;
  try {
    response = await client
        .get(uri, headers: headers)
        .timeout(const Duration(seconds: 15));
  } catch (_) {
    throw connectionError;
  }
  if (response.statusCode == 401) {
    throw const AppException(
      'Oturumun sona ermiş. Çıkış yapıp yeniden giriş yap.',
    );
  }
  if (response.statusCode != 200) {
    throw AppException('Servis hata döndürdü (${response.statusCode}).');
  }
  return jsonDecode(response.body) as Map<String, dynamic>;
}
