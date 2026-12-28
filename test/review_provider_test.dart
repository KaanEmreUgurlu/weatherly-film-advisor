import 'package:flutter_test/flutter_test.dart';
import 'package:weatherly_film_advisor/core/app_exception.dart';
import 'package:weatherly_film_advisor/models/movie_review.dart';
import 'package:weatherly_film_advisor/providers/review_provider.dart';

import 'fakes.dart';

void main() {
  test('a review is created, updated, read back and deleted', () async {
    final service = FakeReviewService();
    final reviews = ReviewProvider(service);
    await reviews.load();
    await reviews.save(MovieReview(movie: movie(1), rating: 7, note: 'İyi'));
    await reviews.save(MovieReview(movie: movie(1), rating: 9));
    expect(reviews.reviews.single.rating, 9);

    final restored = ReviewProvider(service);
    await restored.load();
    expect(restored.reviewOf(movie(1))?.rating, 9);
    await restored.delete(movie(1));
    expect(restored.reviewOf(movie(1)), isNull);
    expect(service.calls, ['create', 'update', 'delete']);
  });

  test('a review is updated, not duplicated, after a failed load', () async {
    final service = FakeReviewService();
    await service.create(MovieReview(movie: movie(1), rating: 7));
    service.table.failing = true;
    final reviews = ReviewProvider(service);
    await reviews.load();
    service.table.failing = false;
    await reviews.save(MovieReview(movie: movie(1), rating: 9));
    expect(service.calls, ['create', 'update']);
  });

  test('a failed save changes nothing on screen', () async {
    final service = FakeReviewService();
    final reviews = ReviewProvider(service);
    await reviews.load();
    service.table.failing = true;
    await expectLater(
      reviews.save(MovieReview(movie: movie(1), rating: 7)),
      throwsA(isA<AppException>()),
    );
    expect(reviews.reviews, isEmpty);
  });

  test('json round trip keeps the review', () {
    final review = MovieReview(movie: movie(1), rating: 8, note: 'Not');
    final copy = MovieReview.fromJson(review.toJson());
    expect((copy.movie.id, copy.rating, copy.note), (1, 8, 'Not'));
  });
}
