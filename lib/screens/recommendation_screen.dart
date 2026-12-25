import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/recommendation_provider.dart';
import '../providers/weather_provider.dart';
import '../widgets/movie_grid_card.dart';
import 'movie_detail_screen.dart';

class RecommendationScreen extends StatelessWidget {
  const RecommendationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sana Özel Film Önerileri'),
        actions: [
          IconButton(
            tooltip: 'Baştan başla',
            icon: const Icon(Icons.replay),
            onPressed: () {
              context.read<RecommendationProvider>().resetQuestionnaire();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
      body: Consumer<RecommendationProvider>(
        builder: (context, provider, _) {
          switch (provider.status) {
            case MovieListStatus.idle:
            case MovieListStatus.loading:
              return const Center(child: CircularProgressIndicator());
            case MovieListStatus.error:
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 40, color: Colors.redAccent),
                      const SizedBox(height: 12),
                      Text(
                        provider.errorMessage ?? 'Film önerileri alınamadı.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () {
                          final weather = context.read<WeatherProvider>().weather;
                          if (weather != null) {
                            provider.fetchRecommendations(weather);
                          }
                        },
                        child: const Text('Tekrar dene'),
                      ),
                    ],
                  ),
                ),
              );
            case MovieListStatus.loaded:
              if (provider.movies.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Bu tercihlere uygun film bulunamadı. Farklı bir tür deneyebilirsin.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.6,
                ),
                itemCount: provider.movies.length,
                itemBuilder: (context, index) {
                  final movie = provider.movies[index];
                  return MovieGridCard(
                    movie: movie,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => MovieDetailScreen(movieId: movie.id),
                        ),
                      );
                    },
                  );
                },
              );
          }
        },
      ),
    );
  }
}
