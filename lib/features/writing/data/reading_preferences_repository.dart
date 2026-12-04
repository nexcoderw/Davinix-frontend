import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/reading_preferences.dart';

class ReadingPreferencesRepository {
  Future<void> _writes = Future.value();

  String _key(String? accountId) =>
      'reading_preferences_v1_${accountId ?? 'guest'}';

  Future<ReadingPreferences?> load(String? accountId) async {
    await _writes;
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_key(accountId));
    if (encoded == null) return null;
    try {
      return ReadingPreferences.fromJson(
        jsonDecode(encoded) as Map<String, dynamic>,
      );
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  Future<void> save(String? accountId, ReadingPreferences readingPreferences) =>
      _queue((preferences) async {
        if (!await preferences.setString(
          _key(accountId),
          jsonEncode(readingPreferences.toJson()),
        )) {
          throw StateError('Reading preferences could not be saved');
        }
      });

  Future<void> reset(String? accountId) => _queue((preferences) async {
    if (!await preferences.remove(_key(accountId))) {
      throw StateError('Reading preferences could not be reset');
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
