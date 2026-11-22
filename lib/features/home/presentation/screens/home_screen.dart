import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../writing/domain/text_story.dart';
import '../../../writing/presentation/story_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Material(
    color: AppColors.background,
    child: SafeArea(
      child: RefreshIndicator(
        onRefresh: () => ref.refresh(publicStoriesProvider.future),
        child: ref
            .watch(publicStoriesProvider)
            .when(
              loading: () =>
                  const AppLoadingIndicator(label: 'Loading your story worlds'),
              error: (_, _) => ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  _HomeHeader(ref: ref),
                  const SizedBox(height: AppSpacing.xl),
                  AppErrorState(
                    message: 'Published stories could not be loaded.',
                    onRetry: () => ref.invalidate(publicStoriesProvider),
                  ),
                ],
              ),
              data: (stories) => _StoryHome(stories: stories),
            ),
      ),
    ),
  );
}

class _StoryHome extends ConsumerWidget {
  const _StoryHome({required this.stories});

  final List<TextStory> stories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final genres = stories
        .map((story) => story.genreName.trim())
        .where((genre) => genre.isNotEmpty)
        .toSet()
        .take(5)
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xxl,
      ),
      children: [
        _HomeHeader(ref: ref),
        const SizedBox(height: AppSpacing.md),
        const _DiscoveryPrompt(),
        const SizedBox(height: AppSpacing.md),
        _StoryHero(story: stories.firstOrNull),
        if (genres.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: genres.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
              itemBuilder: (context, index) => _GenreChip(
                label: index == 0 ? 'All stories' : genres[index - 1],
                selected: index == 0,
                onTap: () => context.go('/stories'),
              ),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.xl),
        _SectionHeading(
          title: 'Fresh from the community',
          subtitle: '${stories.length} published',
          onTap: () => context.go('/stories'),
        ),
        const SizedBox(height: AppSpacing.md),
        if (stories.isEmpty)
          const AppEmptyState(
            title: 'The first page is waiting',
            message: 'Published community stories will appear here.',
          )
        else
          ...stories
              .skip(1)
              .take(6)
              .map(
                (story) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _RecentStoryCard(story: story),
                ),
              ),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.ref});

  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final name = user?.displayName.trim();
    return Row(
      children: [
        _ReaderAvatar(name: name ?? '', imageUrl: user?.avatarUrl ?? ''),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name?.isNotEmpty == true ? 'Welcome back, $name' : 'Welcome to',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const DanivixWordmark(compact: true),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: user == null ? 'Sign in' : 'Open profile',
          onPressed: () => context.go(user == null ? '/login' : '/profile'),
          icon: Icon(user == null ? Icons.login_rounded : Icons.person_outline),
        ),
      ],
    );
  }
}

class _ReaderAvatar extends StatelessWidget {
  const _ReaderAvatar({required this.name, required this.imageUrl});

  final String name;
  final String imageUrl;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    padding: const EdgeInsets.all(2),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: AppColors.lavender.withValues(alpha: .7)),
    ),
    child: ClipOval(
      child: imageUrl.isNotEmpty
          ? Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _avatarFallback(),
            )
          : _avatarFallback(),
    ),
  );

  Widget _avatarFallback() => ColoredBox(
    color: AppColors.surfaceElevated,
    child: Center(
      child: name.isEmpty
          ? const Icon(Icons.auto_stories, color: AppColors.lavender)
          : Text(
              name[0].toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
    ),
  );
}

class _DiscoveryPrompt extends StatelessWidget {
  const _DiscoveryPrompt();

  @override
  Widget build(BuildContext context) => GlassPanel(
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: .2),
            borderRadius: BorderRadius.circular(AppRadii.md),
          ),
          child: const Icon(Icons.auto_awesome, color: AppColors.lavender),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Find your next world',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Text(
                'Discover a story and meet readers inside it.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Browse all stories',
          onPressed: () => context.go('/stories'),
          icon: const Icon(Icons.arrow_outward_rounded),
        ),
      ],
    ),
  );
}

class _StoryHero extends StatelessWidget {
  const _StoryHero({this.story});

  final TextStory? story;

  @override
  Widget build(BuildContext context) => Container(
    height: 390,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadii.xl),
      border: Border.all(color: AppColors.text.withValues(alpha: .1)),
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        _StoryCover(
          coverUrl: story?.coverUrl ?? '',
          fallbackAsset: 'assets/images/home4.png',
        ),
        const DecoratedBox(decoration: BoxDecoration(color: Color(0x52000000))),
        Positioned(
          left: AppSpacing.md,
          top: AppSpacing.md,
          child: GlassPanel(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            borderRadius: AppRadii.xl,
            child: Text(
              story?.genreName.isNotEmpty == true
                  ? story!.genreName
                  : 'FEATURED STORY',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: AppColors.text,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
        Positioned(
          left: AppSpacing.md,
          right: AppSpacing.md,
          bottom: AppSpacing.md,
          child: GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  story?.title ?? 'Stories live here',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  story == null
                      ? 'Read beyond the ordinary.'
                      : [
                          story!.ownerName,
                          '${story!.chapters.length} chapters',
                        ].where((value) => value.isNotEmpty).join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: story == null
                      ? null
                      : () => context.push('/stories/${story!.id}/read'),
                  icon: const Icon(Icons.menu_book_rounded),
                  label: Text(story == null ? 'Coming soon' : 'Start reading'),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _GenreChip extends StatelessWidget {
  const _GenreChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ActionChip(
    onPressed: onTap,
    avatar: selected ? const Icon(Icons.explore_outlined, size: 18) : null,
    label: Text(label),
    backgroundColor: selected
        ? AppColors.primary.withValues(alpha: .24)
        : AppColors.surface,
    side: BorderSide(
      color: selected
          ? AppColors.primary
          : AppColors.text.withValues(alpha: .1),
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleLarge),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
      TextButton(onPressed: onTap, child: const Text('See all')),
    ],
  );
}

class _RecentStoryCard extends StatelessWidget {
  const _RecentStoryCard({required this.story});

  final TextStory story;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => context.push('/stories/${story.id}/read'),
      child: SizedBox(
        height: 124,
        child: Row(
          children: [
            SizedBox(
              width: 104,
              child: _StoryCover(
                coverUrl: story.coverUrl,
                fallbackAsset: 'assets/images/home5.png',
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      story.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      [
                        story.genreName,
                        story.ownerName,
                      ].where((value) => value.isNotEmpty).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      story.synopsis,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: AppSpacing.xs),
              child: Icon(Icons.arrow_forward_ios_rounded, size: 16),
            ),
          ],
        ),
      ),
    ),
  );
}

class _StoryCover extends StatelessWidget {
  const _StoryCover({required this.coverUrl, required this.fallbackAsset});

  final String coverUrl;
  final String fallbackAsset;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(fallbackAsset, fit: BoxFit.cover);
    if (coverUrl.isEmpty) return fallback;
    return Image.network(
      coverUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}
