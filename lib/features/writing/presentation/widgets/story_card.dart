import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../domain/text_story.dart';
import 'story_cover.dart';

/// A compact bookstore-style card backed only by public story metadata.
class StoryCard extends StatelessWidget {
  const StoryCard({required this.story, super.key});

  final TextStory story;

  @override
  Widget build(BuildContext context) {
    final author = story.ownerName.trim().isEmpty
        ? 'Danivix writer'
        : story.ownerName.trim();
    final genre = story.genreName.trim();
    final chapters = story.chapters.length;
    final chapterLabel = '$chapters ${chapters == 1 ? 'chapter' : 'chapters'}';
    final semanticParts = <String>[
      story.title,
      'by $author',
      if (genre.isNotEmpty) genre,
      chapterLabel,
    ];

    return Semantics(
      button: true,
      label: 'Read ${semanticParts.join(', ')}',
      excludeSemantics: true,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: .10),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: context.appColors.border),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey('story-tile-${story.id}'),
          onTap: () => context.push('/stories/${story.id}/read'),
          focusColor: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: .10),
          hoverColor: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: .06),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: AppStoryLayout.coverAspectRatio,
                child: StoryCover(
                  url: story.coverUrl,
                  label: '${story.title} cover',
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      story.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.appColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const AppIcon(
                          AppIcons.menuBookRounded,
                          size: AppSizes.inputIcon,
                        ),
                        const SizedBox(width: AppSpacing.xxs),
                        Expanded(
                          child: Text(
                            genre.isEmpty
                                ? chapterLabel
                                : '$genre · $chapterLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: context.appColors.mutedText),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
