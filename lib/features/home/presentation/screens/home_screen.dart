import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../writing/domain/text_story.dart';
import '../../../writing/presentation/story_providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ColoredBox(
    color: AppColors.background,
    child: SafeArea(
      child: RefreshIndicator(
        onRefresh: () => ref.refresh(publicStoriesProvider.future),
        child: ref
            .watch(publicStoriesProvider)
            .when(
              loading: () =>
                  const AppLoadingIndicator(label: 'Loading recent stories'),
              error: (_, _) => ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  const _HomeHeader(),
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

class _StoryHome extends StatelessWidget {
  const _StoryHome({required this.stories});

  final List<TextStory> stories;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.lg),
    children: [
      const _HomeHeader(),
      const SizedBox(height: AppSpacing.lg),
      _StoryHero(story: stories.firstOrNull),
      const SizedBox(height: AppSpacing.xl),
      Row(
        children: [
          Expanded(
            child: Text(
              'Recent Stories',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          Text(
            '${stories.length} published',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
      if (stories.isEmpty) ...[
        const AppEmptyState(
          title: 'The first page is waiting',
          message: 'Published community stories will appear here immediately.',
        ),
        PrimaryButton(
          label: 'Start Writing',
          onPressed: () => context.push('/stories/new'),
        ),
      ] else
        ...stories.map(
          (story) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _RecentStoryCard(story: story),
          ),
        ),
    ],
  );
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Expanded(child: DanivixWordmark()),
      IconButton(
        tooltip: 'Write a story',
        onPressed: () => context.push('/stories/new'),
        icon: const Icon(Icons.edit_outlined),
      ),
    ],
  );
}

class _StoryHero extends StatelessWidget {
  const _StoryHero({this.story});

  final TextStory? story;

  @override
  Widget build(BuildContext context) => Container(
    height: 300,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.disabled),
      borderRadius: BorderRadius.circular(AppRadii.lg),
      color: AppColors.surface,
    ),
    child: Stack(
      fit: StackFit.expand,
      children: [
        _StoryCover(
          coverUrl: story?.coverUrl ?? '',
          fallbackAsset: 'assets/images/home4.png',
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, AppColors.cinematicScrim],
              stops: [0.25, 1],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                story == null ? 'Stories live here' : 'Newest Published Story',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: AppColors.lavender),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                story?.title ?? 'Read beyond the ordinary.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.displaySmall,
              ),
              if (story != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  [
                    story!.genreName,
                    story!.ownerName,
                  ].where((value) => value.isNotEmpty).join(' · '),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              FilledButton.icon(
                onPressed: story == null
                    ? () => context.push('/stories/new')
                    : () => context.push('/stories/${story!.id}/read'),
                icon: Icon(
                  story == null
                      ? Icons.edit_outlined
                      : Icons.menu_book_outlined,
                ),
                label: Text(story == null ? 'Start Writing' : 'Read Story'),
              ),
            ],
          ),
        ),
      ],
    ),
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
        height: 132,
        child: Row(
          children: [
            SizedBox(
              width: 112,
              child: _StoryCover(
                coverUrl: story.coverUrl,
                fallbackAsset: 'assets/images/home5.png',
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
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
                    const SizedBox(height: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        story.synopsis,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: AppSpacing.sm),
              child: Icon(Icons.chevron_right),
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
