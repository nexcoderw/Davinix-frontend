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
