import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/models/movie.dart';
import 'package:weatherly_film_advisor/models/movie_review.dart';
import 'package:weatherly_film_advisor/providers/review_provider.dart';
import 'package:weatherly_film_advisor/services/data_exception.dart';

import 'fakes.dart';

final _movie = Movie.fromJson(movieJson(1));

void main() {
  test('a review is created, updated, read back and deleted', () async {
    final service = FakeReviewService();
    final reviews = ReviewProvider(service);
    await reviews.load();

    await reviews.save(MovieReview(movie: _movie, rating: 7, note: 'İyi'));
    await reviews.save(MovieReview(movie: _movie, rating: 9));
    expect(service.calls, ['fetch', 'create', 'update']);
    expect(reviews.reviews.single.rating, 9);

    final restored = ReviewProvider(service);
    await restored.load();
    expect(restored.reviewOf(1)?.rating, 9);

    await restored.delete(1);
    expect(restored.reviewOf(1), isNull);
  });

  test('a failed save changes nothing on screen', () async {
    final service = FakeReviewService();
    final reviews = ReviewProvider(service);
    await reviews.load();
    service.failing = true;
    await expectLater(
      reviews.save(MovieReview(movie: _movie, rating: 7)),
      throwsA(isA<DataException>()),
    );
    expect(reviews.reviews, isEmpty);
  });

  test('json round trip keeps the review', () {
    final json = MovieReview(movie: _movie, rating: 8, note: 'Not').toJson();
    final copy = MovieReview.fromJson(json);
    expect((copy.movie.id, copy.rating, copy.note), (1, 8, 'Not'));
  });
}
