import 'package:flutter/material.dart';

import '../models/movie.dart';
import '../screens/movie_detail_screen.dart';
import 'poster.dart';

/// Film ızgarası. Sütun sayısı ekran genişliğine göre kendiliğinden artar.
class MovieGrid extends StatelessWidget {
  final List<Movie> movies;
  final String emptyText;

  const MovieGrid({super.key, required this.movies, required this.emptyText});

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return Center(child: Text(emptyText));
    return GridView.extent(
      padding: const EdgeInsets.all(16),
      maxCrossAxisExtent: 210,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 0.56,
      children: [for (final movie in movies) _buildCard(context, movie)],
    );
  }

  Widget _buildCard(BuildContext context, Movie movie) => Card(
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => MovieDetailScreen(movie: movie)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: Poster(movie)),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Text(
              '${movie.title}\n⭐ ${movie.voteAverage.toStringAsFixed(1)}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    ),
  );
}
