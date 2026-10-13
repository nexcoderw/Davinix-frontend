import '../entities/interactive_story.dart';

abstract interface class InteractiveRepository {
  Future<InteractiveStory> storyForMovie(String movieId);
  Future<InteractiveStory> story(String storyId);
  Future<InteractiveSession> createSession(String storyId);
  Future<InteractiveSession?> resumeSession(String storyId);
  Future<InteractiveSession> session(String sessionId);
  Future<InteractiveSession> selectCharacter(
    String sessionId,
    String characterId,
  );
  Future<void> saveCustomization(
    String sessionId,
    Map<String, dynamic> attributes,
  );
  Future<InteractiveSession> start(String sessionId);
  Future<InteractiveSession> choose(
    String sessionId,
    String decisionId,
    String choiceId,
  );
  Future<InteractiveSession> restart(String sessionId);
}
