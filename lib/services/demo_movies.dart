import '../models/movie.dart';
import '../models/movie_detail.dart';
import 'recommendation_engine.dart';
import 'tmdb_service.dart';

/// TMDB anahtarı yokken arayüzü denemek için kullanılan KURGUSAL filmler.
class DemoMovies {
  DemoMovies._();

  static const _titles = [
    'Yağmurdan Sonra',
    'Son Vapur',
    'Gece Vardiyası',
    'Kayıp Pusula',
    'Mavi Saat',
    'Çatı Katı',
    'Sessiz Liman',
    'Kış Güneşi',
    'Uzak İstasyon',
    'Kâğıt Uçak',
    'İkinci Perde',
    'Sisli Yol',
  ];

  static const _pageCount = 2;

  static MoviePage discover(RecommendationQuery query, int page) {
    final boosts = query.boostWeights.keys.toList();
    return MoviePage(
      totalPages: _pageCount,
      movies: List.generate(6, (i) {
        final index = (page - 1) * 6 + i;
        return Movie(
          id: index + 1,
          title: _titles[index % _titles.length],
          overview: 'Arayüzü denemek için hazırlanmış kurgusal bir film.',
          posterPath: null,
          voteAverage: 6.0 + (index % 7) * 0.4,
          releaseDate: '${2015 + index % 10}-01-01',
          genreIds: [
            query.requiredGenreId,
            if (boosts.isNotEmpty && i.isEven) boosts[i % boosts.length],
          ],
        );
      }),
    );
  }

  static MovieDetail detail(int id) => MovieDetail(
        id: id,
        title: _titles[(id - 1) % _titles.length],
        overview: 'Bu film gerçek değil. TMDB API anahtarı eklendiğinde '
            'burada gerçek filmlerin konusu, oyuncuları, fragmanı ve '
            'izlenebileceği platformlar görünür.',
        posterPath: null,
        backdropPath: null,
        voteAverage: 6.0 + ((id - 1) % 7) * 0.4,
        releaseDate: '${2015 + (id - 1) % 10}-01-01',
        runtimeMinutes: 90 + id % 5 * 8,
        genres: const ['Örnek'],
        tagline: 'Örnek veri',
        cast: const [
          CastMember(name: 'Örnek Oyuncu 1', character: 'Deniz'),
          CastMember(name: 'Örnek Oyuncu 2', character: 'Ada'),
        ],
      );
}
