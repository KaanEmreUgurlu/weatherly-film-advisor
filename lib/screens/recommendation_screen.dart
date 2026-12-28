import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/movie.dart';
import '../services/recommendation_query.dart';
import '../services/tmdb_service.dart';
import '../widgets/error_view.dart';
import '../widgets/movie_grid.dart';

/// Ana ekrandan gelen sorguya göre filmleri getirir ve listeler.
class RecommendationScreen extends StatefulWidget {
  final RecommendationQuery query;

  const RecommendationScreen({super.key, required this.query});

  @override
  State<RecommendationScreen> createState() => _RecommendationScreenState();
}

class _RecommendationScreenState extends State<RecommendationScreen> {
  late Future<List<Movie>> _movies;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _movies = context.read<TmdbService>().fetchRecommendations(widget.query);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sana Özel Öneriler')),
      body: FutureBuilder(
        future: _movies,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: '${snapshot.error}',
              onRetry: () => setState(_load),
            );
          }
          return MovieGrid(
            movies: snapshot.data!,
            emptyText: 'Uygun film bulunamadı. Farklı bir tür dene.',
          );
        },
      ),
    );
  }
}
