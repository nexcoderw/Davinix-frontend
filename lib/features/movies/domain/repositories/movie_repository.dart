import '../entities/movie.dart';

abstract interface class MovieRepository {
  Future<List<Movie>> movies({String? genre, String? query, String? ranking});
  Future<List<Genre>> genres();
  Future<Movie> movie(String id);
  Future<List<Movie>> watchlist();
  Future<void> addToWatchlist(String movieId);
  Future<void> removeFromWatchlist(String movieId);
  Future<PlaybackSource> createPlayback(String movieId);
  Future<List<Season>> seasons(String movieId);
  Future<List<Episode>> episodes(String seasonId);
  Future<List<WatchProgress>> continueWatching();
  Future<void> removeProgress(String progressId);
  Future<void> saveMovieProgress(
    String movieId,
    int positionSeconds,
    int durationSeconds,
  );
}
