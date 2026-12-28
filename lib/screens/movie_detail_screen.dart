import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie.dart';
import '../providers/favorite_provider.dart';
import '../providers/review_provider.dart';
import '../widgets/content_width.dart';
import '../widgets/poster.dart';
import '../widgets/review_sheet.dart';

/// Seçilen filmin bilgileri, favori düğmesi ve kullanıcının puanı.
class MovieDetailScreen extends StatelessWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  /// Formu açar ve formdan dönen mesajı gösterir.
  Future<void> _review(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = await showReviewSheet(context, movie);
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _toggleFavorite(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<FavoriteProvider>().toggle(movie);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final favorite = context.watch<FavoriteProvider>().contains(movie);
    final review = context.watch<ReviewProvider>().reviewOf(movie);

    return Scaffold(
      appBar: AppBar(
        title: Text(movie.title),
        actions: [
          IconButton(
            tooltip: favorite ? 'Favoriden çıkar' : 'Favoriye ekle',
            icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
            onPressed: () => _toggleFavorite(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ContentWidth(
          maxWidth: 600,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              SizedBox(height: 360, child: Poster(movie, fit: BoxFit.contain)),
              Text(movie.title, style: text.headlineSmall),
              Text('⭐ ${movie.voteAverage.toStringAsFixed(1)}   ${movie.year}'),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.rate_review),
                  title: Text(
                    review == null
                        ? 'Puanla ve not ekle'
                        : 'Puanın: ${review.rating}/10',
                  ),
                  subtitle: review == null || review.note.isEmpty
                      ? null
                      : Text(review.note),
                  trailing: const Icon(Icons.edit),
                  onTap: () => _review(context),
                ),
              ),
              Text('Konu', style: text.titleMedium),
              Text(
                movie.overview.isEmpty
                    ? 'Bu film için açıklama bulunmuyor.'
                    : movie.overview,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
