import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorite_provider.dart';
import '../providers/review_provider.dart';
import '../widgets/error_view.dart';
import '../widgets/movie_grid.dart';
import 'movie_detail_screen.dart';

/// Kullanıcının favorileri ve puanladığı filmler.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Listelerim'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Favoriler'),
              Tab(text: 'Puanladıklarım'),
            ],
          ),
        ),
        body: TabBarView(
          children: [_buildFavorites(context), _buildReviews(context)],
        ),
      ),
    );
  }

  Widget _buildFavorites(BuildContext context) {
    final favorites = context.watch<FavoriteProvider>();
    if (favorites.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (favorites.error != null) {
      return ErrorView(message: favorites.error!, onRetry: favorites.load);
    }
    return MovieGrid(
      movies: favorites.movies,
      emptyText: 'Henüz favori filmin yok.',
    );
  }

  Widget _buildReviews(BuildContext context) {
    final provider = context.watch<ReviewProvider>();
    if (provider.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.error != null) {
      return ErrorView(message: provider.error!, onRetry: provider.load);
    }
    if (provider.reviews.isEmpty) {
      return const Center(child: Text('Henüz bir filme puan vermedin.'));
    }
    return ListView(
      children: [
        for (final review in provider.reviews)
          ListTile(
            leading: CircleAvatar(child: Text('${review.rating}')),
            title: Text(review.movie.title),
            subtitle: review.note.isEmpty ? null : Text(review.note),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => MovieDetailScreen(movie: review.movie),
              ),
            ),
          ),
      ],
    );
  }
}
