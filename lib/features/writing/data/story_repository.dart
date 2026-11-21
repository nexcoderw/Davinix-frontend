import 'dart:math';

import '../../../core/network/api_client.dart';
import '../domain/text_story.dart';

class StoryRepository {
  StoryRepository(this._client);

  final ApiClient _client;

  Future<List<TextStory>> publicStories() async {
    final response = await _client.dio.get<dynamic>('/stories/');
    final data = response.data;
    final values = data is List<dynamic>
        ? data
        : data is Map<String, dynamic> && data['results'] is List<dynamic>
        ? data['results'] as List<dynamic>
        : const <dynamic>[];
    return values
        .map((value) => TextStory.fromJson(value as Map<String, dynamic>))
        .toList();
  }

  Future<TextStory> publicStory(String storyId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/stories/$storyId/',
    );
    return TextStory.fromJson(response.data!);
  }

  Future<List<TextStory>> stories() async {
    final response = await _client.dio.get<List<dynamic>>('/me/stories/');
    return (response.data ?? const [])
        .map((value) => TextStory.fromJson(value as Map<String, dynamic>))
        .toList();
  }

  Future<TextStory> story(String storyId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/me/stories/$storyId/',
    );
    return TextStory.fromJson(response.data!);
  }

  Future<TextStory> create({
    required String title,
    required String synopsis,
  }) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '/me/stories/',
      data: {
        'client_request_id': _requestId(),
        'title': title,
        'synopsis': synopsis,
        'cover_url': '',
        'genre_id': null,
      },
    );
    return TextStory.fromJson(response.data!);
  }

  Future<TextChapter> addChapter(
    String storyId, {
    required String title,
    required String content,
  }) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '/me/stories/$storyId/chapters/',
      data: {'title': title, 'content': content},
    );
    return TextChapter.fromJson(response.data!);
  }

  Future<TextChapter> updateChapter(
    String storyId,
    String chapterId, {
    required String title,
    required String content,
  }) async {
    final response = await _client.dio.patch<Map<String, dynamic>>(
      '/me/stories/$storyId/chapters/$chapterId/',
      data: {'title': title, 'content': content},
    );
    return TextChapter.fromJson(response.data!);
  }

  Future<TextStory> publish(String storyId) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '/me/stories/$storyId/publish/',
    );
    return TextStory.fromJson(response.data!);
  }

  String _requestId() {
    final bytes = List<int>.generate(16, (_) => Random.secure().nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final value = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${value.substring(0, 8)}-${value.substring(8, 12)}-'
        '${value.substring(12, 16)}-${value.substring(16, 20)}-'
        '${value.substring(20)}';
  }
}
