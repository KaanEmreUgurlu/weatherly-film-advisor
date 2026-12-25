import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/recommendation_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/content_width.dart';
import '../widgets/movie_grid.dart';

class RecommendationScreen extends StatelessWidget {
  const RecommendationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RecommendationProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sana Özel Öneriler'),
        actions: [
          IconButton(
            tooltip: 'Baştan başla',
            icon: const Icon(Icons.replay),
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              provider.resetQuestionnaire();
            },
          ),
        ],
      ),
      body: switch (provider.status) {
        MovieListStatus.idle ||
        MovieListStatus.loading =>
          const Center(child: CircularProgressIndicator()),
        MovieListStatus.error => _buildError(context, provider),
        MovieListStatus.loaded => _buildList(context, provider),
      },
    );
  }

  Widget _buildError(BuildContext context, RecommendationProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline,
                size: 40, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 12),
            Text(
              provider.errorMessage ?? 'Film önerileri alınamadı.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                final weather = context.read<WeatherProvider>().weather;
                if (weather != null) provider.fetchRecommendations(weather);
              },
              child: const Text('Tekrar dene'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, RecommendationProvider provider) {
    final notes = [
      if (provider.isDemo)
        'Demo modu: TMDB anahtarı olmadığı için filmler kurgusal örneklerdir.',
      if (provider.query?.genreReplaced ?? false)
        '${provider.genrePreference?.label} türü aileyle izlemek için uygun '
            'olmayabilir, bunun yerine aile filmleri gösteriliyor.',
    ];

    return ContentWidth(
      child: CustomScrollView(
        slivers: [
          if (notes.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverList.list(
                children: [
                  for (final note in notes)
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: Text(note),
                      ),
                    ),
                ],
              ),
            ),
          if (provider.movies.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Bu tercihlere uygun film bulunamadı. Farklı bir tür deneyebilirsin.',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverMovieGrid(movies: provider.movies),
            ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                children: [
                  if (provider.loadMoreError != null) ...[
                    Text(provider.loadMoreError!, textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                  ],
                  if (provider.loadingMore)
                    const CircularProgressIndicator()
                  else if (provider.hasMore)
                    FilledButton.tonalIcon(
                      onPressed: provider.loadMore,
                      icon: const Icon(Icons.expand_more),
                      label: const Text('Daha fazla öner'),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
