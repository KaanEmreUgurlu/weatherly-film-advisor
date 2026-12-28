import 'package:flutter/material.dart';

import '../models/movie_review.dart';

/// Kullanıcının puanını ve notunu gösterir; dokununca düzenlemeye açılır.
class ReviewCard extends StatelessWidget {
  final MovieReview review;
  final VoidCallback onTap;

  /// Film adını da gösterir; puanlanan filmler listesinde kullanılır.
  final bool showTitle;

  const ReviewCard({
    super.key,
    required this.review,
    required this.onTap,
    this.showTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    final rating = 'Puanın: ${review.rating}/${MovieReview.maxRating}';
    final details = [
      if (showTitle) rating,
      if (review.note.isNotEmpty) review.note,
    ];
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: const Icon(Icons.star, color: Colors.amber),
        title: Text(showTitle ? review.movie.title : rating),
        subtitle: details.isEmpty ? null : Text(details.join('\n')),
        trailing: Icon(showTitle ? Icons.chevron_right : Icons.edit_outlined),
      ),
    );
  }
}
