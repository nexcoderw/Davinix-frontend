import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../authentication/presentation/providers/auth_providers.dart';
import '../data/story_repository.dart';
import '../domain/text_story.dart';
import '../data/reading_history_repository.dart';
import '../data/reading_preferences_repository.dart';
import '../data/reading_progress_repository.dart';

final readingHistoryRepositoryProvider = Provider(
  (ref) => ReadingHistoryRepository(),
);
final readingPreferencesRepositoryProvider = Provider(
  (ref) => ReadingPreferencesRepository(),
);
final readingProgressRepositoryProvider = Provider(
  (ref) => ReadingProgressRepository(),
);
final openedStoriesProvider = FutureProvider<Set<String>>((ref) {
  final account = ref.watch(
    authControllerProvider.select((value) => value.user?.id),
  );
  return ref.watch(readingHistoryRepositoryProvider).opened(account);
});

final storyRepositoryProvider = Provider<StoryRepository>(
  (ref) => StoryRepository(ref.watch(apiClientProvider)),
);

final storiesProvider = FutureProvider<List<TextStory>>(
  (ref) => ref.watch(storyRepositoryProvider).stories(),
);

final publicStoriesProvider = FutureProvider<List<TextStory>>(
  (ref) => ref.watch(storyRepositoryProvider).publicStories(),
);

final publicStoryProvider = FutureProvider.family<TextStory, String>(
  (ref, storyId) => ref.watch(storyRepositoryProvider).publicStory(storyId),
);

final storyProvider = FutureProvider.family<TextStory, String>(
  (ref, storyId) => ref.watch(storyRepositoryProvider).story(storyId),
);
