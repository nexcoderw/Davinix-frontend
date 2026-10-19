import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:danivix/core/network/api_client.dart';
import 'package:danivix/core/storage/token_storage.dart';
import 'package:danivix/features/movies/data/repositories/api_movie_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeTokenStorage extends TokenStorage {
  FakeTokenStorage() : super(const FlutterSecureStorage());

  @override
  Future<String?> access() async => 'access-token';

  @override
  Future<String?> refresh() async => 'refresh-token';
}

class RecordingAdapter implements HttpClientAdapter {
  RecordingAdapter(this.responses);

  final List<(int, Object)> responses;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final response = responses.removeAt(0);
    return ResponseBody.fromString(
      jsonEncode(response.$2),
      response.$1,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> movieJson() => {
  'id': 'movie-id',
  'title': 'The Last Gate',
  'synopsis': 'A fictional development movie.',
  'content_type': 'movie',
  'source_type': 'original',
  'age_rating': 'PG-13',
  'genres': [
    {'id': 'genre-id', 'name': 'Fantasy', 'slug': 'fantasy'},
  ],
  'is_featured': true,
  'is_playable': true,
};

ApiMovieRepository repositoryWith(RecordingAdapter adapter) {
  final dio = Dio()..httpClientAdapter = adapter;
  return ApiMovieRepository(
    ApiClient(
      client: dio,
      tokenStorage: FakeTokenStorage(),
      baseUrl: 'http://test/api/v1',
    ),
  );
}

void main() {
  test(
    'catalog sends ranking and genre filters and parses availability',
    () async {
      final adapter = RecordingAdapter([
        (
          200,
          {
            'count': 1,
            'next': null,
            'previous': null,
            'results': [movieJson()],
          },
        ),
      ]);

      final movies = await repositoryWith(
        adapter,
      ).movies(ranking: 'recent', genre: 'fantasy');

      expect(adapter.requests.single.path, '/movies/recent/');
      expect(adapter.requests.single.queryParameters['genre'], 'fantasy');
      expect(movies.single.title, 'The Last Gate');
      expect(movies.single.isPlayable, isTrue);
    },
  );

  test('playback uses the opaque authenticated manifest URL', () async {
    final adapter = RecordingAdapter([
      (
        201,
        {
          'id': 'session-id',
          'expires_at': '2026-10-14T16:00:00Z',
          'playback_url': '/api/v1/playback/sessions/session-id/manifest/',
        },
      ),
    ]);

    final source = await repositoryWith(adapter).createPlayback('movie-id');

    expect(adapter.requests.single.path, '/playback/sessions/');
    expect(adapter.requests.single.data, {'movie_id': 'movie-id'});
    expect(
      source.url.toString(),
      'http://test/api/v1/playback/sessions/session-id/manifest/',
    );
    expect(source.headers['Authorization'], 'Bearer access-token');
  });
}
