import '../../../../core/config/app_config.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/entities/movie.dart';
import '../../domain/repositories/movie_repository.dart';

class ApiMovieRepository implements MovieRepository {
  ApiMovieRepository(this._client);
  final ApiClient _client;

  @override
  Future<List<Movie>> movies({
    String? genre,
    String? query,
    String? ranking,
  }) async {
    final path = query != null
        ? '/movies/search/'
        : ranking == null
        ? '/movies/'
        : '/movies/$ranking/';
    final response = await _client.dio.get<Map<String, dynamic>>(
      path,
      queryParameters: <String, String?>{'genre': genre, 'q': query}
        ..removeWhere((_, value) => value == null),
    );
    return _movieList(response.data?['results']);
  }

  @override
  Future<List<Genre>> genres() async {
    final response = await _client.dio.get<Map<String, dynamic>>('/genres/');
    return (response.data?['results'] as List<dynamic>? ?? const [])
        .map((item) => Genre.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Movie> movie(String id) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/movies/$id/',
    );
    return Movie.fromJson(response.data!);
  }

  @override
  Future<List<Movie>> watchlist() async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/me/watchlist/',
    );
    final items = response.data?['results'] as List<dynamic>? ?? const [];
    return items
        .map(
          (item) => Movie.fromJson(
            (item as Map<String, dynamic>)['movie'] as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  @override
  Future<void> addToWatchlist(String movieId) =>
      _client.dio.post<void>('/me/watchlist/', data: {'movie_id': movieId});

  @override
  Future<void> removeFromWatchlist(String movieId) =>
      _client.dio.delete<void>('/me/watchlist/$movieId/');

  @override
  Future<PlaybackSource> createPlayback(String movieId) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '/playback/sessions/',
      data: {'movie_id': movieId},
    );
    final relative = response.data!['playback_url'] as String;
    final token = await _client.tokens.access();
    return PlaybackSource(
      url: Uri.parse(AppConfig.apiBaseUrl).resolve(relative),
      headers: {if (token != null) 'Authorization': 'Bearer $token'},
    );
  }

  @override
  Future<List<Season>> seasons(String movieId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/series/$movieId/seasons/',
    );
    return (response.data?['results'] as List<dynamic>? ?? const [])
        .map((item) => Season.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<Episode>> episodes(String seasonId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/seasons/$seasonId/episodes/',
    );
    return (response.data?['results'] as List<dynamic>? ?? const [])
        .map((item) => Episode.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<WatchProgress>> continueWatching() async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/me/continue-watching/',
    );
    return (response.data?['results'] as List<dynamic>? ?? const [])
        .map((item) => WatchProgress.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> removeProgress(String progressId) =>
      _client.dio.delete<void>('/me/watch-progress/$progressId/');

  @override
  Future<void> saveMovieProgress(
    String movieId,
    int positionSeconds,
    int durationSeconds,
  ) => _client.dio.put<void>(
    '/me/watch-progress/',
    data: {
      'movie': movieId,
      'position_seconds': positionSeconds,
      'duration_seconds': durationSeconds,
    },
  );

  List<Movie> _movieList(Object? value) => (value as List<dynamic>? ?? const [])
      .map((item) => Movie.fromJson(item as Map<String, dynamic>))
      .toList();
}
