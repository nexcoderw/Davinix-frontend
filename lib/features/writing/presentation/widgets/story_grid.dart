import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../domain/text_story.dart';
import 'story_cover.dart';
import '../../../community/presentation/widgets/story_action_bar.dart';

/// A non-scrolling, two-column section inside the page's vertical scroll view.
class StoryGrid extends StatelessWidget {
  const StoryGrid({required this.stories, super.key});
  final List<TextStory> stories;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppStoryLayout.gridMaxWidth),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final titleStyle = Theme.of(context).textTheme.bodyMedium!.copyWith(
            color: AppColors.onArtwork,
            fontWeight: FontWeight.w600,
            height: 1.25,
          );
          final authorStyle = Theme.of(context).textTheme.labelSmall!;
          final scaler = MediaQuery.textScalerOf(context);
          final titleHeight =
              scaler.scale(titleStyle.fontSize!) * titleStyle.height! * 2;
          final width =
              (constraints.maxWidth - AppSpacing.sm) / AppStoryLayout.columns;
          final coverHeight = math.max(
            width / AppStoryLayout.coverAspectRatio,
            titleHeight + AppSpacing.lg,
          );
          final footerHeight =
              math.max(
                AppSizes.inputIcon,
                scaler.scale(authorStyle.fontSize!) * 1.4,
              ) +
              AppSpacing.md;
          return GridView.builder(
            shrinkWrap: true,
            primary: false,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: stories.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: AppStoryLayout.columns,
              crossAxisSpacing: AppSpacing.sm,
              mainAxisSpacing: AppSpacing.sm,
              mainAxisExtent:
                  coverHeight +
                  footerHeight +
                  StoryActionBar.compactHeight(width),
            ),
            itemBuilder: (context, index) {
              final story = stories[index];
              return Semantics(
                button: true,
                label: 'Read ${story.title}',
                child: Material(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: ValueKey('story-tile-${story.id}'),
                    onTap: () => context.push('/stories/${story.id}/read'),
                    child: Column(
                      children: [
                        SizedBox(
                          height: coverHeight,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              StoryCover(
                                url: story.coverUrl,
                                label: '${story.title} cover',
                              ),
                              Positioned(
                                left: 0,
                                right: 0,
                                bottom: 0,
                                child: ColoredBox(
                                  color: AppColors.scrim,
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.xs,
                                    ),
                                    child: SizedBox(
                                      height: titleHeight,
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          story.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: titleStyle,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: footerHeight,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.xs,
                            ),
                            child: Row(
                              children: [
                                const AppIcon(
                                  AppIcons.menuBookRounded,
                                  size: AppSizes.inputIcon,
                                ),
                                const SizedBox(width: AppSpacing.xxs),
                                Expanded(
                                  child: Text(
                                    story.ownerName.isEmpty
                                        ? 'Danivix writer'
                                        : story.ownerName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: authorStyle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        StoryActionBar(story: story, compact: true),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    ),
  );
}
