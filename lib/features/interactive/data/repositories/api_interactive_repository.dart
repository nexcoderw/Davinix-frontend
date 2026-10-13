import '../../../../core/network/api_client.dart';
import '../../domain/entities/interactive_story.dart';
import '../../domain/repositories/interactive_repository.dart';

class ApiInteractiveRepository implements InteractiveRepository {
  ApiInteractiveRepository(this._client);
  final ApiClient _client;

  @override
  Future<InteractiveStory> storyForMovie(String movieId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/movies/$movieId/interactive/',
    );
    return InteractiveStory.fromJson(response.data!);
  }

  @override
  Future<InteractiveStory> story(String storyId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/interactive/stories/$storyId/',
    );
    return InteractiveStory.fromJson(response.data!);
  }

  @override
  Future<InteractiveSession> createSession(String storyId) async {
    final response = await _client.dio.post<Map<String, dynamic>>(
      '/interactive/sessions/',
      data: {'story_id': storyId},
    );
    return InteractiveSession.fromJson(response.data!);
  }

  @override
  Future<InteractiveSession?> resumeSession(String storyId) async {
    final response = await _client.dio.get<Map<String, dynamic>>(
      '/interactive/sessions/',
      queryParameters: {'story_id': storyId},
    );
    return response.statusCode == 204
        ? null
        : InteractiveSession.fromJson(response.data!);
  }

  @override
  Future<InteractiveSession> session(String sessionId) => _sessionRequest(
    () => _client.dio.get<Map<String, dynamic>>(
      '/interactive/sessions/$sessionId/',
    ),
  );

  @override
  Future<InteractiveSession> selectCharacter(
    String sessionId,
    String characterId,
  ) => _sessionRequest(
    () => _client.dio.patch<Map<String, dynamic>>(
      '/interactive/sessions/$sessionId/character/',
      data: {'character_id': characterId},
    ),
  );

  @override
  Future<void> saveCustomization(
    String sessionId,
    Map<String, dynamic> attributes,
  ) => _client.dio.patch<void>(
    '/interactive/sessions/$sessionId/customization/',
    data: {'attributes': attributes},
  );

  @override
  Future<InteractiveSession> start(String sessionId) => _sessionRequest(
    () => _client.dio.post<Map<String, dynamic>>(
      '/interactive/sessions/$sessionId/start/',
    ),
  );

  @override
  Future<InteractiveSession> choose(
    String sessionId,
    String decisionId,
    String choiceId,
  ) => _sessionRequest(
    () => _client.dio.post<Map<String, dynamic>>(
      '/interactive/sessions/$sessionId/choices/',
      data: {'decision_id': decisionId, 'choice_id': choiceId},
    ),
  );

  @override
  Future<InteractiveSession> restart(String sessionId) => _sessionRequest(
    () => _client.dio.post<Map<String, dynamic>>(
      '/interactive/sessions/$sessionId/restart/',
    ),
  );

  Future<InteractiveSession> _sessionRequest(
    Future<dynamic> Function() request,
  ) async {
    final response = await request();
    return InteractiveSession.fromJson(response.data! as Map<String, dynamic>);
  }
}
