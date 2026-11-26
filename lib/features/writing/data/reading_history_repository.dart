import 'package:shared_preferences/shared_preferences.dart';

/// Local opened-story history, isolated by account and kept off public profiles.
class ReadingHistoryRepository {
  Future<void> _writes = Future.value();
  String _key(String? account) => 'opened_stories_v1_${account ?? 'guest'}';

  Future<Set<String>> opened(String? account) async {
    final preferences = await SharedPreferences.getInstance();
    return (preferences.getStringList(_key(account)) ?? []).toSet();
  }

  Future<void> markOpened(String? account, String storyId) {
    final write = _writes.then((_) async {
      final preferences = await SharedPreferences.getInstance();
      final stories = (preferences.getStringList(_key(account)) ?? []).toSet();
      stories.add(storyId);
      if (!await preferences.setStringList(_key(account), stories.toList())) {
        throw StateError('Reading history could not be saved');
      }
    });
    _writes = write.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return write;
  }
}
