import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../data/community_repository.dart';
import '../domain/community_models.dart';
import '../../movies/domain/entities/movie.dart';

final communityRepositoryProvider = Provider<CommunityRepository>(
  (ref) => CommunityRepository(ref.watch(apiClientProvider)),
);
final creatorProfileProvider = FutureProvider.family<CreatorProfile, String>(
  (ref, id) => ref.watch(communityRepositoryProvider).creator(id),
);
final creatorMoviesProvider = FutureProvider.family<List<Movie>, String>(
  (ref, id) => ref.watch(communityRepositoryProvider).creatorMovies(id),
);
final commentsProvider = FutureProvider.family<List<MovieComment>, String>(
  (ref, id) => ref.watch(communityRepositoryProvider).comments(id),
);
final reviewsProvider = FutureProvider.family<ReviewPage, String>(
  (ref, id) => ref.watch(communityRepositoryProvider).reviews(id),
);
final notificationsProvider = FutureProvider<List<CommunityNotification>>(
  (ref) => ref.watch(communityRepositoryProvider).notifications(),
);
final unreadNotificationsProvider = FutureProvider<int>(
  (ref) => ref.watch(communityRepositoryProvider).unreadCount(),
);
final notificationPreferencesProvider = FutureProvider<NotificationPreferences>(
  (ref) => ref.watch(communityRepositoryProvider).notificationPreferences(),
);
