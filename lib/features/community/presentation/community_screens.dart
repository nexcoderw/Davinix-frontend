import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_components.dart';
import '../domain/community_models.dart';
import 'community_providers.dart';
import 'community_widgets.dart';

class CreatorProfileScreen extends ConsumerWidget {
  const CreatorProfileScreen({required this.profileId, super.key});
  final String profileId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: const Text('Creator Profile'),
      actions: [
        IconButton(
          tooltip: 'Report profile',
          onPressed: () async {
            final report = await showReportContentDialog(context);
            if (report != null) {
              await ref
                  .read(communityRepositoryProvider)
                  .reportProfile(profileId, report);
            }
          },
          icon: const Icon(Icons.flag_outlined),
        ),
      ],
    ),
    body: ref
        .watch(creatorProfileProvider(profileId))
        .when(
          loading: () => const AppLoadingIndicator(label: 'Loading creator'),
          error: (_, _) => AppErrorState(
            message: 'Creator profile could not be loaded.',
            onRetry: () => ref.invalidate(creatorProfileProvider(profileId)),
          ),
          data: (profile) => ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              CreatorProfileHeader(profile: profile),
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
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Stat(label: 'Movies', value: profile.publishedMovieCount),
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.followers ? 'Followers' : 'Following')),
    body: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          TextField(
            controller: search,
            decoration: InputDecoration(
              labelText: 'Search',
              suffixIcon: IconButton(
                onPressed: () => setState(() {}),
                icon: const Icon(Icons.search),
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
                    return ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(name),
                      subtitle: Text('@$username'),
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Discussion')),
    body: Column(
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
                        itemCount: comments.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) => CommentCard(
                          comment: comments[index],
                          onReply: () =>
                              setState(() => replyingTo = comments[index].id),
                          onReport: () async {
                            final report = await showReportContentDialog(
                              context,
                            );
                            if (report != null) {
                              await ref
                                  .read(communityRepositoryProvider)
                                  .reportComment(comments[index].id, report);
                            }
                          },
                        ),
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
              IconButton(
                tooltip: 'Send',
                onPressed: submit,
                icon: const Icon(Icons.send, color: AppColors.lavender),
              ),
            ],
          ),
        ),
      ],
    ),
  );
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
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ratings & Reviews')),
    body: ref
        .watch(reviewsProvider(widget.movieId))
        .when(
          loading: () => const AppLoadingIndicator(),
          error: (_, _) =>
              const AppErrorState(message: 'Reviews could not be loaded.'),
          data: (page) => ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                '${page.average.toStringAsFixed(1)} ★',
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
                decoration: const InputDecoration(labelText: 'Optional review'),
              ),
              PrimaryButton(label: 'Save rating', onPressed: submit),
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

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(
      title: const Text('Notifications'),
      actions: [
        TextButton(
          onPressed: () async {
            await ref.read(communityRepositoryProvider).markAllRead();
            ref.invalidate(notificationsProvider);
            ref.invalidate(unreadNotificationsProvider);
          },
          child: const Text('Read all'),
        ),
      ],
    ),
    body: ref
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
                      const SizedBox(height: AppSpacing.sm),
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
