import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../data/community_repository.dart';
import '../domain/community_models.dart';
import '../../movies/domain/entities/movie.dart';
import '../../writing/domain/text_story.dart';

final communityRepositoryProvider = Provider<CommunityRepository>(
  (ref) => CommunityRepository(ref.watch(apiClientProvider)),
);
final creatorProfileProvider = FutureProvider.family<CreatorProfile, String>(
  (ref, id) => ref.watch(communityRepositoryProvider).creator(id),
);
final creatorsProvider = FutureProvider.family<List<CreatorProfile>, String>((
  ref,
  search,
) {
  ref.watch(authControllerProvider.select((state) => state.user?.id));
  return ref.watch(communityRepositoryProvider).creators(search: search);
});
final myCreatorProfileProvider = FutureProvider<CreatorProfile>(
  (ref) => ref.watch(communityRepositoryProvider).myCreatorProfile(),
);
final creatorMoviesProvider = FutureProvider.family<List<Movie>, String>(
  (ref, id) => ref.watch(communityRepositoryProvider).creatorMovies(id),
);
final creatorStoriesProvider = FutureProvider.family<List<TextStory>, String>(
  (ref, id) => ref.watch(communityRepositoryProvider).creatorStories(id),
);
final storyReactionProvider = FutureProvider.family<StoryReaction, String>((
  ref,
  id,
) {
  ref.watch(authControllerProvider.select((state) => state.user?.id));
  return ref.watch(communityRepositoryProvider).storyReaction(id);
});
final storyCommentsProvider = FutureProvider.family<List<StoryComment>, String>(
  (ref, id) => ref.watch(communityRepositoryProvider).storyComments(id),
);
final conversationsProvider = FutureProvider<List<DirectConversation>>(
  (ref) => ref.watch(communityRepositoryProvider).conversations(),
);
final messagesProvider = FutureProvider.family<List<DirectMessage>, String>(
  (ref, id) => ref.watch(communityRepositoryProvider).messages(id),
);
final commentsProvider = FutureProvider.family<List<MovieComment>, String>(
  (ref, id) => ref.watch(communityRepositoryProvider).comments(id),
);
final reviewsProvider = FutureProvider.family<ReviewPage, String>(
  (ref, id) => ref.watch(communityRepositoryProvider).reviews(id),
);
final notificationsProvider = FutureProvider<List<CommunityNotification>>((
  ref,
) {
  ref.watch(authControllerProvider.select((state) => state.user?.id));
  return ref.watch(communityRepositoryProvider).notifications();
});
final unreadNotificationsProvider = FutureProvider<int>((ref) {
  ref.watch(authControllerProvider.select((state) => state.user?.id));
  return ref.watch(communityRepositoryProvider).unreadCount();
});
final notificationPreferencesProvider = FutureProvider<NotificationPreferences>(
  (ref) => ref.watch(communityRepositoryProvider).notificationPreferences(),
);
