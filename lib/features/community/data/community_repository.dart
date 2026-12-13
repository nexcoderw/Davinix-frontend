import '../../../core/network/api_client.dart';
import '../../movies/domain/entities/movie.dart';
import '../../writing/domain/text_story.dart';
import '../domain/community_models.dart';

class CommunityRepository {
  CommunityRepository(this.client);
  final ApiClient client;
  Future<List<CreatorProfile>> creators({String search = ''}) async =>
      _profiles(
        (await client.dio.get<Map<String, dynamic>>(
          '/creators/',
          queryParameters: {'search': search, 'page_size': 50},
        )).data,
      );
  Future<CreatorProfile> creator(String id) async => CreatorProfile.fromJson(
    (await client.dio.get<Map<String, dynamic>>('/creators/$id/')).data!,
  );
  Future<CreatorProfile> myCreatorProfile() async => CreatorProfile.fromJson(
    (await client.dio.get<Map<String, dynamic>>('/creators/me/')).data!,
  );
  Future<CreatorProfile> updateMyProfile(Map<String, dynamic> data) async =>
      CreatorProfile.fromJson(
        (await client.dio.patch<Map<String, dynamic>>(
          '/creators/me/',
          data: data,
        )).data!,
      );
  Future<void> follow(String id) =>
      client.dio.post<void>('/creators/$id/follow/');
  Future<void> unfollow(String id) =>
      client.dio.delete<void>('/creators/$id/follow/');
  Future<List<Movie>> creatorMovies(String id) async => _results(
    (await client.dio.get<Map<String, dynamic>>('/creators/$id/movies/')).data,
  ).map(Movie.fromJson).toList();
  Future<List<TextStory>> creatorStories(String id) async => _results(
    (await client.dio.get<Map<String, dynamic>>('/creators/$id/stories/')).data,
  ).map(TextStory.fromJson).toList();
  Future<StoryReaction> storyReaction(String id) async =>
      StoryReaction.fromJson(
        (await client.dio.get<Map<String, dynamic>>(
          '/stories/$id/likes/',
        )).data!,
      );
  Future<StoryReaction> likeStory(String id) async => StoryReaction.fromJson(
    (await client.dio.post<Map<String, dynamic>>('/stories/$id/likes/')).data!,
  );
  Future<StoryReaction> unlikeStory(String id) async => StoryReaction.fromJson(
    (await client.dio.delete<Map<String, dynamic>>(
      '/stories/$id/likes/',
    )).data!,
  );
  Future<List<StoryComment>> storyComments(String id) async => _results(
    (await client.dio.get<Map<String, dynamic>>('/stories/$id/comments/')).data,
  ).map(StoryComment.fromJson).toList();
  Future<void> addStoryComment(String id, String content) => client.dio
      .post<void>('/stories/$id/comments/', data: {'content': content});
  Future<List<DirectConversation>> conversations() async => _results(
    (await client.dio.get<Map<String, dynamic>>(
      '/me/conversations/',
      queryParameters: const {'page_size': 50},
    )).data,
  ).map(DirectConversation.fromJson).toList();
  Future<DirectConversation> startConversation(String recipientId) async =>
      DirectConversation.fromJson(
        (await client.dio.post<Map<String, dynamic>>(
          '/me/conversations/',
          data: {'recipient_id': recipientId},
        )).data!,
      );
  Future<List<DirectMessage>> messages(String conversationId) async => _results(
    (await client.dio.get<Map<String, dynamic>>(
      '/me/conversations/$conversationId/messages/',
      queryParameters: const {'page_size': 50},
    )).data,
  ).map(DirectMessage.fromJson).toList();
  Future<void> sendMessage(String conversationId, String content) =>
      client.dio.post<void>(
        '/me/conversations/$conversationId/messages/',
        data: {'content': content},
      );
  Future<ReaderPresenceSnapshot> readerPresence(
    String storyId,
    String chapterId,
  ) async => ReaderPresenceSnapshot.fromJson(
    (await client.dio.post<Map<String, dynamic>>(
      '/stories/$storyId/chapters/$chapterId/presence/',
    )).data!,
  );
  Future<DirectCall> startCall(String recipientId, String mode) async =>
      DirectCall.fromJson(
        (await client.dio.post<Map<String, dynamic>>(
          '/me/calls/',
          data: {'recipient_id': recipientId, 'mode': mode},
        )).data!,
      );
  Future<DirectCall?> incomingCall() async {
    final response = await client.dio.get<Map<String, dynamic>>(
      '/me/calls/incoming/',
    );
    return response.statusCode == 204 || response.data == null
        ? null
        : DirectCall.fromJson(response.data!);
  }

  Future<DirectCall> call(String id) async => DirectCall.fromJson(
    (await client.dio.get<Map<String, dynamic>>('/me/calls/$id/')).data!,
  );
  Future<DirectCall> callAction(String id, String action) async =>
      DirectCall.fromJson(
        (await client.dio.post<Map<String, dynamic>>(
          '/me/calls/$id/$action/',
          data: const <String, dynamic>{},
        )).data!,
      );
  Future<List<DirectCallSignal>> callSignals(String id) async =>
      ((await client.dio.get<List<dynamic>>('/me/calls/$id/signals/')).data ??
              const [])
          .map(
            (value) => DirectCallSignal.fromJson(value as Map<String, dynamic>),
          )
          .toList();
  Future<void> sendCallSignal(
    String id,
    String kind,
    Map<String, dynamic> payload,
  ) => client.dio.post<void>(
    '/me/calls/$id/signals/',
    data: {'kind': kind, 'payload': payload},
  );
  Future<void> reportProfile(String id, Map<String, String> data) =>
      client.dio.post<void>('/creators/$id/report/', data: data);
  Future<List<CreatorProfile>> following(
    String id, {
    String search = '',
  }) async => _profiles(
    (await client.dio.get<Map<String, dynamic>>(
      '/creators/$id/following/',
      queryParameters: {'search': search, 'page_size': 50},
    )).data,
  );
  Future<List<CommunityAuthor>> followers(
    String id, {
    String search = '',
  }) async => _results(
    (await client.dio.get<Map<String, dynamic>>(
      '/creators/$id/followers/',
      queryParameters: {'search': search, 'page_size': 50},
    )).data,
  ).map(CommunityAuthor.fromJson).toList();
  Future<List<MovieComment>> comments(String movieId) async => _results(
    (await client.dio.get<Map<String, dynamic>>(
      '/movies/$movieId/comments/',
    )).data,
  ).map(MovieComment.fromJson).toList();
  Future<List<MovieComment>> replies(String commentId) async => _results(
    (await client.dio.get<Map<String, dynamic>>(
      '/comments/$commentId/replies/',
    )).data,
  ).map(MovieComment.fromJson).toList();
  Future<void> addComment(String movieId, String content, {String? parentId}) {
    final data = <String, dynamic>{'content': content};
    if (parentId != null) {
      data['parent_id'] = parentId;
    }
    return client.dio.post<void>('/movies/$movieId/comments/', data: data);
  }

  Future<void> reportComment(String id, Map<String, String> data) =>
      client.dio.post<void>('/comments/$id/report/', data: data);

  Future<ReviewPage> reviews(String movieId) async {
    final data = (await client.dio.get<Map<String, dynamic>>(
      '/movies/$movieId/reviews/',
    )).data!;
    return ReviewPage(
      reviews: _results(data).map(MovieReview.fromJson).toList(),
      average: (data['average_rating'] as num).toDouble(),
      count: data['rating_count'] as int,
    );
  }

  Future<void> saveReview(String movieId, int rating, String text) =>
      client.dio.post<void>(
        '/movies/$movieId/reviews/',
        data: {'rating': rating, 'review_text': text},
      );
  Future<void> reportReview(String id, Map<String, String> data) =>
      client.dio.post<void>('/reviews/$id/report/', data: data);
  Future<List<CommunityNotification>> notifications({int page = 1}) async =>
      _results(
        (await client.dio.get<Map<String, dynamic>>(
          '/me/notifications/',
          queryParameters: {'page': page, 'page_size': 50},
        )).data,
      ).map(CommunityNotification.fromJson).toList();
  Future<int> unreadCount() async =>
      (await client.dio.get<Map<String, dynamic>>(
            '/me/notifications/unread-count/',
          )).data!['count']
          as int;
  Future<void> markRead(String id) =>
      client.dio.post<void>('/me/notifications/$id/read/');
  Future<void> markAllRead() =>
      client.dio.post<void>('/me/notifications/mark-all-read/');
  Future<NotificationPreferences> notificationPreferences() async =>
      NotificationPreferences.fromJson(
        (await client.dio.get<Map<String, dynamic>>(
          '/me/notification-preferences/',
        )).data!,
      );
  Future<NotificationPreferences> updateNotificationPreferences(
    NotificationPreferences preferences,
  ) async => NotificationPreferences.fromJson(
    (await client.dio.patch<Map<String, dynamic>>(
      '/me/notification-preferences/',
      data: preferences.toJson(),
    )).data!,
  );
  List<CreatorProfile> _profiles(Map<String, dynamic>? data) =>
      _results(data).map(CreatorProfile.fromJson).toList();
  List<Map<String, dynamic>> _results(Map<String, dynamic>? data) =>
      (data?['results'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>();
}
