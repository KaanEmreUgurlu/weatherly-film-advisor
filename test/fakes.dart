import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> movieJson(int id, {List<int> genres = const [35]}) => {
      'id': id,
      'title': 'Film $id',
      'overview': '',
      'poster_path': null,
      'vote_average': 7.0,
      'release_date': '2020-01-01',
      'genre_ids': genres,
    };

http.Response jsonResponse(Object body) => http.Response.bytes(
      utf8.encode(jsonEncode(body)),
      200,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );

/// Sayfa numarasına göre sonuç döndüren sahte TMDB.
MockClient pagedTmdb(Map<int, List<Map<String, dynamic>>> pages) =>
    MockClient((request) async {
      final page = int.parse(request.url.queryParameters['page'] ?? '1');
      return jsonResponse(
          {'results': pages[page] ?? [], 'total_pages': pages.length});
    });
