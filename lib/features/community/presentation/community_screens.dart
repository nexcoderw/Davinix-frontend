export 'screens/notifications_screen.dart';
import 'dart:async';

import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/widgets/app_components.dart';
import '../../../core/widgets/feedback/primary_toast.dart';
import '../../../core/widgets/layouts/responsive_layout.dart';
import '../domain/community_models.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../../movies/presentation/providers/movie_providers.dart';
import 'community_providers.dart';
import 'community_widgets.dart';
import 'widgets/community_member_card.dart';

class _CommunityScaffold extends StatelessWidget {
  const _CommunityScaffold({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: CinematicBackground(
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => AppConstrainedContent(
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppResponsive.horizontalPadding(constraints.maxWidth),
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
      ),
    ),
  );
}

class CreatorProfileScreen extends ConsumerWidget {
  const CreatorProfileScreen({required this.profileId, super.key});
  final String profileId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewerId = ref.watch(authControllerProvider).user?.id;
    return _CommunityScaffold(
      title: 'Member Profile',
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
                if (viewerId != profile.userId) ...[
                  FollowButton(
                    following: profile.isFollowing,
                    onPressed: () async {
                      if (!await requireAuthentication(
                        context,
                        ref,
                        action: 'follow members',
                      )) {
                        return;
                      }
                      try {
                        final repository = ref.read(
                          communityRepositoryProvider,
                        );
                        profile.isFollowing
                            ? await repository.unfollow(profile.id)
                            : await repository.follow(profile.id);
                        ref.invalidate(creatorProfileProvider(profileId));
                      } catch (_) {
                        if (context.mounted) {
                          showAppToast(
                            context,
                            message: 'Follow status could not be updated.',
                            variant: AppToastVariant.error,
                          );
                        }
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryButton(
                    label: 'Message ${profile.displayName}',
                    onPressed: () async {
                      if (!await requireAuthentication(
                        context,
                        ref,
                        action: 'message members',
                      )) {
                        return;
                      }
                      try {
                        final conversation = await ref
                            .read(communityRepositoryProvider)
                            .startConversation(profile.userId);
                        if (context.mounted) {
                          context.push('/messages/${conversation.id}');
                        }
                      } catch (_) {
                        if (context.mounted) {
                          showAppToast(
                            context,
                            message:
                                'A private conversation requires mutual follows.',
                            variant: AppToastVariant.warning,
                          );
                        }
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryButton(
                    label: 'Report Profile',
                    icon: AppIcons.flagOutlined,
                    onPressed: () async {
                      if (!await requireAuthentication(
                        context,
                        ref,
                        action: 'report a profile',
                      )) {
                        return;
                      }
                      if (!context.mounted) return;
                      final report = await showReportContentDialog(context);
                      if (report == null || !context.mounted) return;
                      try {
                        await ref
                            .read(communityRepositoryProvider)
                            .reportProfile(profileId, report);
                        if (context.mounted) {
                          showAppToast(
                            context,
                            message: 'Profile report submitted.',
                            variant: AppToastVariant.success,
                          );
                        }
                      } catch (_) {
                        if (context.mounted) {
                          showAppToast(
                            context,
                            message: 'Profile report could not be submitted.',
                            variant: AppToastVariant.error,
                          );
                        }
                      }
                    },
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                SecondaryButton(
                  label: 'Share Profile',
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: '/creators/${profile.id}'),
                    );
                    if (context.mounted) {
                      showAppToast(
                        context,
                        message: 'Profile link copied.',
                        variant: AppToastVariant.success,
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
                                        leading: AppIcon(
                                          AppIcons.menuBookOutlined,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.primary,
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
  Timer? debounce;
  late Future<List<Object>> results;

  Future<List<Object>> load() => widget.followers
      ? ref
            .read(communityRepositoryProvider)
            .followers(widget.profileId, search: search.text)
      : ref
            .read(communityRepositoryProvider)
            .following(widget.profileId, search: search.text);

  @override
  void initState() {
    super.initState();
    results = load();
  }

  void searchChanged(String _) {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => results = load());
    });
  }

  @override
  void dispose() {
    debounce?.cancel();
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _CommunityScaffold(
    title: widget.followers ? 'Followers' : 'Following',
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          AppSearchField(
            controller: search,
            label: widget.followers ? 'Search followers' : 'Search following',
            onChanged: searchChanged,
            onSubmitted: (_) {
              debounce?.cancel();
              setState(() => results = load());
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: FutureBuilder<List<Object>>(
              future: results,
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
                      leading: CommunityAvatar(
                        name: name,
                        avatarUrl: avatarUrl,
                        size: 52,
                      ),
                      title: Text(
                        name,
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      subtitle: Text('@$username'),
                      trailing: AppIcon(
                        AppIcons.chevronRight,
                        color: Theme.of(context).colorScheme.primary,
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
                              Divider(color: context.appColors.border),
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
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: context.appColors.primaryButton,
                  ),
                  child: IconButton(
                    tooltip: 'Send',
                    onPressed: submit,
                    icon: AppIcon(
                      AppIcons.arrowUpward,
                      color: context.appColors.onPrimaryButton,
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
