import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weatherly_film_advisor/models/app_user.dart';
import 'package:weatherly_film_advisor/models/library_list.dart';
import 'package:weatherly_film_advisor/models/movie.dart';
import 'package:weatherly_film_advisor/models/movie_review.dart';
import 'package:weatherly_film_advisor/services/auth_service.dart';
import 'package:weatherly_film_advisor/services/data_exception.dart';
import 'package:weatherly_film_advisor/services/library_service.dart';
import 'package:weatherly_film_advisor/services/review_service.dart';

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

/// Sayfa numarasına göre sonuç döndüren sahte film servisi.
MockClient pagedTmdb(Map<int, List<Map<String, dynamic>>> pages) =>
    MockClient((request) async {
      final page = int.parse(request.url.queryParameters['page'] ?? '1');
      return jsonResponse({
        'results': pages[page] ?? [],
        'total_pages': pages.length,
      });
    });

/// Hesapları bellekte tutan sahte kimlik doğrulama servisi.
class FakeAuthService implements AuthService {
  final _changes = StreamController<AppUser?>.broadcast();
  final _accounts = <String, (String password, AppUser user)>{};

  @override
  AppUser? currentUser;

  @override
  String? get accessToken => currentUser?.id;

  @override
  Stream<AppUser?> get userChanges => _changes.stream;

  void addAccount(String name, String email, String password) =>
      _accounts[email] = (
        password,
        AppUser(id: 'id-$email', email: email, name: name),
      );

  void _setUser(AppUser? user) {
    currentUser = user;
    _changes.add(user);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    final account = _accounts[email];
    if (account == null || account.$1 != password) {
      throw const AuthServiceException('E-posta veya şifre hatalı.');
    }
    _setUser(account.$2);
  }

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    addAccount(name, email, password);
    _setUser(_accounts[email]!.$2);
  }

  /// Çıkışta kullanıcı değişikliğinin bildirilmediği durumu dener.
  bool silentSignOut = false;

  @override
  Future<void> signOut() async =>
      silentSignOut ? currentUser = null : _setUser(null);
}

/// Verileri, gerçek veritabanı gibi kullanıcıya göre ayıran sahte depo.
class FakeLibraryService implements LibraryService {
  final String? Function() userId;
  bool failing = false;
  int reads = 0;
  final _rows = <(String?, LibraryList), List<Movie>>{};

  FakeLibraryService([this.userId = _noUser]);

  static String? _noUser() => null;

  List<Movie> _of(LibraryList list) => _rows[(userId(), list)] ??= [];

  void _check() {
    if (failing) throw const DataException('Sunucuya ulaşılamadı.');
  }

  @override
  Future<List<Movie>> fetch(LibraryList list) async {
    _check();
    reads++;
    return [..._of(list)];
  }

  @override
  Future<void> save(LibraryList list, Movie movie) async {
    _check();
    _of(list)
      ..removeWhere((m) => m.id == movie.id)
      ..insert(0, movie);
  }

  @override
  Future<void> remove(LibraryList list, int movieId) async {
    _check();
    _of(list).removeWhere((m) => m.id == movieId);
  }

  @override
  Future<void> clear(LibraryList list) async {
    _check();
    _of(list).clear();
  }
}

class FakeReviewService implements ReviewService {
  final String? Function() userId;
  bool failing = false;
  final calls = <String>[];
  final _rows = <String?, List<MovieReview>>{};

  FakeReviewService([this.userId = FakeLibraryService._noUser]);

  List<MovieReview> get _mine => _rows[userId()] ??= [];

  void _check(String call) {
    if (failing) throw const DataException('Sunucuya ulaşılamadı.');
    calls.add(call);
  }

  @override
  Future<List<MovieReview>> fetchAll() async {
    _check('fetch');
    return [..._mine];
  }

  @override
  Future<void> create(MovieReview review) async {
    _check('create');
    _mine.insert(0, review);
  }

  @override
  Future<void> update(MovieReview review) async {
    _check('update');
    _mine
      ..removeWhere((r) => r.movie.id == review.movie.id)
      ..insert(0, review);
  }

  @override
  Future<void> delete(int movieId) async {
    _check('delete');
    _mine.removeWhere((r) => r.movie.id == movieId);
  }
}
