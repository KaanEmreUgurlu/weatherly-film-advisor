import 'package:flutter/material.dart';

import '../models/movie.dart';
import '../screens/movie_detail_screen.dart';
import 'movie_grid_card.dart';

/// Ekran genişliğine göre sütun sayısı artan film ızgarası.
class SliverMovieGrid extends StatelessWidget {
  final List<Movie> movies;

  const SliverMovieGrid({super.key, required this.movies});

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 210,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.56,
      ),
      itemCount: movies.length,
      itemBuilder: (context, index) {
        final movie = movies[index];
        return MovieGridCard(
          movie: movie,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => MovieDetailScreen(movie: movie),
            ),
          ),
        );
      },
    );
  }
}
