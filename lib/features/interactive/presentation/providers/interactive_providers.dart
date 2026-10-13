import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/repositories/api_interactive_repository.dart';
import '../../domain/entities/interactive_story.dart';
import '../../domain/repositories/interactive_repository.dart';

final interactiveRepositoryProvider = Provider<InteractiveRepository>(
  (ref) => ApiInteractiveRepository(ref.watch(apiClientProvider)),
);
final interactiveStoryProvider =
    FutureProvider.family<InteractiveStory, String>(
      (ref, movieId) =>
          ref.watch(interactiveRepositoryProvider).storyForMovie(movieId),
    );
final interactiveStoryProviderById =
    FutureProvider.family<InteractiveStory, String>(
      (ref, storyId) => ref.watch(interactiveRepositoryProvider).story(storyId),
    );
final interactiveSessionProvider =
    FutureProvider.family<InteractiveSession, String>(
      (ref, sessionId) =>
          ref.watch(interactiveRepositoryProvider).session(sessionId),
    );
