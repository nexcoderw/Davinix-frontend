import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/controls/app_button.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../community/presentation/widgets/story_action_bar.dart';
import '../../data/reading_progress_repository.dart';
import '../../domain/reading_preferences.dart';
import '../../domain/text_story.dart';

class ChapterReadingPage extends StatefulWidget {
  const ChapterReadingPage({
    required this.story,
    required this.chapter,
    required this.chapterIndex,
    required this.preferences,
    required this.palette,
    required this.progressRepository,
    required this.accountId,
    required this.onPrevious,
    required this.onNext,
    required this.onFinish,
    required this.onPersistenceError,
    super.key,
  });

  final TextStory story;
  final TextChapter chapter;
  final int chapterIndex;
  final ReadingPreferences preferences;
  final AppReadingPalette palette;
  final ReadingProgressRepository progressRepository;
  final String? accountId;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onFinish;
  final VoidCallback onPersistenceError;

  @override
  State<ChapterReadingPage> createState() => _ChapterReadingPageState();
}

class _ChapterReadingPageState extends State<ChapterReadingPage>
    with AutomaticKeepAliveClientMixin {
  final ScrollController scrollController = ScrollController();
  final ValueNotifier<double> visibleProgress = ValueNotifier(0);
  Timer? saveTimer;
  bool restoring = true;
  bool reportedPersistenceError = false;
  double lastKnownPosition = 0;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_onScroll);
    _restorePosition();
  }

  @override
  void didUpdateWidget(covariant ChapterReadingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.accountId != widget.accountId ||
        oldWidget.story.id != widget.story.id ||
        oldWidget.chapter.id != widget.chapter.id) {
      restoring = true;
      _restorePosition();
      return;
    }
    if (oldWidget.preferences.fontSize != widget.preferences.fontSize ||
        oldWidget.preferences.lineHeight != widget.preferences.lineHeight ||
        oldWidget.preferences.font != widget.preferences.font) {
      final position = _normalizedOffset();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !scrollController.hasClients) return;
        scrollController.jumpTo(
          position * scrollController.position.maxScrollExtent,
        );
        _updateVisibleProgress();
      });
    }
  }

  Future<void> _restorePosition() async {
    final position = await widget.progressRepository.position(
      widget.accountId,
      widget.story.id,
      widget.chapter.id,
    );
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) return;
      lastKnownPosition = position ?? 0;
      scrollController.jumpTo(
        lastKnownPosition * scrollController.position.maxScrollExtent,
      );
      restoring = false;
      _updateVisibleProgress();
    });
  }

  void _onScroll() {
    lastKnownPosition = _normalizedOffset();
    _updateVisibleProgress();
    if (restoring) return;
    saveTimer?.cancel();
    saveTimer = Timer(const Duration(milliseconds: 500), _savePosition);
  }

  void _updateVisibleProgress() {
    if (!scrollController.hasClients) return;
    final maximum = scrollController.position.maxScrollExtent;
    final next = maximum <= 0
        ? 1.0
        : (scrollController.offset / maximum).clamp(0.0, 1.0);
    if (next != visibleProgress.value) visibleProgress.value = next;
  }

  double _normalizedOffset() {
    if (!scrollController.hasClients) return lastKnownPosition;
    final maximum = scrollController.position.maxScrollExtent;
    if (maximum <= 0) return 0;
    return (scrollController.offset / maximum).clamp(0.0, 1.0);
  }

  Future<void> _savePosition() async {
    try {
      await widget.progressRepository.savePosition(
        widget.accountId,
        widget.story.id,
        widget.chapter.id,
        _normalizedOffset(),
      );
    } catch (_) {
      if (!reportedPersistenceError && mounted) {
        reportedPersistenceError = true;
        widget.onPersistenceError();
      }
    }
  }

  @override
  void dispose() {
    saveTimer?.cancel();
    if (!restoring) unawaited(_savePosition());
    scrollController
      ..removeListener(_onScroll)
      ..dispose();
    visibleProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final palette = widget.palette;
    final paragraphs = widget.chapter.content
        .trim()
        .split(RegExp(r'\n\s*\n'))
        .where((paragraph) => paragraph.trim().isNotEmpty)
        .toList();
    return ColoredBox(
      color: palette.background,
      child: Column(
        children: [
          ValueListenableBuilder<double>(
            valueListenable: visibleProgress,
            builder: (context, value, _) => Semantics(
              label: 'Chapter scroll progress',
              value: '${(value * 100).round()} percent',
              child: LinearProgressIndicator(
                key: const ValueKey('chapter-scroll-progress'),
                value: value,
                minHeight: 3,
                color: palette.accent,
                backgroundColor: palette.border,
              ),
            ),
          ),
          Expanded(
            child: SelectionArea(
              child: SingleChildScrollView(
                key: ValueKey('reading-scroll-${widget.chapter.id}'),
                controller: scrollController,
                padding: EdgeInsets.only(
                  bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.lg,
                ),
                child: Center(
                  child: ConstrainedBox(
                    key: ValueKey('reading-column-${widget.chapter.id}'),
                    constraints: const BoxConstraints(
                      maxWidth: AppStoryLayout.readingColumnMaxWidth,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final inset = constraints.maxWidth < 600
                            ? AppSpacing.ml
                            : AppSpacing.xl;
                        return Padding(
                          padding: EdgeInsets.fromLTRB(
                            inset,
                            AppSpacing.lg,
                            inset,
                            AppSpacing.xl,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Chapter ${widget.chapterIndex + 1} of ${widget.story.chapters.length}',
                                style: TextStyle(
                                  color: palette.secondaryText,
                                  fontFamily: 'Outfit',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  letterSpacing: .4,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                widget.chapter.title,
                                style: TextStyle(
                                  color: palette.text,
                                  fontFamily: 'Outfit',
                                  fontSize: 30,
                                  height: 1.2,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Swipe or scroll sideways to turn chapters. Arrow keys also work.',
                                style: TextStyle(
                                  color: palette.secondaryText,
                                  fontFamily: 'Outfit',
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              if (paragraphs.isEmpty)
                                _EmptyChapter(palette: palette)
                              else
                                ...List.generate(
                                  paragraphs.length,
                                  (index) => Padding(
                                    padding: EdgeInsets.only(
                                      bottom: index == paragraphs.length - 1
                                          ? 0
                                          : AppSpacing.ml,
                                    ),
                                    child: _StoryParagraph(
                                      text: paragraphs[index],
                                      first: index == 0,
                                      preferences: widget.preferences,
                                      palette: palette,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: AppSpacing.xl),
                              Divider(color: palette.border),
                              const SizedBox(height: AppSpacing.md),
                              _ReadingBoundary(
                                story: widget.story,
                                chapter: widget.chapter,
                                palette: palette,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              _ChapterNavigation(
                                isLast:
                                    widget.chapterIndex ==
                                    widget.story.chapters.length - 1,
                                onPrevious: widget.onPrevious,
                                onNext: widget.onNext,
                                onFinish: widget.onFinish,
                                palette: palette,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoryParagraph extends StatelessWidget {
  const _StoryParagraph({
    required this.text,
    required this.first,
    required this.preferences,
    required this.palette,
  });

  final String text;
  final bool first;
  final ReadingPreferences preferences;
  final AppReadingPalette palette;

  TextStyle get bodyStyle => TextStyle(
    color: palette.text,
    fontFamily: preferences.font == ReadingFont.sansSerif
        ? 'Outfit'
        : 'Georgia',
    fontFamilyFallback: preferences.font == ReadingFont.serif
        ? const ['Noto Serif', 'Times New Roman', 'serif']
        : const ['sans-serif'],
    fontSize: preferences.fontSize,
    height: preferences.lineHeight,
    fontWeight: FontWeight.w400,
  );

  @override
  Widget build(BuildContext context) {
    if (!first || text.isEmpty) return Text(text, style: bodyStyle);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: text.substring(0, 1),
            style: bodyStyle.copyWith(
              color: palette.accent,
              fontSize: preferences.fontSize * 2.15,
              height: .75,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(text: text.substring(1), style: bodyStyle),
        ],
      ),
    );
  }
}

class _EmptyChapter extends StatelessWidget {
  const _EmptyChapter({required this.palette});

  final AppReadingPalette palette;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
      child: Text(
        'This chapter has no readable text yet.',
        style: TextStyle(color: palette.secondaryText, fontSize: 16),
      ),
    ),
  );
}

class _ReadingBoundary extends StatelessWidget {
  const _ReadingBoundary({
    required this.story,
    required this.chapter,
    required this.palette,
  });

  final TextStory story;
  final TextChapter chapter;
  final AppReadingPalette palette;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      colorScheme: Theme.of(context).colorScheme.copyWith(
        surface: palette.background,
        onSurface: palette.text,
        primary: palette.accent,
        outline: palette.border,
      ),
      textTheme: Theme.of(
        context,
      ).textTheme.apply(bodyColor: palette.text, displayColor: palette.text),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Story discussion and actions',
          style: TextStyle(
            color: palette.secondaryText,
            fontFamily: 'Outfit',
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        StoryActionBar(
          story: story,
          chapter: chapter,
          foregroundColor: palette.text,
          accentColor: palette.accent,
        ),
      ],
    ),
  );
}

class _ChapterNavigation extends StatelessWidget {
  const _ChapterNavigation({
    required this.isLast,
    required this.onPrevious,
    required this.onNext,
    required this.onFinish,
    required this.palette,
  });

  final bool isLast;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onFinish;
  final AppReadingPalette palette;

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(
      colorScheme: Theme.of(context).colorScheme.copyWith(
        primary: palette.accent,
        onSurface: palette.text,
        outline: palette.border,
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isLast) ...[
          Text(
            'End of story',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: palette.text,
              fontFamily: 'Outfit',
              fontSize: 20,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Reaching this point does not mark the story complete.',
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.secondaryText, fontSize: 14),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            if (onPrevious != null)
              AppButton(
                label: 'Previous chapter',
                leadingIcon: AppIcons.arrowBack,
                variant: AppButtonVariant.secondary,
                onPressed: onPrevious,
              ),
            if (onNext != null)
              AppButton(
                label: 'Next chapter',
                trailingIcon: AppIcons.arrowForward,
                onPressed: onNext,
              )
            else
              AppButton(
                label: 'Back to stories',
                leadingIcon: AppIcons.libraryBooksOutlined,
                variant: AppButtonVariant.secondary,
                onPressed: onFinish,
              ),
          ],
        ),
      ],
    ),
  );
}
