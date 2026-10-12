import 'package:danivix/features/home/presentation/screens/home_screen.dart';
import 'package:danivix/features/movies/domain/entities/movie.dart';
import 'package:danivix/features/movies/domain/repositories/movie_repository.dart';
import 'package:danivix/features/movies/presentation/providers/movie_providers.dart';
import 'package:danivix/features/movies/presentation/screens/explore_screen.dart';
import 'package:danivix/features/movies/presentation/screens/movie_detail_screen.dart';
import 'package:danivix/features/movies/presentation/screens/my_list_screen.dart';
import 'package:danivix/features/movies/presentation/screens/player_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const fixtureMovie = Movie(
  id: 'movie-id',
  title: 'The Story',
  synopsis: 'A licensed test fixture.',
  contentType: 'movie',
  sourceType: 'original',
  ageRating: 'PG',
  genres: [],
  isFeatured: true,
);

class FakeMovieRepository implements MovieRepository {
  FakeMovieRepository({this.empty = false});
  final bool empty;
  String? searchedFor;

  @override
  Future<void> addToWatchlist(String movieId) async {}
  @override
  Future<PlaybackSource> createPlayback(String movieId) =>
      throw Exception('not configured');
  @override
  Future<List<WatchProgress>> continueWatching() async => [];
  @override
  Future<List<Episode>> episodes(String seasonId) async => [];
  @override
  Future<List<Genre>> genres() async => [];
  @override
  Future<Movie> movie(String id) async => fixtureMovie;
  @override
  Future<List<Movie>> movies({
    String? genre,
    String? query,
    String? ranking,
  }) async {
    searchedFor = query;
    return empty ? [] : [fixtureMovie];
  }

  @override
  Future<void> removeFromWatchlist(String movieId) async {}
  @override
  Future<void> removeProgress(String progressId) async {}
  @override
  Future<void> saveMovieProgress(
    String movieId,
    int positionSeconds,
    int durationSeconds,
  ) async {}
  @override
  Future<List<Season>> seasons(String movieId) async => [];
  @override
  Future<List<Movie>> watchlist() async => empty ? [] : [fixtureMovie];
}

Widget app(Widget child, MovieRepository repository) => ProviderScope(
  overrides: [movieRepositoryProvider.overrideWithValue(repository)],
  child: MaterialApp(home: Material(child: child)),
);

void main() {
  testWidgets('home renders API-backed featured and trending content', (
    tester,
  ) async {
    await tester.pumpWidget(app(const HomeScreen(), FakeMovieRepository()));
    await tester.pumpAndSettle();
    expect(find.text('The Story'), findsWidgets);
    expect(find.text('Trending Now'), findsOneWidget);
  });

  testWidgets('explore debounces search and renders results', (tester) async {
    final repository = FakeMovieRepository();
    await tester.pumpWidget(app(const ExploreScreen(), repository));
    await tester.enterText(find.byType(TextField), 'Story');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(repository.searchedFor, 'Story');
    expect(find.text('The Story'), findsOneWidget);
  });

  testWidgets('movie detail renders metadata and actions', (tester) async {
    await tester.pumpWidget(
      app(const MovieDetailScreen(movieId: 'movie-id'), FakeMovieRepository()),
    );
    await tester.pumpAndSettle();
    expect(find.text('A licensed test fixture.'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Add to My List'), findsOneWidget);
  });

  testWidgets('My List has an honest empty state', (tester) async {
    await tester.pumpWidget(
      app(const MyListScreen(), FakeMovieRepository(empty: true)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Save a title to watch it later.'), findsOneWidget);
  });

  testWidgets('player presents a delivery error', (tester) async {
    await tester.pumpWidget(
      app(const PlayerScreen(movieId: 'movie-id'), FakeMovieRepository()),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Playback is unavailable'), findsOneWidget);
  });
}
