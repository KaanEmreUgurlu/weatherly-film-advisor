import 'package:flutter/material.dart';

import '../models/movie.dart';

/// Film afişi; afiş yoksa veya yüklenemezse simge gösterir.
class Poster extends StatelessWidget {
  final Movie movie;
  final BoxFit fit;

  const Poster(this.movie, {super.key, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    const placeholder = Center(child: Icon(Icons.movie, size: 48));
    final url = movie.posterUrl;
    if (url == null) return placeholder;
    return Image.network(
      url,
      fit: fit,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }
}
