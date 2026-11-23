import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_components.dart';
import '../domain/community_models.dart';
import '../../movies/presentation/providers/movie_providers.dart';
import 'community_providers.dart';
import 'community_widgets.dart';

class _CommunityScaffold extends StatelessWidget {
  const _CommunityScaffold({
    required this.title,
    required this.child,
    this.action,
  });
  final String title;
  final Widget child;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: CinematicBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.sm,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                  ?action,
                  IconButton(
                    tooltip: 'Close',
                    iconSize: 34,
                    onPressed: () => Navigator.of(context).canPop()
                        ? Navigator.of(context).pop()
                        : context.go('/'),
                    icon: const AppIcon(AppIcons.close),
                  ),
                ],
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    ),
  );
}

class CreatorProfileScreen extends ConsumerWidget {
  const CreatorProfileScreen({required this.profileId, super.key});
  final String profileId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => _CommunityScaffold(
    title: 'Member Profile',
    action: IconButton(
      tooltip: 'Report profile',
      onPressed: () async {
        final report = await showReportContentDialog(context);
        if (report != null) {
          await ref
              .read(communityRepositoryProvider)
              .reportProfile(profileId, report);
        }
      },
      icon: const AppIcon(AppIcons.flagOutlined),
    ),
    child: ref
        .watch(creatorProfileProvider(profileId))
        .when(
          loading: () => const AppLoadingIndicator(label: 'Loading profile'),
          error: (_, _) => AppErrorState(
            message: 'This profile could not be loaded.',
            onRetry: () => ref.invalidate(creatorProfileProvider(profileId)),
          ),
          data: (profile) => ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              CreatorProfileHeader(profile: profile),
              const SizedBox(height: AppSpacing.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Stat(label: 'Stories', value: profile.publishedStoryCount),
                  InkWell(
                    onTap: () =>
                        context.push('/creators/${profile.id}/followers'),
                    child: _Stat(
                      label: 'Followers',
                      value: profile.followerCount,
                    ),
                  ),
                  InkWell(
                    onTap: () =>
                        context.push('/creators/${profile.id}/following'),
                    child: _Stat(
                      label: 'Following',
                      value: profile.followingCount,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              FollowButton(
                following: profile.isFollowing,
                onPressed: () async {
                  final repository = ref.read(communityRepositoryProvider);
                  profile.isFollowing
                      ? await repository.unfollow(profile.id)
                      : await repository.follow(profile.id);
                  ref.invalidate(creatorProfileProvider(profileId));
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                label: 'Message ${profile.displayName}',
                onPressed: () async {
                  final conversation = await ref
                      .read(communityRepositoryProvider)
                      .startConversation(profile.userId);
                  if (context.mounted) {
                    context.push('/messages/${conversation.id}');
                  }
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                label: 'Share Profile',
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(text: '/creators/${profile.id}'),
                  );
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profile link copied.')),
                    );
                  }
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Published Stories',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              ref
                  .watch(creatorStoriesProvider(profile.id))
                  .when(
                    loading: () =>
                        const AppLoadingIndicator(label: 'Loading stories'),
                    error: (_, _) => AppErrorState(
                      message: 'Published stories could not be loaded.',
                      onRetry: () =>
                          ref.invalidate(creatorStoriesProvider(profile.id)),
                    ),
                    data: (stories) => stories.isEmpty
                        ? const AppEmptyState(
                            title: 'No published stories',
                            message: 'Published work will appear here.',
                          )
                        : Column(
                            children: stories
                                .map(
                                  (story) => Card(
                                    child: ListTile(
                                      leading: const AppIcon(
                                        AppIcons.menuBookOutlined,
                                        color: AppColors.lavender,
                                      ),
                                      title: Text(story.title),
                                      subtitle: Text(
                                        '${story.chapters.length} chapter${story.chapters.length == 1 ? '' : 's'}',
                                      ),
                                      trailing: const AppIcon(
                                        AppIcons.chevronRight,
                                      ),
                                      onTap: () => context.push(
                                        '/stories/${story.id}/read',
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
            ],
          ),
        ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text('$value', style: Theme.of(context).textTheme.headlineSmall),
      Text(label),
    ],
  );
}

class FollowListScreen extends ConsumerStatefulWidget {
  const FollowListScreen({
    required this.profileId,
    required this.followers,
    super.key,
  });
  final String profileId;
  final bool followers;
  @override
  ConsumerState<FollowListScreen> createState() => _FollowListState();
}

class _FollowListState extends ConsumerState<FollowListScreen> {
  final search = TextEditingController();
  Future<List<Object>> load() => widget.followers
      ? ref
            .read(communityRepositoryProvider)
            .followers(widget.profileId, search: search.text)
      : ref
            .read(communityRepositoryProvider)
            .following(widget.profileId, search: search.text);
  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _CommunityScaffold(
    title: 'Followers / Following',
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          TextField(
            controller: search,
            decoration: InputDecoration(
              labelText: 'Search',
              suffixIcon: IconButton(
                onPressed: () => setState(() {}),
                icon: const AppIcon(AppIcons.search),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: FutureBuilder<List<Object>>(
              future: load(),
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const AppLoadingIndicator();
                }
                if (snapshot.hasError) {
                  return const AppErrorState(
                    message: 'This list could not be loaded.',
                  );
                }
                final values = snapshot.data ?? [];
                if (values.isEmpty) {
                  return const AppEmptyState(
                    title: 'No people yet',
                    message: 'This list is currently empty.',
                  );
                }
                return ListView.builder(
                  itemCount: values.length,
                  itemBuilder: (context, index) {
                    final value = values[index];
                    final name = value is CreatorProfile
                        ? value.displayName
                        : (value as CommunityAuthor).displayName;
                    final username = value is CreatorProfile
                        ? value.username
                        : (value as CommunityAuthor).username;
                    final avatarUrl = value is CreatorProfile
                        ? value.avatarUrl
                        : (value as CommunityAuthor).avatarUrl;
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      leading: Container(
                        width: 64,
                        height: 64,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surfaceElevated,
                          border: Border.all(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                        child: ClipOval(
                          child: avatarUrl == null
                              ? _InitialAvatar(name: name)
                              : Image.network(
                                  avatarUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) =>
                                      _InitialAvatar(name: name),
                                ),
                        ),
                      ),
                      title: Text(
                        name,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      subtitle: Text('@$username'),
                      trailing: const AppIcon(
                        AppIcons.chevronRight,
                        color: AppColors.lavender,
                      ),
                      onTap: value is CreatorProfile
                          ? () => context.push('/creators/${value.id}')
                          : null,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}

class MovieCommentsScreen extends ConsumerStatefulWidget {
  const MovieCommentsScreen({required this.movieId, super.key});
  final String movieId;
  @override
  ConsumerState<MovieCommentsScreen> createState() => _CommentsState();
}

class _CommentsState extends ConsumerState<MovieCommentsScreen> {
  final composer = TextEditingController();
  String? replyingTo;
  Future<void> submit() async {
    if (composer.text.trim().isEmpty) return;
    await ref
        .read(communityRepositoryProvider)
        .addComment(widget.movieId, composer.text.trim(), parentId: replyingTo);
    composer.clear();
    replyingTo = null;
    ref.invalidate(commentsProvider(widget.movieId));
  }

  @override
  void dispose() {
    composer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _CommunityScaffold(
      title: 'Comments & Reviews',
      child: Column(
        children: [
          Expanded(
            child: ref
                .watch(commentsProvider(widget.movieId))
                .when(
                  loading: () => const AppLoadingIndicator(),
                  error: (_, _) => const AppErrorState(
                    message: 'Comments could not be loaded.',
                  ),
                  data: (comments) => comments.isEmpty
                      ? const AppEmptyState(
                          title: 'Start the conversation',
                          message: 'Be the first to comment on this movie.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          itemCount: comments.length + 1,
                          separatorBuilder: (_, _) =>
                              const Divider(color: AppColors.surfaceElevated),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return Text(
                                'Comments (${comments.length})',
                                style: Theme.of(context).textTheme.displaySmall,
                              );
                            }
                            final comment = comments[index - 1];
                            return CommentCard(
                              comment: comment,
                              onReply: () =>
                                  setState(() => replyingTo = comment.id),
                              onReport: () async {
                                final report = await showReportContentDialog(
                                  context,
                                );
                                if (report != null) {
                                  await ref
                                      .read(communityRepositoryProvider)
                                      .reportComment(comment.id, report);
                                }
                              },
                            );
                          },
                        ),
                ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: composer,
                    maxLength: 2000,
                    decoration: InputDecoration(
                      labelText: replyingTo == null
                          ? 'Add a comment'
                          : 'Write a reply',
                    ),
                  ),
                ),
                Container(
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                  ),
                  child: IconButton(
                    tooltip: 'Send',
                    onPressed: submit,
                    icon: const AppIcon(
                      AppIcons.arrowUpward,
                      color: AppColors.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MovieReviewsScreen extends ConsumerStatefulWidget {
  const MovieReviewsScreen({required this.movieId, super.key});
  final String movieId;
  @override
  ConsumerState<MovieReviewsScreen> createState() => _ReviewsState();
}

class _ReviewsState extends ConsumerState<MovieReviewsScreen> {
  int rating = 0;
  final review = TextEditingController();
  Future<void> submit() async {
    if (rating == 0) return;
    await ref
        .read(communityRepositoryProvider)
        .saveReview(widget.movieId, rating, review.text.trim());
    review.clear();
    ref.invalidate(reviewsProvider(widget.movieId));
  }

  @override
  void dispose() {
    review.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final movie = ref.watch(movieProvider(widget.movieId));
    return _CommunityScaffold(
      title: 'Movie Ratings',
      child: ref
          .watch(reviewsProvider(widget.movieId))
          .when(
            loading: () => const AppLoadingIndicator(),
            error: (_, _) =>
                const AppErrorState(message: 'Reviews could not be loaded.'),
            data: (page) => ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text(
                  'Rate This Movie',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                movie.when(
                  loading: () => const AspectRatio(
                    aspectRatio: .82,
                    child: AppLoadingIndicator(label: 'Loading movie'),
                  ),
                  error: (_, _) => const AspectRatio(
                    aspectRatio: .82,
                    child: CinematicArtwork(
                      icon: AppIcons.movieOutlined,
                      semanticLabel: 'Movie artwork unavailable',
                    ),
                  ),
                  data: (value) => MoviePosterCard(
                    title: value.title,
                    imageUrl: value.posterUrl,
                    subtitle: value.metadata,
                    onTap: () => context.push('/movies/${value.id}'),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  '${page.average.toStringAsFixed(1)} out of 5',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall,
                ),
                Text('${page.count} ratings', textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.md),
                StarRatingInput(
                  value: rating,
                  onChanged: (value) => setState(() => rating = value),
                ),
                TextField(
                  controller: review,
                  maxLength: 4000,
                  minLines: 4,
                  maxLines: 7,
                  decoration: const InputDecoration(
                    hintText: 'Share your thoughts…',
                  ),
                ),
                PrimaryButton(label: 'Submit Review', onPressed: submit),
                const SizedBox(height: AppSpacing.lg),
                if (page.reviews.isEmpty)
                  const AppEmptyState(
                    title: 'No reviews yet',
                    message: 'Share the first rating for this movie.',
                  )
                else
                  ...page.reviews.map(
                    (value) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ReviewCard(
                        review: value,
                        onReport: () async {
                          final report = await showReportContentDialog(context);
                          if (report != null) {
                            await ref
                                .read(communityRepositoryProvider)
                                .reportReview(value.id, report);
                          }
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.name});
  final String name;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(color: AppColors.surfaceElevated),
    child: Center(
      child: Text(
        name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
    ),
  );
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => _CommunityScaffold(
    title: 'Notifications',
    action: TextButton(
      onPressed: () async {
        await ref.read(communityRepositoryProvider).markAllRead();
        ref.invalidate(notificationsProvider);
        ref.invalidate(unreadNotificationsProvider);
      },
      child: const Text('Read all'),
    ),
    child: ref
        .watch(notificationsProvider)
        .when(
          loading: () => const AppLoadingIndicator(),
          error: (_, _) => const AppErrorState(
            message: 'Notifications could not be loaded.',
          ),
          data: (items) => items.isEmpty
              ? const AppEmptyState(
                  title: 'You are all caught up',
                  message:
                      'New followers, replies, and publication updates appear here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const Divider(color: AppColors.surfaceElevated),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return NotificationTile(
                      notification: item,
                      onTap: () async {
                        await ref
                            .read(communityRepositoryProvider)
                            .markRead(item.id);
                        ref.invalidate(notificationsProvider);
                        ref.invalidate(unreadNotificationsProvider);
                        if (context.mounted &&
                            item.destinationPath.isNotEmpty) {
                          context.push(item.destinationPath);
                        }
                      },
                    );
                  },
                ),
        ),
  );
}

class CreatorProfileManagerScreen extends ConsumerStatefulWidget {
  const CreatorProfileManagerScreen({super.key});
  @override
  ConsumerState<CreatorProfileManagerScreen> createState() =>
      _CreatorProfileManagerState();
}

class _CreatorProfileManagerState
    extends ConsumerState<CreatorProfileManagerScreen> {
  final biography = TextEditingController(), region = TextEditingController();
  CreatorProfile? profile;
  String? error;
  bool loading = true;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final value = await ref
          .read(communityRepositoryProvider)
          .myCreatorProfile();
      biography.text = value.biography;
      region.text = value.publicRegion;
      setState(() {
        profile = value;
        loading = false;
      });
    } catch (_) {
      setState(() {
        error = 'Creator profile management is available to creator accounts.';
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Manage Creator Profile')),
    body: loading
        ? const AppLoadingIndicator()
        : error != null
        ? AppErrorState(message: error!)
        : ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              CreatorProfileHeader(profile: profile!),
              AppTextField(controller: biography, label: 'Biography'),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: region,
                label: 'Public region (optional)',
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: 'Save public profile',
                onPressed: () async {
                  final value = await ref
                      .read(communityRepositoryProvider)
                      .updateMyProfile({
                        'biography': biography.text.trim(),
                        'public_region': region.text.trim(),
                      });
                  setState(() => profile = value);
                },
              ),
              TextButton(
                onPressed: () => context.push('/creators/${profile!.id}'),
                child: const Text('View public profile'),
              ),
            ],
          ),
  );
}
