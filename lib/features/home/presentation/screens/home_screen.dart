import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../../core/widgets/navigation/brand_top_bar.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../community/presentation/community_providers.dart';
import '../../../writing/domain/text_story.dart';
import '../../../writing/presentation/story_providers.dart';
import '../../../writing/presentation/widgets/story_grid.dart';
import '../widgets/featured_story_card.dart';
import '../widgets/writer_updates_strip.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Material(
    color: AppColors.background,
    child: SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(creatorsProvider(''));
          ref.invalidate(openedStoriesProvider);
          ref.invalidate(publicStoriesProvider);
          await ref.read(publicStoriesProvider.future);
        },
        child: ref
            .watch(publicStoriesProvider)
            .when(
              loading: () =>
                  const AppLoadingIndicator(label: 'Loading your story worlds'),
              error: (_, _) => ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppStoryLayout.pageInset),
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
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppStoryLayout.pageInset,
        AppSpacing.sm,
        AppStoryLayout.pageInset,
        AppSpacing.xxl,
      ),
      children: [
        _HomeHeader(ref: ref),
        const SizedBox(height: AppSpacing.md),
        WriterUpdatesStrip(stories: stories),
        const SizedBox(height: AppSpacing.md),
        FeaturedStoryCard(story: stories.firstOrNull),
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
          title: 'Recent stories',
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
          StoryGrid(stories: stories.take(6).toList()),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.ref});
  final WidgetRef ref;
  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authControllerProvider).user != null;
    return BrandTopBar(
      avatarUrl: ref.watch(authControllerProvider).user?.avatarUrl ?? '',
      displayName: ref.watch(authControllerProvider).user?.displayName ?? '',
      signedIn: signedIn,
      onHome: () => context.go('/'),
      onAction: () => context.push(signedIn ? '/profile' : '/login'),
    );
  }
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
    avatar: selected ? const AppIcon(AppIcons.exploreOutlined, size: 18) : null,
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
      TextButton.icon(
        onPressed: onTap,
        icon: const AppIcon(
          AppIcons.arrowForwardIosRounded,
          size: AppSizes.inputIcon,
        ),
        label: const Text('See all'),
      ),
    ],
  );
}
