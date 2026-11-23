import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/widgets/app_components.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../../writing/domain/text_story.dart';
import '../../writing/presentation/story_providers.dart';
import '../domain/community_models.dart';
import 'community_providers.dart';

class StoriesScreen extends ConsumerWidget {
  const StoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => CinematicBackground(
    child: SafeArea(
      child: ref
          .watch(publicStoriesProvider)
          .when(
            loading: () => const AppLoadingIndicator(label: 'Loading stories'),
            error: (_, _) => AppErrorState(
              message: 'Stories could not be loaded.',
              onRetry: () => ref.invalidate(publicStoriesProvider),
            ),
            data: (stories) => RefreshIndicator(
              onRefresh: () => ref.refresh(publicStoriesProvider.future),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                children: [
                  const _HubHeader(
                    eyebrow: 'DANIVIX LIBRARY',
                    title: 'Stories',
                    subtitle:
                        'Open a story, turn each chapter like a page, and meet readers who are there with you.',
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (stories.isEmpty)
                    const AppEmptyState(
                      title: 'No published stories yet',
                      message: 'New community stories will appear here.',
                    )
                  else
                    ...stories.map(
                      (story) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: _LibraryStoryCard(story: story),
                      ),
                    ),
                ],
              ),
            ),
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
  String query = '';
  int tab = 0;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void submitSearch() {
    FocusScope.of(context).unfocus();
    setState(() {
      query = search.text.trim();
      tab = 1;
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
      color: AppColors.background,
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
              TextField(
                controller: search,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => submitSearch(),
                decoration: InputDecoration(
                  hintText: 'Search writers and readers…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: search.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            search.clear();
                            setState(() => query = '');
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              FilledButton(
                onPressed: submitSearch,
                child: const Text('Search'),
              ),
              const SizedBox(height: AppSpacing.lg),
              _CommunityTabs(
                selected: tab,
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
                      : _FeaturedCommunityStory(story: items.first),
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
                    authenticated: authenticated,
                    onViewAll: () => setState(() => tab = 1),
                    onFollow: follow,
                  ),
                ),
                if (authenticated) ...[
                  const SizedBox(height: AppSpacing.md),
                  _ConversationPanel(conversations: conversations),
                ],
              ] else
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
                          authenticated: authenticated,
                          onFollow: follow,
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> follow(CreatorProfile profile) async {
    if (!await requireAuthentication(context, ref, action: 'follow members')) {
      return;
    }
    final repository = ref.read(communityRepositoryProvider);
    profile.isFollowing
        ? await repository.unfollow(profile.id)
        : await repository.follow(profile.id);
    ref.invalidate(creatorsProvider(query));
  }
}

class _CommunityHeader extends StatelessWidget {
  const _CommunityHeader({required this.authenticated});
  final bool authenticated;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(Icons.play_arrow_rounded, color: AppColors.primary, size: 34),
      const SizedBox(width: AppSpacing.xxs),
      const Expanded(child: DanivixWordmark(compact: true)),
      IconButton.filledTonal(
        tooltip: authenticated ? 'Notifications' : 'Sign in',
        onPressed: () =>
            context.push(authenticated ? '/notifications' : '/login'),
        icon: Icon(
          authenticated
              ? Icons.notifications_none_rounded
              : Icons.login_rounded,
        ),
      ),
      const SizedBox(width: AppSpacing.xs),
      IconButton.filledTonal(
        tooltip: authenticated ? 'Open profile' : 'Create account',
        onPressed: () => context.push(authenticated ? '/profile' : '/signup'),
        icon: const Icon(Icons.person_outline_rounded),
      ),
    ],
  );
}

class _CommunityTabs extends StatelessWidget {
  const _CommunityTabs({required this.selected, required this.onSelected});
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.surfaceElevated)),
    ),
    child: Row(
      children: [
        _CommunityTab(
          label: 'For You',
          selected: selected == 0,
          onTap: () => onSelected(0),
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
            color: selected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: selected ? AppColors.text : AppColors.textSecondary,
        ),
      ),
    ),
  );
}

class _FeaturedCommunityStory extends StatelessWidget {
  const _FeaturedCommunityStory({required this.story});
  final TextStory story;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'FEATURED STORY',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AppColors.lavender,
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
                        ? const ColoredBox(
                            color: AppColors.surfaceElevated,
                            child: Icon(
                              Icons.auto_stories,
                              color: AppColors.lavender,
                              size: 52,
                            ),
                          )
                        : Image.network(
                            story.coverUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const ColoredBox(
                              color: AppColors.surfaceElevated,
                              child: Icon(Icons.auto_stories),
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
              Text(
                story.ownerName,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _MemberPanel extends StatelessWidget {
  const _MemberPanel({
    required this.members,
    required this.authenticated,
    required this.onFollow,
    this.onViewAll,
  });
  final List<CreatorProfile> members;
  final bool authenticated;
  final ValueChanged<CreatorProfile> onFollow;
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
            ...members.map(
              (member) => _MemberTile(
                member: member,
                authenticated: authenticated,
                onFollow: () => onFollow(member),
              ),
            ),
        ],
      ),
    ),
  );
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.member,
    required this.authenticated,
    required this.onFollow,
  });
  final CreatorProfile member;
  final bool authenticated;
  final VoidCallback onFollow;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    onTap: () => context.push('/creators/${member.id}'),
    leading: CircleAvatar(
      backgroundColor: AppColors.surfaceElevated,
      backgroundImage: member.avatarUrl == null
          ? null
          : NetworkImage(member.avatarUrl!),
      child: member.avatarUrl == null
          ? Text(
              (member.displayName.isEmpty
                      ? member.username
                      : member.displayName)
                  .characters
                  .first
                  .toUpperCase(),
            )
          : null,
    ),
    title: Row(
      children: [
        Flexible(
          child: Text(
            member.displayName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (member.isVerified) ...[
          const SizedBox(width: AppSpacing.xxs),
          const Icon(Icons.verified, size: 16, color: AppColors.lavender),
        ],
      ],
    ),
    subtitle: Text('@${member.username}'),
    trailing: FilledButton(
      onPressed: onFollow,
      style: FilledButton.styleFrom(
        minimumSize: const Size(88, AppSizes.minTouchTarget),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      ),
      child: Text(authenticated && member.isFollowing ? 'Following' : 'Follow'),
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
            error: (_, _) => const Text('Conversations are unavailable.'),
            data: (items) => items.isEmpty
                ? const Text('Messages with readers and writers appear here.')
                : Column(
                    children: items
                        .take(3)
                        .map((item) => _ConversationTile(conversation: item))
                        .toList(),
                  ),
          ),
        ],
      ),
    ),
  );
}

class _HubHeader extends StatelessWidget {
  const _HubHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });
  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: AppColors.lavender,
          letterSpacing: 1.5,
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(title, style: Theme.of(context).textTheme.displaySmall),
      const SizedBox(height: AppSpacing.sm),
      Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
    ],
  );
}

class _LibraryStoryCard extends StatelessWidget {
  const _LibraryStoryCard({required this.story});
  final TextStory story;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.push('/stories/${story.id}/read'),
      child: SizedBox(
        height: 164,
        child: Row(
          children: [
            SizedBox(
              width: 116,
              child: story.coverUrl.isEmpty
                  ? const ColoredBox(
                      color: AppColors.surfaceElevated,
                      child: Center(
                        child: Icon(
                          Icons.auto_stories,
                          color: AppColors.lavender,
                          size: 38,
                        ),
                      ),
                    )
                  : Image.network(
                      story.coverUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const ColoredBox(
                        color: AppColors.surfaceElevated,
                        child: Icon(Icons.auto_stories),
                      ),
                    ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      [
                        story.genreName,
                        story.ownerName,
                      ].where((value) => value.isNotEmpty).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(
                          Icons.menu_book_outlined,
                          size: 18,
                          color: AppColors.lavender,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text('${story.chapters.length} chapters'),
                        const Spacer(),
                        const Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ConversationTile extends StatelessWidget {
  const _ConversationTile({required this.conversation});
  final DirectConversation conversation;

  @override
  Widget build(BuildContext context) {
    final member = conversation.otherMember;
    final name = member.displayName.isEmpty
        ? member.username
        : member.displayName;
    return Card(
      child: ListTile(
        minTileHeight: 78,
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.surfaceElevated,
          backgroundImage: member.avatarUrl == null
              ? null
              : NetworkImage(member.avatarUrl!),
          child: member.avatarUrl == null
              ? Text(name.characters.first.toUpperCase())
              : null,
        ),
        title: Text(name),
        subtitle: Text(
          conversation.lastMessage?.content ?? 'Start the conversation',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push('/messages/${conversation.id}'),
      ),
    );
  }
}
