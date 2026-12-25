import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/movie.dart';
import '../models/movie_detail.dart';
import '../providers/library_provider.dart';
import '../services/tmdb_service.dart';
import '../widgets/content_width.dart';

class MovieDetailScreen extends StatefulWidget {
  final Movie movie;

  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  late Future<MovieDetail> _future;

  @override
  void initState() {
    super.initState();
    _load();
    final library = context.read<LibraryProvider>();
    Future.microtask(() => library.addToHistory(widget.movie));
  }

  void _load() {
    _future = context.read<TmdbService>().getMovieDetail(widget.movie.id);
  }

  Future<void> _open(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened =
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Bağlantı açılamadı.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.movie.title)),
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => setState(_load),
                      child: const Text('Tekrar dene'),
                    ),
                  ],
                ),
              ),
            );
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ContentWidth(
              maxWidth: 860,
              child: _buildDetail(context, snapshot.data!),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetail(BuildContext context, MovieDetail detail) {
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    Widget heading(String title) => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 8),
          child: Text(title, style: text.titleMedium),
        );
    Widget posterPlaceholder() => Container(
          width: 120,
          height: 180,
          color: colors.surfaceContainerHighest,
          child: const Icon(Icons.movie_outlined, size: 40),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (detail.backdropUrl != null) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                detail.backdropUrl!,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    ColoredBox(color: colors.surfaceContainerHighest),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: detail.posterUrl == null
                  ? posterPlaceholder()
                  : Image.network(
                      detail.posterUrl!,
                      width: 120,
                      height: 180,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => posterPlaceholder(),
                    ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(detail.title, style: text.headlineSmall),
                  if (detail.tagline.isNotEmpty)
                    Text(detail.tagline,
                        style: text.bodyMedium
                            ?.copyWith(fontStyle: FontStyle.italic)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, size: 18, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(detail.voteAverage.toStringAsFixed(1)),
                        ],
                      ),
                      if (detail.runtimeMinutes > 0)
                        Text('${detail.runtimeMinutes} dk'),
                      if (detail.releaseDate.length >= 4)
                        Text(detail.releaseDate.substring(0, 4)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final genre in detail.genres)
                        Chip(label: Text(genre)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildActions(context, detail),
        heading('Konu'),
        Text(
          detail.overview.isNotEmpty
              ? detail.overview
              : 'Bu film için açıklama bulunmuyor.',
          style: text.bodyLarge,
        ),
        if (detail.cast.isNotEmpty) ...[
          heading('Oyuncular'),
          SizedBox(
            height: 150,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: detail.cast.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final member = detail.cast[index];
                return SizedBox(
                  width: 96,
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 38,
                        backgroundImage: member.profileUrl == null
                            ? null
                            : NetworkImage(member.profileUrl!),
                        child: member.profileUrl == null
                            ? const Icon(Icons.person, size: 32)
                            : null,
                      ),
                      const SizedBox(height: 6),
                      Text(member.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: text.labelLarge),
                      Text(member.character,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: text.bodySmall),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
        heading('Nereden izlenir? (Türkiye)'),
        ..._buildWatch(detail.watch, text),
      ],
    );
  }

  Widget _buildActions(BuildContext context, MovieDetail detail) {
    final library = context.watch<LibraryProvider>();
    final id = widget.movie.id;
    final favorite = library.contains(LibraryList.favorites, id);
    final saved = library.contains(LibraryList.watchlist, id);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (detail.trailerUrl != null)
          FilledButton.icon(
            onPressed: () => _open(detail.trailerUrl!),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Fragmanı izle'),
          ),
        FilterChip(
          avatar: Icon(favorite ? Icons.favorite : Icons.favorite_border),
          showCheckmark: false,
          selected: favorite,
          label: const Text('Favori'),
          onSelected: (_) =>
              library.toggle(LibraryList.favorites, widget.movie),
        ),
        FilterChip(
          avatar: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
          showCheckmark: false,
          selected: saved,
          label: const Text('İzleneceklerim'),
          onSelected: (_) =>
              library.toggle(LibraryList.watchlist, widget.movie),
        ),
      ],
    );
  }

  List<Widget> _buildWatch(WatchOptions watch, TextTheme text) {
    if (watch.isEmpty) {
      return const [Text('Platform bilgisi bulunamadı.')];
    }
    return [
      for (final (label, names) in [
        ('Abonelikle', watch.streaming),
        ('Kirala', watch.rent),
        ('Satın al', watch.buy),
      ])
        if (names.isNotEmpty) Text('$label: ${names.join(', ')}'),
      if (watch.link != null)
        TextButton.icon(
          onPressed: () => _open(watch.link!),
          icon: const Icon(Icons.open_in_new),
          label: const Text('Tüm seçenekleri gör'),
        ),
      Text('Platform verisi: JustWatch', style: text.bodySmall),
    ];
  }
}
