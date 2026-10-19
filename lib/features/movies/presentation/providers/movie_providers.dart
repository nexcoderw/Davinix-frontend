import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/repositories/api_movie_repository.dart';
import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';

final movieRepositoryProvider = Provider<MovieRepository>(
  (ref) => ApiMovieRepository(ref.watch(apiClientProvider)),
);
final featuredMoviesProvider = FutureProvider<List<Movie>>(
  (ref) => ref.watch(movieRepositoryProvider).movies(ranking: 'featured'),
);
final trendingMoviesProvider = FutureProvider<List<Movie>>(
  (ref) => ref.watch(movieRepositoryProvider).movies(ranking: 'trending'),
);
final recentMoviesProvider = FutureProvider<List<Movie>>(
  (ref) => ref.watch(movieRepositoryProvider).movies(ranking: 'recent'),
);
final genresProvider = FutureProvider<List<Genre>>(
  (ref) => ref.watch(movieRepositoryProvider).genres(),
);
final movieProvider = FutureProvider.family<Movie, String>(
  (ref, id) => ref.watch(movieRepositoryProvider).movie(id),
);
final watchlistProvider = FutureProvider<List<Movie>>(
  (ref) => ref.watch(movieRepositoryProvider).watchlist(),
);
final continueWatchingProvider = FutureProvider<List<WatchProgress>>(
  (ref) => ref.watch(movieRepositoryProvider).continueWatching(),
);
final seasonsProvider = FutureProvider.family<List<Season>, String>(
  (ref, movieId) => ref.watch(movieRepositoryProvider).seasons(movieId),
);
final episodesProvider = FutureProvider.family<List<Episode>, String>(
  (ref, seasonId) => ref.watch(movieRepositoryProvider).episodes(seasonId),
);
final searchMoviesProvider = FutureProvider.family<List<Movie>, String>((
  ref,
  query,
) {
  if (query.trim().isEmpty) return const [];
  return ref.watch(movieRepositoryProvider).movies(query: query.trim());
});

class DiscoveryQuery {
  const DiscoveryQuery({this.query = '', this.genre});

  final String query;
  final String? genre;

  @override
  bool operator ==(Object other) =>
      other is DiscoveryQuery && other.query == query && other.genre == genre;

  @override
  int get hashCode => Object.hash(query, genre);
}

final discoveryMoviesProvider =
    FutureProvider.family<List<Movie>, DiscoveryQuery>((ref, filter) {
      final query = filter.query.trim();
      return ref
          .watch(movieRepositoryProvider)
          .movies(
            genre: filter.genre,
            query: query.isEmpty ? null : query,
            ranking: query.isEmpty ? 'trending' : null,
          );
    });
