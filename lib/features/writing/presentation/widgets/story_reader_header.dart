import 'package:flutter/material.dart';
import '../../../../app/theme/app_theme.dart';
import '../../domain/text_story.dart';
import 'story_cover.dart';
import '../../../community/presentation/widgets/story_action_bar.dart';

class StoryReaderHeader extends StatelessWidget {
  const StoryReaderHeader({required this.story, this.chapter, super.key});
  final TextStory story;
  final TextChapter? chapter;

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium!.copyWith(
      color: AppColors.onArtwork,
      fontWeight: FontWeight.w600,
      height: 1.2,
    );
    final expansion =
        MediaQuery.textScalerOf(context).scale(titleStyle.fontSize!) -
        titleStyle.fontSize!;
    return Material(
      key: const ValueKey('reader-story-header'),
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height:
                AppStoryLayout.readerCoverHeight +
                expansion.clamp(0, double.infinity) * 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.lg),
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
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              story.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: titleStyle,
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              'By ${story.ownerName.isEmpty ? 'Danivix writer' : story.ownerName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(color: AppColors.onArtwork),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          StoryActionBar(story: story, chapter: chapter),
        ],
      ),
    );
  }
}
