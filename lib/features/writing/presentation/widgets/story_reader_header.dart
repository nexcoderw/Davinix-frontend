import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/controls/app_button.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../domain/text_story.dart';

class StoryReaderHeader extends StatelessWidget {
  const StoryReaderHeader({
    required this.story,
    this.chapter,
    this.chapterIndex = 0,
    this.palette = AppReadingPalette.light,
    this.onBack,
    this.onPreferences,
    this.onHideControls,
    super.key,
  });

  final TextStory story;
  final TextChapter? chapter;
  final int chapterIndex;
  final AppReadingPalette palette;
  final VoidCallback? onBack;
  final VoidCallback? onPreferences;
  final VoidCallback? onHideControls;

  @override
  Widget build(BuildContext context) => Material(
    key: const ValueKey('reader-story-header'),
    color: palette.background,
    child: Container(
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.border)),
      ),
      child: Row(
        children: [
          if (onBack != null)
            AppIconButton(
              icon: AppIcons.arrowBack,
              tooltip: 'Back from reader',
              onPressed: onBack,
              foregroundColor: palette.text,
            ),
          const SizedBox(width: AppSpacing.xxs),
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    story.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: palette.text,
                      fontFamily: 'Outfit',
                      fontSize: 16,
                      height: 1.2,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (chapter != null)
                    Text(
                      '${chapterIndex + 1} of ${story.chapters.length} · ${chapter!.title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: palette.secondaryText,
                        fontFamily: 'Outfit',
                        fontSize: 12,
                        height: 1.3,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (onPreferences != null)
            AppIconButton(
              icon: AppIcons.tuneRounded,
              tooltip: 'Reading preferences',
              onPressed: onPreferences,
              foregroundColor: palette.text,
            ),
          if (onHideControls != null)
            AppIconButton(
              icon: AppIcons.visibilityOffOutlined,
              tooltip: 'Hide reading controls',
              onPressed: onHideControls,
              foregroundColor: palette.text,
            ),
        ],
      ),
    ),
  );
}
