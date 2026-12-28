import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:weatherly_film_advisor/core/app_exception.dart';
import 'package:weatherly_film_advisor/models/app_user.dart';
import 'package:weatherly_film_advisor/models/movie.dart';
import 'package:weatherly_film_advisor/models/movie_review.dart';
import 'package:weatherly_film_advisor/services/auth_service.dart';
import 'package:weatherly_film_advisor/services/favorite_service.dart';
import 'package:weatherly_film_advisor/services/review_service.dart';

Map<String, dynamic> movieJson(int id, {List<int> genres = const [35]}) => {
  'id': id,
  'title': 'Film $id',
  'overview': 'Konu $id',
  'poster_path': null,
  'vote_average': 7.0,
  'release_date': '2020-01-01',
  'genre_ids': genres,
};

Movie movie(int id, {List<int> genres = const [35]}) =>
    Movie.fromJson(movieJson(id, genres: genres));

http.Response jsonResponse(Object body) => http.Response.bytes(
  utf8.encode(jsonEncode(body)),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

/// Hesapları bellekte tutan sahte kimlik doğrulama servisi.
class FakeAuthService implements AuthService {
  final _accounts = <String, (String password, AppUser user)>{};

  @override
  AppUser? currentUser;

  @override
  String? get accessToken => currentUser?.id;

  @override
  Future<void> signIn(String email, String password) async {
    final account = _accounts[email];
    if (account == null || account.$1 != password) {
      throw const AppException('E-posta veya şifre hatalı.');
    }
    currentUser = account.$2;
  }

  @override
  Future<void> signUp(String name, String email, String password) async {
    currentUser = AppUser(id: 'id-$email', name: name);
    _accounts[email] = (password, currentUser!);
  }

  @override
  Future<void> signOut() async => currentUser = null;
}

/// Verileri, gerçek veritabanı gibi kullanıcıya göre ayıran sahte depo.
class FakeTable<T> {
  final String? Function() userId;
  final int Function(T row) idOf;
  final _rows = <String?, List<T>>{};
  bool failing = false;

  FakeTable(this.userId, this.idOf);

  List<T> get mine {
    if (failing) throw connectionError;
    return _rows[userId()] ??= [];
  }

  void remove(int id) => mine.removeWhere((row) => idOf(row) == id);

  void put(T row) {
    remove(idOf(row));
    mine.insert(0, row);
  }
}

String? _noUser() => null;

class FakeFavoriteService implements FavoriteService {
  final FakeTable<Movie> table;

  FakeFavoriteService([String? Function() userId = _noUser])
    : table = FakeTable(userId, (m) => m.id);

  @override
  Future<List<Movie>> fetchAll() async => [...table.mine];

  @override
  Future<void> add(Movie movie) async => table.put(movie);

  @override
  Future<void> remove(int movieId) async => table.remove(movieId);
}

class FakeReviewService implements ReviewService {
  final FakeTable<MovieReview> table;
  final calls = <String>[];

  FakeReviewService([String? Function() userId = _noUser])
    : table = FakeTable(userId, (r) => r.movie.id);

  @override
  Future<List<MovieReview>> fetchAll() async => [...table.mine];

  @override
  Future<void> create(MovieReview review) async {
    table.put(review);
    calls.add('create');
  }

  @override
  Future<void> update(MovieReview review) async {
    table.put(review);
    calls.add('update');
  }

  @override
  Future<void> delete(int movieId) async {
    table.remove(movieId);
    calls.add('delete');
  }
}
