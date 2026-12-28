import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/utils/run_action.dart';
import '../models/library_list.dart';
import '../models/load_status.dart';
import '../providers/library_provider.dart';
import '../providers/review_provider.dart';
import '../widgets/content_width.dart';
import '../widgets/error_view.dart';
import '../widgets/movie_grid.dart';
import '../widgets/review_card.dart';
import 'movie_detail_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Listelerim'),
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Favoriler'),
              Tab(text: 'İzleneceklerim'),
              Tab(text: 'Puanladıklarım'),
              Tab(text: 'Geçmiş'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildMovies(
              context,
              LibraryList.favorites,
              'Henüz favori filmin yok.',
            ),
            _buildMovies(context, LibraryList.watchlist, 'İzleme listen boş.'),
            _buildReviews(context),
            _buildMovies(
              context,
              LibraryList.history,
              'Henüz bir filmin detayına bakmadın.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovies(
    BuildContext context,
    LibraryList list,
    String emptyText,
  ) {
    final library = context.watch<LibraryProvider>();
    final movies = library.moviesIn(list);

    return _buildState(
      status: library.status,
      errorMessage: library.errorMessage,
      onRetry: library.retry,
      isEmpty: movies.isEmpty,
      emptyText: emptyText,
      builder: () => CustomScrollView(
        slivers: [
          if (list == LibraryList.history)
            SliverToBoxAdapter(
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => runAction(context, library.clearHistory),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Geçmişi temizle'),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverMovieGrid(movies: movies),
          ),
        ],
      ),
    );
  }

  Widget _buildReviews(BuildContext context) {
    final provider = context.watch<ReviewProvider>();
    final reviews = provider.reviews;

    return _buildState(
      status: provider.status,
      errorMessage: provider.errorMessage,
      onRetry: provider.load,
      isEmpty: reviews.isEmpty,
      emptyText: 'Henüz bir filme puan vermedin.',
      builder: () => ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: reviews.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) => ReviewCard(
          review: reviews[index],
          showTitle: true,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MovieDetailScreen(movie: reviews[index].movie),
            ),
          ),
        ),
      ),
    );
  }

  /// Yükleniyor, hata, boş ve dolu durumlarından uygun olanı gösterir.
  Widget _buildState({
    required LoadStatus status,
    required String? errorMessage,
    required VoidCallback onRetry,
    required bool isEmpty,
    required String emptyText,
    required Widget Function() builder,
  }) {
    return switch (status) {
      LoadStatus.loading => const Center(child: CircularProgressIndicator()),
      LoadStatus.error => ErrorView(
        message: errorMessage ?? 'Liste alınamadı.',
        onRetry: onRetry,
      ),
      LoadStatus.loaded when isEmpty => Center(child: Text(emptyText)),
      LoadStatus.loaded => ContentWidth(child: builder()),
    };
  }
}
