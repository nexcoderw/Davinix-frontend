import 'package:shared_preferences/shared_preferences.dart';

class ReadingProgressRepository {
  Future<void> _writes = Future.value();

  String _positionKey(String? accountId, String storyId, String chapterId) =>
      'reading_position_v1_${accountId ?? 'guest'}_${storyId}_$chapterId';

  String _chapterKey(String? accountId, String storyId) =>
      'reading_chapter_v1_${accountId ?? 'guest'}_$storyId';

  Future<double?> position(
    String? accountId,
    String storyId,
    String chapterId,
  ) async {
    await _writes;
    final preferences = await SharedPreferences.getInstance();
    return preferences
        .getDouble(_positionKey(accountId, storyId, chapterId))
        ?.clamp(0, 1);
  }

  Future<String?> lastChapter(String? accountId, String storyId) async {
    await _writes;
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_chapterKey(accountId, storyId));
  }

  Future<void> savePosition(
    String? accountId,
    String storyId,
    String chapterId,
    double position,
  ) => _queue((preferences) async {
    if (!await preferences.setDouble(
      _positionKey(accountId, storyId, chapterId),
      position.clamp(0, 1),
    )) {
      throw StateError('Reading position could not be saved');
    }
  });

  Future<void> saveLastChapter(
    String? accountId,
    String storyId,
    String chapterId,
  ) => _queue((preferences) async {
    if (!await preferences.setString(
      _chapterKey(accountId, storyId),
      chapterId,
    )) {
      throw StateError('Current chapter could not be saved');
    }
  });

  Future<void> _queue(
    Future<void> Function(SharedPreferences preferences) operation,
  ) {
    final write = _writes.then((_) async {
      final preferences = await SharedPreferences.getInstance();
      await operation(preferences);
    });
    _writes = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }
}
