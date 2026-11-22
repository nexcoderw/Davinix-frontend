import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_components.dart';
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

class CommunitiesScreen extends ConsumerWidget {
  const CommunitiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conversations = ref.watch(conversationsProvider);
    return CinematicBackground(
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(conversationsProvider.future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            children: [
              const _HubHeader(
                eyebrow: 'READ TOGETHER',
                title: 'Communities',
                subtitle:
                    'Continue conversations, discover who is reading with you, and connect around the stories you love.',
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: _CommunityShortcut(
                      icon: Icons.notifications_none,
                      title: 'Notifications',
                      onTap: () => context.push('/notifications'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _CommunityShortcut(
                      icon: Icons.auto_stories_outlined,
                      title: 'Find readers',
                      onTap: () => context.go('/stories'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Conversations',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  conversations.maybeWhen(
                    data: (items) => Text(
                      '${items.length}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    orElse: () => const SizedBox.shrink(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              conversations.when(
                loading: () =>
                    const AppLoadingIndicator(label: 'Loading conversations'),
                error: (_, _) => AppErrorState(
                  message: 'Your conversations could not be loaded.',
                  onRetry: () => ref.invalidate(conversationsProvider),
                ),
                data: (items) => items.isEmpty
                    ? const AppEmptyState(
                        title: 'No conversations yet',
                        message:
                            'Open a story and use its community actions to meet readers and authors.',
                      )
                    : Column(
                        children: items
                            .map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(
                                  bottom: AppSpacing.sm,
                                ),
                                child: _ConversationTile(conversation: item),
                              ),
                            )
                            .toList(),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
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

class _CommunityShortcut extends StatelessWidget {
  const _CommunityShortcut({
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(AppRadii.md),
              ),
              child: Icon(icon, color: AppColors.lavender),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(title, style: Theme.of(context).textTheme.labelLarge),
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
