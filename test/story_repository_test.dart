import 'package:danivix/features/home/presentation/providers/home_providers.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/network/api_client.dart';
import 'package:danivix/core/storage/token_storage.dart';
import 'package:danivix/features/writing/data/story_repository.dart';
import 'package:danivix/features/home/presentation/screens/home_screen.dart';
import 'package:danivix/features/writing/domain/text_story.dart';
import 'package:danivix/features/writing/presentation/story_providers.dart';
import 'package:danivix/features/writing/presentation/story_screens.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

Map<String, dynamic> storyJson({String status = 'draft'}) => {
  'id': 'story-id',
  'title': 'The Violet Road',
  'synopsis': 'A traveler follows a forbidden road.',
  'cover_url': '',
  'status': status,
  'genre_name': 'Fantasy',
  'owner_name': 'Aline',
  'chapters': <dynamic>[],
};

StoryRepository repositoryWith(RecordingAdapter adapter) {
  final dio = Dio()..httpClientAdapter = adapter;
  return StoryRepository(
    ApiClient(
      client: dio,
      tokenStorage: FakeTokenStorage(),
      baseUrl: 'http://test/api/v1',
    ),
  );
}

void main() {
  test(
    'loads published stories from the public recent-story endpoint',
    () async {
      final adapter = RecordingAdapter([
        (
          200,
          {
            'count': 1,
            'next': null,
            'previous': null,
            'results': [storyJson(status: 'published')],
          },
        ),
      ]);

      final stories = await repositoryWith(adapter).publicStories();

      expect(adapter.requests.single.path, '/stories/');
      expect(stories.single.title, 'The Violet Road');
      expect(stories.single.ownerName, 'Aline');
    },
  );

  test(
    'creates and publishes a story without credit or generation calls',
    () async {
      final adapter = RecordingAdapter([
        (201, storyJson()),
        (200, storyJson(status: 'published')),
      ]);
      final repository = repositoryWith(adapter);

      final story = await repository.create(
        title: 'The Violet Road',
        synopsis: 'A traveler follows a forbidden road.',
      );
      final published = await repository.publish(story.id);

      expect(adapter.requests.first.path, '/me/stories/');
      expect(
        (adapter.requests.first.data
            as Map<String, dynamic>)['client_request_id'],
        matches(
          RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
          ),
        ),
      );
      expect(adapter.requests.last.path, '/me/stories/story-id/publish/');
      expect(published.isPublished, isTrue);
      expect(
        adapter.requests.where((request) => request.path.contains('generate')),
        isEmpty,
      );
    },
  );

  testWidgets('writing dashboard presents free story creation only', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [storiesProvider.overrideWith((ref) async => [])],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const StoryDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Writing Studio'), findsOneWidget);
    expect(find.text('Start a New Story'), findsOneWidget);
    expect(find.textContaining('No credits'), findsOneWidget);
    expect(find.textContaining('AI Video Generation'), findsNothing);
  });

  testWidgets('home presents published stories for reading', (tester) async {
    final published = TextStory.fromJson(storyJson(status: 'published'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeWritersProvider.overrideWith((ref) async => []),
          openedStoriesProvider.overrideWith((ref) async => <String>{}),
          publicStoriesProvider.overrideWith((ref) async => [published]),
        ],
        child: MaterialApp(theme: AppTheme.dark, home: const HomeScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Find your next world'), findsNothing);
    expect(find.text('The Violet Road'), findsWidgets);
    expect(find.text('Start reading'), findsOneWidget);
    expect(find.textContaining('Movies'), findsNothing);
    expect(find.textContaining('Series'), findsNothing);
  });
}
