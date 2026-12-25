import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../widgets/content_width.dart';
import '../widgets/movie_grid.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  static const _tabs = {
    LibraryList.favorites: ('Favoriler', 'Henüz favori filmin yok.'),
    LibraryList.watchlist: ('İzleneceklerim', 'İzleme listen boş.'),
    LibraryList.history: ('Geçmiş', 'Henüz bir filmin detayına bakmadın.'),
  };

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();

    return DefaultTabController(
      length: _tabs.length,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Listelerim'),
          bottom: TabBar(
            tabs: [for (final tab in _tabs.values) Tab(text: tab.$1)],
          ),
        ),
        body: TabBarView(
          children: [
            for (final entry in _tabs.entries)
              _buildList(context, library, entry.key, entry.value.$2),
          ],
        ),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    LibraryProvider library,
    LibraryList list,
    String emptyText,
  ) {
    final movies = library.moviesIn(list);
    if (movies.isEmpty) return Center(child: Text(emptyText));

    return ContentWidth(
      child: CustomScrollView(
        slivers: [
          if (list == LibraryList.history)
            SliverToBoxAdapter(
              child: Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: library.clearHistory,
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
}
