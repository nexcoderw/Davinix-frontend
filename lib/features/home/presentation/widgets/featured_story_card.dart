import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../../core/widgets/controls/app_button.dart';
import '../../../writing/domain/text_story.dart';
import '../../../community/presentation/widgets/story_action_bar.dart';

class FeaturedStoryCard extends StatelessWidget {
  const FeaturedStoryCard({this.story, super.key});
  final TextStory? story;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final fallback = Image.asset('assets/images/home4.png', fit: BoxFit.cover);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          key: const ValueKey('featured-story'),
          height: AppHome.heroHeight + (textScale - 1).clamp(0, 3) * 120,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.xl),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (story?.coverUrl.isNotEmpty == true)
                  Image.network(
                    story!.coverUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => fallback,
                  )
                else
                  fallback,
                Positioned(
                  left: AppSpacing.md,
                  top: AppSpacing.md,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.scrim,
                      borderRadius: BorderRadius.circular(AppRadii.pill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      child: Text(
                        story?.genreName.isNotEmpty == true
                            ? story!.genreName
                            : 'Featured story',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: AppColors.onArtwork),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: AppSpacing.sm,
                  right: AppSpacing.sm,
                  bottom: AppSpacing.sm,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadii.lg),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: AppHome.glassBlur,
                        sigmaY: AppHome.glassBlur,
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        decoration: BoxDecoration(
                          color: AppColors.darkBackground.withValues(
                            alpha: .64,
                          ),
                          borderRadius: BorderRadius.circular(AppRadii.lg),
                          border: Border.all(
                            color: AppColors.onArtwork.withValues(alpha: .24),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              story?.title ?? 'Stories live here',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(color: AppColors.onArtwork),
                            ),
                            const SizedBox(height: AppSpacing.xxs),
                            Text(
                              story == null
                                  ? 'Published stories will appear here.'
                                  : '${story!.ownerName} · ${story!.chapters.length} chapters',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: AppColors.onArtwork.withValues(
                                      alpha: .85,
                                    ),
                                  ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            PrimaryButton(
                              onPressed: story == null
                                  ? null
                                  : () => context.push(
                                      '/stories/${story!.id}/read',
                                    ),
                              icon: AppIcons.menuBookRounded,
                              label: story == null
                                  ? 'Coming soon'
                                  : 'Start reading',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (story != null) StoryActionBar(story: story!),
      ],
    );
  }
}
