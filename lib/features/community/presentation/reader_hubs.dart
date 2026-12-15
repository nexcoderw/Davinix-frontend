import 'dart:async';

import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/widgets/app_components.dart';
import '../../../core/widgets/feedback/primary_toast.dart';
import '../../../core/widgets/navigation/brand_top_bar.dart';
import '../../../core/widgets/motion/app_reveal.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../../writing/domain/text_story.dart';
import '../../writing/presentation/story_providers.dart';
import '../../writing/presentation/widgets/story_grid.dart';
import '../domain/community_models.dart';
import 'community_providers.dart';
import 'widgets/community_member_card.dart';
import 'widgets/conversation_components.dart';

class StoriesScreen extends ConsumerStatefulWidget {
  const StoriesScreen({super.key});

  @override
  ConsumerState<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends ConsumerState<StoriesScreen> {
  final search = TextEditingController();
  String query = '';
  String? genre;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void clearFilters() {
    search.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      query = '';
      genre = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stories = ref.watch(publicStoriesProvider);
    final content = stories.when(
      data: _storySlivers,
      error: (_, _) => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppErrorState(
            message: 'Published stories could not be loaded.',
            onRetry: () => ref.invalidate(publicStoriesProvider),
          ),
        ),
      ],
      loading: () => const [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppStoryLayout.pageInset,
              AppSpacing.lg,
              AppStoryLayout.pageInset,
              AppSpacing.xxl,
            ),
            child: StoryGridSkeleton(),
          ),
        ),
      ],
    );
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(publicStoriesProvider.future),
          child: CustomScrollView(
            key: const PageStorageKey('story-library-scroll'),
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(child: _StoryLibraryHeader()),
              ...content,
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _storySlivers(List<TextStory> stories) {
    if (stories.isEmpty) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppEmptyState(
            title: 'No published stories yet',
            message: 'New community stories will appear here.',
          ),
        ),
      ];
    }

    final genres = <String>[];
    final genreKeys = <String>{};
    for (final story in stories) {
      final value = story.genreName.trim();
      if (value.isNotEmpty && genreKeys.add(value.toLowerCase())) {
        genres.add(value);
      }
    }
    genres.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));

    final normalizedQuery = query.trim().toLowerCase();
    final filtered = stories.where((story) {
      final matchesGenre =
          genre == null ||
          story.genreName.trim().toLowerCase() == genre!.toLowerCase();
      final matchesQuery =
          normalizedQuery.isEmpty ||
          story.title.toLowerCase().contains(normalizedQuery) ||
          story.ownerName.toLowerCase().contains(normalizedQuery) ||
          story.genreName.toLowerCase().contains(normalizedQuery);
      return matchesGenre && matchesQuery;
    }).toList();

    return [
      SliverToBoxAdapter(
        child: _StoryDiscoveryControls(
          controller: search,
          query: query,
          genres: genres,
          selectedGenre: genre,
          resultCount: filtered.length,
          onQueryChanged: (value) => setState(() => query = value),
          onGenreSelected: (value) => setState(() => genre = value),
        ),
      ),
      if (filtered.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: AppEmptyState(
            title: 'No stories match',
            message: 'Try another title, author, or genre.',
            actionLabel: 'Clear filters',
            onAction: clearFilters,
          ),
        )
      else
        StorySliverGrid(stories: filtered),
    ];
  }
}

class _StoryLibraryHeader extends StatelessWidget {
  const _StoryLibraryHeader();

  @override
  Widget build(BuildContext context) => _StoryLibrarySection(
    padding: const EdgeInsets.fromLTRB(
      AppStoryLayout.pageInset,
      AppSpacing.md,
      AppStoryLayout.pageInset,
      0,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Discover stories',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          'Every story opens a new world.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: context.appColors.secondaryText,
          ),
        ),
      ],
    ),
  );
}

class _StoryDiscoveryControls extends StatelessWidget {
  const _StoryDiscoveryControls({
    required this.controller,
    required this.query,
    required this.genres,
    required this.selectedGenre,
    required this.resultCount,
    required this.onQueryChanged,
    required this.onGenreSelected,
  });

  final TextEditingController controller;
  final String query;
  final List<String> genres;
  final String? selectedGenre;
  final int resultCount;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String?> onGenreSelected;

  @override
  Widget build(BuildContext context) => _StoryLibrarySection(
    padding: const EdgeInsets.fromLTRB(
      AppStoryLayout.pageInset,
      AppSpacing.md,
      AppStoryLayout.pageInset,
      AppSpacing.md,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSearchField(
          controller: controller,
          label: 'Filter loaded stories',
          hint: 'Title, author, or genre',
          onChanged: onQueryChanged,
          onSubmitted: (_) => FocusScope.of(context).unfocus(),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Search applies to the published stories currently loaded.',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: context.appColors.mutedText),
        ),
        if (genres.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: AppSizes.minTouchTarget,
            child: ListView.separated(
              key: const ValueKey('story-genre-filter'),
              scrollDirection: Axis.horizontal,
              itemCount: genres.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) {
                final value = index == 0 ? null : genres[index - 1];
                final selected = value == selectedGenre;
                return ChoiceChip(
                  key: ValueKey('story-genre-${value ?? 'all'}'),
                  label: Text(value ?? 'All'),
                  selected: selected,
                  onSelected: (_) => onGenreSelected(value),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(
          query.isEmpty && selectedGenre == null
              ? 'All published stories'
              : '$resultCount ${resultCount == 1 ? 'story' : 'stories'} found',
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    ),
  );
}

class _StoryLibrarySection extends StatelessWidget {
  const _StoryLibrarySection({required this.child, required this.padding});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppStoryLayout.gridMaxWidth,
        ),
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}

class CommunitiesScreen extends ConsumerStatefulWidget {
  const CommunitiesScreen({super.key});

  @override
  ConsumerState<CommunitiesScreen> createState() => _CommunitiesScreenState();
}

class _CommunitiesScreenState extends ConsumerState<CommunitiesScreen> {
  final search = TextEditingController();
  Timer? debounce;
  String query = '';
  int tab = 0;
  final Set<String> pendingFollows = {};
  final Map<String, bool> followOverrides = {};

  @override
  void dispose() {
    debounce?.cancel();
    search.dispose();
    super.dispose();
  }

  void searchChanged(String value) {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      setState(() {
        query = value.trim();
        if (query.isNotEmpty) tab = 1;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final stories = ref.watch(publicStoriesProvider);
    final members = ref.watch(creatorsProvider(query));
    final authenticated = ref.watch(authControllerProvider).user != null;
    final conversations = authenticated
        ? ref.watch(conversationsProvider)
        : const AsyncValue<List<DirectConversation>>.data([]);
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              ref.refresh(publicStoriesProvider.future),
              ref.refresh(creatorsProvider(query).future),
              if (authenticated) ref.refresh(conversationsProvider.future),
            ]);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xxl,
            ),
            children: [
              _CommunityHeader(authenticated: authenticated),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Community',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                'Find your people. Share your stories.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: context.appColors.secondaryText,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppSearchField(
                controller: search,
                label: 'Search members',
                hint: 'Search writers and readers…',
                onChanged: searchChanged,
                onSubmitted: (value) {
                  debounce?.cancel();
                  setState(() {
                    query = value.trim();
                    tab = 1;
                  });
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              _CommunityTabs(
                selected: tab,
                showMessages: authenticated,
                onSelected: (value) => setState(() => tab = value),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (tab == 0) ...[
                stories.when(
                  loading: () => const AppLoadingIndicator(
                    label: 'Loading featured story',
                  ),
                  error: (_, _) => AppErrorState(
                    message: 'The featured story could not be loaded.',
                    onRetry: () => ref.invalidate(publicStoriesProvider),
                  ),
                  data: (items) => items.isEmpty
                      ? const AppEmptyState(
                          title: 'No featured story yet',
                          message: 'Published stories will appear here.',
                        )
                      : AppReveal(
                          child: _FeaturedCommunityStory(story: items.first),
                        ),
                ),
                const SizedBox(height: AppSpacing.md),
                members.when(
                  loading: () => const AppLoadingIndicator(
                    label: 'Finding community members',
                  ),
                  error: (_, _) => AppErrorState(
                    message: 'Community members could not be loaded.',
                    onRetry: () => ref.invalidate(creatorsProvider(query)),
                  ),
                  data: (items) => _MemberPanel(
                    members: items.take(4).toList(),
                    onViewAll: () => setState(() => tab = 1),
                    onFollow: follow,
                    pendingFollows: pendingFollows,
                    followOverrides: followOverrides,
                  ),
                ),
              ] else if (tab == 1)
                members.when(
                  loading: () =>
                      const AppLoadingIndicator(label: 'Searching members'),
                  error: (_, _) => AppErrorState(
                    message: 'Community members could not be loaded.',
                    onRetry: () => ref.invalidate(creatorsProvider(query)),
                  ),
                  data: (items) => items.isEmpty
                      ? AppEmptyState(
                          title: 'No members found',
                          message: query.isEmpty
                              ? 'New community members will appear here.'
                              : 'Try a different name or username.',
                        )
                      : _MemberPanel(
                          members: items,
                          onFollow: follow,
                          pendingFollows: pendingFollows,
                          followOverrides: followOverrides,
                        ),
                )
              else
                _ConversationPanel(conversations: conversations),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> follow(CreatorProfile profile) async {
    if (pendingFollows.contains(profile.id)) return;
    if (!await requireAuthentication(context, ref, action: 'follow members')) {
      return;
    }
    final current = followOverrides[profile.id] ?? profile.isFollowing;
    setState(() {
      pendingFollows.add(profile.id);
      followOverrides[profile.id] = !current;
    });
    final repository = ref.read(communityRepositoryProvider);
    try {
      current
          ? await repository.unfollow(profile.id)
          : await repository.follow(profile.id);
      ref.invalidate(creatorsProvider(query));
      ref.invalidate(creatorProfileProvider(profile.id));
    } catch (_) {
      if (!mounted) return;
      setState(() => followOverrides[profile.id] = current);
      showAppToast(
        context,
        message: 'Follow status could not be updated. Try again.',
        variant: AppToastVariant.error,
      );
    } finally {
      if (mounted) setState(() => pendingFollows.remove(profile.id));
    }
  }
}

class _CommunityHeader extends ConsumerWidget {
  const _CommunityHeader({required this.authenticated});
  final bool authenticated;
  @override
  Widget build(BuildContext context, WidgetRef ref) => BrandTopBar(
    avatarUrl: ref.watch(authControllerProvider).user?.avatarUrl ?? '',
    displayName: ref.watch(authControllerProvider).user?.displayName ?? '',
    signedIn: authenticated,
    onHome: () => context.go('/'),
    onAction: () => context.push(authenticated ? '/profile' : '/login'),
  );
}

class _CommunityTabs extends StatelessWidget {
  const _CommunityTabs({
    required this.selected,
    required this.showMessages,
    required this.onSelected,
  });
  final int selected;
  final bool showMessages;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border(bottom: BorderSide(color: context.appColors.border)),
    ),
    child: Row(
      children: [
        _CommunityTab(
          label: 'For You',
          selected: selected == 0,
          onTap: () => onSelected(0),
        ),
        if (showMessages)
          _CommunityTab(
            label: 'Messages',
            selected: selected == 2,
            onTap: () => onSelected(2),
          ),
        _CommunityTab(
          label: 'Members',
          selected: selected == 1,
          onTap: () => onSelected(1),
        ),
      ],
    ),
  );
}

class _CommunityTab extends StatelessWidget {
  const _CommunityTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: selected
                ? context.appColors.information
                : Colors.transparent,
            width: 2,
          ),
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: selected
              ? context.appColors.primaryText
              : context.appColors.secondaryText,
        ),
      ),
    ),
  );
}

class _FeaturedCommunityStory extends StatelessWidget {
  const _FeaturedCommunityStory({required this.story});
  final TextStory story;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'FEATURED STORY',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  letterSpacing: 1.5,
                ),
              ),
            ),
            TextButton(
              onPressed: () => context.push('/stories/${story.id}/read'),
              child: const Text('Read story'),
            ),
          ],
        ),
        Text(
          story.synopsis,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: AppSpacing.sm),
        InkWell(
          borderRadius: BorderRadius.circular(AppRadii.md),
          onTap: () => context.push('/stories/${story.id}/read'),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.md),
            child: SizedBox(
              height: 180,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  story.coverUrl.isEmpty
                      ? ColoredBox(
                          color: context.appColors.secondarySurface,
                          child: AppIcon(
                            AppIcons.autoStories,
                            color: Theme.of(context).colorScheme.primary,
                            size: 52,
                          ),
                        )
                      : Image.network(
                          story.coverUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => ColoredBox(
                            color: context.appColors.secondarySurface,
                            child: const AppIcon(AppIcons.autoStories),
                          ),
                        ),
                  const Align(
                    alignment: Alignment.bottomCenter,
                    child: SizedBox(
                      width: double.infinity,
                      height: 76,
                      child: ColoredBox(color: Color(0xB311101E)),
                    ),
                  ),
                  Positioned(
                    left: AppSpacing.sm,
                    right: AppSpacing.sm,
                    bottom: AppSpacing.sm,
                    child: Text(
                      story.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.onArtwork,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: Text(
                story.genreName,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            Text(story.ownerName, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ],
    ),
  );
}

class _MemberPanel extends StatelessWidget {
  const _MemberPanel({
    required this.members,
    required this.onFollow,
    required this.pendingFollows,
    required this.followOverrides,
    this.onViewAll,
  });
  final List<CreatorProfile> members;
  final ValueChanged<CreatorProfile> onFollow;
  final Set<String> pendingFollows;
  final Map<String, bool> followOverrides;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  onViewAll == null ? 'Community Members' : 'Members to Follow',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (onViewAll != null)
                TextButton(
                  onPressed: onViewAll,
                  child: const Text('View all →'),
                ),
            ],
          ),
          if (members.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text('No members to show yet.'),
            )
          else
            ...members.indexed.expand(
              (entry) => [
                if (entry.$1 > 0) const SizedBox(height: AppSpacing.xs),
                CommunityMemberCard(
                  member: entry.$2,
                  following:
                      followOverrides[entry.$2.id] ?? entry.$2.isFollowing,
                  followingBusy: pendingFollows.contains(entry.$2.id),
                  onFollow: () => onFollow(entry.$2),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}

class _ConversationPanel extends StatelessWidget {
  const _ConversationPanel({required this.conversations});
  final AsyncValue<List<DirectConversation>> conversations;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Conversations',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          conversations.when(
            loading: () =>
                const AppLoadingIndicator(label: 'Loading conversations'),
            error: (_, _) =>
                const AppErrorState(message: 'Conversations are unavailable.'),
            data: (items) => items.isEmpty
                ? const Text('Messages with readers and writers appear here.')
                : Column(
                    children: [
                      for (final (index, item) in items.take(3).indexed) ...[
                        if (index > 0) const SizedBox(height: AppSpacing.sm),
                        ConversationCard(conversation: item),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    ),
  );
}
