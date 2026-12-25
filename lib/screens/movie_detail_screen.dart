import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie_detail.dart';
import '../services/tmdb_service.dart';

class MovieDetailScreen extends StatefulWidget {
  final int movieId;

  const MovieDetailScreen({super.key, required this.movieId});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late Future<MovieDetail> _future;

  @override
  void initState() {
    super.initState();
    _future = context.read<TmdbService>().getMovieDetail(widget.movieId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<MovieDetail>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text('${snapshot.error}', textAlign: TextAlign.center),
              ),
            );
          }
          final detail = snapshot.data!;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 220,
                flexibleSpace: FlexibleSpaceBar(
                  background: detail.backdropUrl != null
                      ? Image.network(detail.backdropUrl!, fit: BoxFit.cover)
                      : Container(color: Theme.of(context).colorScheme.primaryContainer),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: detail.posterUrl != null
                                ? Image.network(
                                    detail.posterUrl!,
                                    width: 110,
                                    height: 160,
                                    fit: BoxFit.cover,
                                  )
                                : Container(
                                    width: 110,
                                    height: 160,
                                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                                    child: const Icon(Icons.movie_outlined),
                                  ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  detail.title,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                                if (detail.tagline.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    detail.tagline,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontStyle: FontStyle.italic),
                                  ),
                                ],
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.star, size: 18, color: Colors.amber),
                                    const SizedBox(width: 4),
                                    Text(detail.voteAverage.toStringAsFixed(1)),
                                    const SizedBox(width: 16),
                                    if (detail.runtimeMinutes > 0)
                                      Text('${detail.runtimeMinutes} dk'),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                if (detail.releaseDate.isNotEmpty)
                                  Text(
                                    detail.releaseDate,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (detail.genres.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          children: detail.genres
                              .map((g) => Chip(label: Text(g)))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Text('Konu', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        detail.overview.isNotEmpty
                            ? detail.overview
                            : 'Bu film için açıklama bulunmuyor.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
