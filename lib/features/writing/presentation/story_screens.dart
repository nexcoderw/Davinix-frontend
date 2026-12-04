import 'dart:async';

import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_components.dart';
import '../../../core/widgets/feedback/primary_toast.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../domain/reading_preferences.dart';
import '../domain/text_story.dart';
import '../../community/presentation/story_social_screens.dart';
import '../../shell/presentation/app_shell.dart';
import 'story_providers.dart';
import 'widgets/chapter_reading_page.dart';
import 'widgets/reading_preferences_sheet.dart';
import 'widgets/story_reader_header.dart';

class StoryDashboardScreen extends ConsumerWidget {
  const StoryDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => CinematicBackground(
    child: SafeArea(
      child: RefreshIndicator(
        onRefresh: () => ref.refresh(storiesProvider.future),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(
              'Writing Studio',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Write chapters and publish stories for free. No credits or AI video generation.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Start a New Story',
              icon: AppIcons.editOutlined,
              onPressed: () => context.push('/stories/new'),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              'Your Stories',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            ref
                .watch(storiesProvider)
                .when(
                  loading: () => const Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: AppLoadingIndicator(label: 'Loading stories'),
                  ),
                  error: (_, _) => AppErrorState(
                    message: 'Your stories could not be loaded.',
                    onRetry: () => ref.invalidate(storiesProvider),
                  ),
                  data: (stories) => stories.isEmpty
                      ? const AppEmptyState(
                          title: 'Your first page is waiting',
                          message:
                              'Create a private draft and publish when it is ready.',
                        )
                      : Column(
                          children: stories
                              .map(
                                (story) => Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: _StoryCard(story: story),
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

class StoryReaderScreen extends ConsumerStatefulWidget {
  const StoryReaderScreen({
    required this.storyId,
    this.initialChapterId,
    super.key,
  });

  final String storyId;
  final String? initialChapterId;

  @override
  ConsumerState<StoryReaderScreen> createState() => _StoryReaderScreenState();
}

class _StoryReaderScreenState extends ConsumerState<StoryReaderScreen> {
  PageController? pages;
  int chapterIndex = 0;
  String? recordedStory;
  ReadingPreferences? savedPreferences;
  String? savedChapterId;
  bool readerStateLoaded = false;
  bool controlsVisible = true;

  String? get accountId => ref.read(authControllerProvider).user?.id;

  @override
  void initState() {
    super.initState();
    _loadReaderState();
    ref.listenManual(authControllerProvider.select((state) => state.user?.id), (
      previous,
      next,
    ) {
      if (previous != next) _loadReaderState(resetPages: true);
    });
  }

  Future<void> _loadReaderState({bool resetPages = false}) async {
    final account = accountId;
    final values = await Future.wait<Object?>([
      ref.read(readingPreferencesRepositoryProvider).load(account),
      ref
          .read(readingProgressRepositoryProvider)
          .lastChapter(account, widget.storyId),
    ]);
    if (!mounted || account != accountId) return;
    if (resetPages) {
      final previous = pages;
      pages = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => previous?.dispose());
    }
    setState(() {
      savedPreferences = values[0] as ReadingPreferences?;
      savedChapterId = values[1] as String?;
      readerStateLoaded = true;
    });
  }

  ReadingPreferences _preferences(BuildContext context) =>
      savedPreferences ??
      ReadingPreferences.defaults(
        darkApplicationTheme: Theme.of(context).brightness == Brightness.dark,
      );

  AppReadingPalette _palette(BuildContext context) =>
      switch (_preferences(context).appearance) {
        ReadingAppearance.light => AppReadingPalette.light,
        ReadingAppearance.sepia => AppReadingPalette.sepia,
        ReadingAppearance.dark => AppReadingPalette.dark,
      };

  Future<void> _savePreferences(ReadingPreferences preferences) async {
    setState(() => savedPreferences = preferences);
    try {
      await ref
          .read(readingPreferencesRepositoryProvider)
          .save(accountId, preferences);
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          message: 'Reading preferences could not be saved on this device.',
          variant: AppToastVariant.warning,
        );
      }
    }
  }

  Future<void> _resetPreferences() async {
    final defaults = ReadingPreferences.defaults(
      darkApplicationTheme: Theme.of(context).brightness == Brightness.dark,
    );
    setState(() => savedPreferences = defaults);
    try {
      await ref.read(readingPreferencesRepositoryProvider).reset(accountId);
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          message: 'Reading preferences could not be reset on this device.',
          variant: AppToastVariant.warning,
        );
      }
    }
  }

  Future<void> _showPreferences() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: _palette(context).background,
      builder: (_) => ReadingPreferencesSheet(
        initialPreferences: _preferences(context),
        onChanged: _savePreferences,
        onReset: _resetPreferences,
      ),
    );
  }

  void _leaveReader() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/stories');
    }
  }

  Future<void> _rememberChapter(TextStory story, int index) async {
    try {
      await ref
          .read(readingProgressRepositoryProvider)
          .saveLastChapter(accountId, story.id, story.chapters[index].id);
    } catch (_) {
      if (!mounted) return;
      showAppToast(
        context,
        message: 'Current chapter could not be saved on this device.',
        variant: AppToastVariant.warning,
      );
    }
  }

  void recordOpenedStory(TextStory story) {
    final account = ref.read(authControllerProvider).user?.id;
    final key = '${account ?? 'guest'}:${story.id}';
    if (story.chapters.isEmpty || recordedStory == key) return;
    recordedStory = key;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        await ref
            .read(readingHistoryRepositoryProvider)
            .markOpened(account, story.id);
        if (mounted) ref.invalidate(openedStoriesProvider);
      } catch (_) {
        if (mounted) {
          showAppToast(
            context,
            message: 'Reading history could not be saved on this device.',
            variant: AppToastVariant.warning,
          );
        }
      }
    });
  }

  @override
  void dispose() {
    pages?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant StoryReaderScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.storyId != widget.storyId ||
        oldWidget.initialChapterId != widget.initialChapterId) {
      final previous = pages;
      pages = null;
      chapterIndex = 0;
      readerStateLoaded = false;
      savedChapterId = null;
      WidgetsBinding.instance.addPostFrameCallback((_) => previous?.dispose());
      _loadReaderState();
    }
  }

  @override
  Widget build(BuildContext context) {
    final preferences = _preferences(context);
    final palette = _palette(context);
    final background = readerStateLoaded
        ? palette.background
        : AppColors.darkReadingBackground;
    final baseTheme = Theme.of(context);
    final readerTheme = baseTheme.copyWith(
      colorScheme: baseTheme.colorScheme.copyWith(
        surface: background,
        onSurface: readerStateLoaded ? palette.text : AppColors.darkReadingText,
        primary: readerStateLoaded ? palette.accent : AppColors.darkPrimary,
        outline: readerStateLoaded ? palette.border : AppColors.darkBorder,
      ),
      textTheme: baseTheme.textTheme.apply(
        bodyColor: readerStateLoaded ? palette.text : AppColors.darkReadingText,
        displayColor: readerStateLoaded
            ? palette.text
            : AppColors.darkReadingText,
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: baseTheme.outlinedButtonTheme.style?.copyWith(
          foregroundColor: WidgetStatePropertyAll(
            readerStateLoaded ? palette.accent : AppColors.darkPrimary,
          ),
          side: WidgetStatePropertyAll(
            BorderSide(
              color: readerStateLoaded ? palette.border : AppColors.darkBorder,
            ),
          ),
        ),
      ),
    );
    return Scaffold(
      backgroundColor: background,
      body: Theme(
        data: readerTheme,
        child: !readerStateLoaded
            ? const AppLoadingIndicator(label: 'Preparing reader')
            : ref
                  .watch(publicStoryProvider(widget.storyId))
                  .when(
                    loading: () =>
                        const AppLoadingIndicator(label: 'Opening story'),
                    error: (_, _) => AppErrorState(
                      message: 'This published story could not be opened.',
                      onRetry: () =>
                          ref.invalidate(publicStoryProvider(widget.storyId)),
                    ),
                    data: (story) {
                      recordOpenedStory(story);
                      if (pages == null) {
                        final requestedChapter =
                            widget.initialChapterId ?? savedChapterId;
                        final target = story.chapters.indexWhere(
                          (chapter) => chapter.id == requestedChapter,
                        );
                        chapterIndex = target < 0 ? 0 : target;
                        pages = PageController(initialPage: chapterIndex);
                        if (story.chapters.isNotEmpty) {
                          unawaited(_rememberChapter(story, chapterIndex));
                        }
                      }
                      return _BookReader(
                        story: story,
                        pages: pages!,
                        chapterIndex: chapterIndex,
                        preferences: preferences,
                        palette: palette,
                        controlsVisible: controlsVisible,
                        accountId: accountId,
                        onBack: _leaveReader,
                        onPreferences: _showPreferences,
                        onControlsVisibilityChanged: (visible) =>
                            setState(() => controlsVisible = visible),
                        onChapterChanged: (value) {
                          setState(() => chapterIndex = value);
                          unawaited(_rememberChapter(story, value));
                        },
                      );
                    },
                  ),
      ),
      bottomNavigationBar: DanivixNavigationBar(
        selectedIndex: 1,
        onDestinationSelected: (index) {
          const destinations = ['/', '/stories', '/community', '/profile'];
          context.go(destinations[index]);
        },
        destinations: ref.watch(authControllerProvider).user == null
            ? AppShell.destinations.take(3).toList()
            : AppShell.destinations,
      ),
    );
  }
}

class _BookReader extends ConsumerWidget {
  const _BookReader({
    required this.story,
    required this.pages,
    required this.chapterIndex,
    required this.preferences,
    required this.palette,
    required this.controlsVisible,
    required this.accountId,
    required this.onBack,
    required this.onPreferences,
    required this.onControlsVisibilityChanged,
    required this.onChapterChanged,
  });

  final TextStory story;
  final PageController pages;
  final int chapterIndex;
  final ReadingPreferences preferences;
  final AppReadingPalette palette;
  final bool controlsVisible;
  final String? accountId;
  final VoidCallback onBack;
  final VoidCallback onPreferences;
  final ValueChanged<bool> onControlsVisibilityChanged;
  final ValueChanged<int> onChapterChanged;

  void _moveTo(BuildContext context, int index) {
    pages.animateToPage(
      index,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.standard,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (story.chapters.isEmpty) {
      return const SafeArea(
        child: AppEmptyState(
          title: 'No chapters yet',
          message: 'This published story has no readable chapters.',
        ),
      );
    }
    final progressRepository = ref.watch(readingProgressRepositoryProvider);
    final horizontalInset = MediaQuery.sizeOf(context).width < 600
        ? AppSpacing.ml
        : AppSpacing.xl;
    final pageInset = MediaQuery.sizeOf(context).width < 600
        ? 0.0
        : AppSpacing.xl;
    return SafeArea(
      bottom: false,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
            if (chapterIndex > 0) _moveTo(context, chapterIndex - 1);
          },
          const SingleActivator(LogicalKeyboardKey.arrowRight): () {
            if (chapterIndex < story.chapters.length - 1) {
              _moveTo(context, chapterIndex + 1);
            }
          },
        },
        child: Focus(
          autofocus: true,
          child: Stack(
            children: [
              Column(
                children: [
                  if (controlsVisible)
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppStoryLayout.readerChromeMaxWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalInset,
                          ),
                          child: StoryReaderHeader(
                            story: story,
                            chapter: story.chapters[chapterIndex],
                            chapterIndex: chapterIndex,
                            palette: palette,
                            onBack: onBack,
                            onPreferences: onPreferences,
                            onHideControls: () =>
                                onControlsVisibilityChanged(false),
                          ),
                        ),
                      ),
                    ),
                  if (controlsVisible)
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppStoryLayout.readerChromeMaxWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalInset,
                            AppSpacing.xxs,
                            horizontalInset,
                            0,
                          ),
                          child: _ReaderControls(
                            story: story,
                            chapterIndex: chapterIndex,
                            palette: palette,
                            onChapterSelected: (index) =>
                                _moveTo(context, index),
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AppStoryLayout.readerChromeMaxWidth,
                        ),
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(
                            pageInset,
                            controlsVisible ? AppSpacing.xxs : 0,
                            pageInset,
                            AppSpacing.xs,
                          ),
                          child: ClipRRect(
                            key: const ValueKey('reader-paper-card'),
                            borderRadius: BorderRadius.circular(AppRadii.card),
                            child: PageView.builder(
                              controller: pages,
                              itemCount: story.chapters.length,
                              onPageChanged: onChapterChanged,
                              itemBuilder: (context, index) => ChapterReadingPage(
                                key: ValueKey(
                                  'chapter-page-${story.chapters[index].id}',
                                ),
                                story: story,
                                chapter: story.chapters[index],
                                chapterIndex: index,
                                preferences: preferences,
                                palette: palette,
                                progressRepository: progressRepository,
                                accountId: accountId,
                                onPrevious: index == 0
                                    ? null
                                    : () => _moveTo(context, index - 1),
                                onNext: index == story.chapters.length - 1
                                    ? null
                                    : () => _moveTo(context, index + 1),
                                onFinish: () => context.go('/stories'),
                                onPersistenceError: () => showAppToast(
                                  context,
                                  message:
                                      'Reading position could not be saved on this device.',
                                  variant: AppToastVariant.warning,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (!controlsVisible)
                Positioned(
                  top: AppSpacing.xs,
                  right: horizontalInset,
                  child: Material(
                    color: palette.background,
                    shape: CircleBorder(
                      side: BorderSide(color: palette.border),
                    ),
                    child: IconButton(
                      tooltip: 'Show reading controls',
                      onPressed: () => onControlsVisibilityChanged(true),
                      icon: AppIcon(
                        AppIcons.visibilityOutlined,
                        color: palette.text,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReaderControls extends StatelessWidget {
  const _ReaderControls({
    required this.story,
    required this.chapterIndex,
    required this.palette,
    required this.onChapterSelected,
  });

  final TextStory story;
  final int chapterIndex;
  final AppReadingPalette palette;
  final ValueChanged<int> onChapterSelected;

  @override
  Widget build(BuildContext context) {
    final chapter = story.chapters[chapterIndex];
    return ColoredBox(
      color: palette.background,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xs,
          AppSpacing.xxs,
          AppSpacing.xs,
          AppSpacing.xs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Theme(
              data: Theme.of(context).copyWith(
                colorScheme: Theme.of(context).colorScheme.copyWith(
                  surface: palette.background,
                  onSurface: palette.text,
                  primary: palette.accent,
                  outline: palette.border,
                ),
                textTheme: Theme.of(context).textTheme.apply(
                  bodyColor: palette.text,
                  displayColor: palette.text,
                ),
                inputDecorationTheme: Theme.of(context).inputDecorationTheme
                    .copyWith(
                      fillColor: palette.background,
                      labelStyle: TextStyle(color: palette.secondaryText),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AppRadii.input),
                        borderSide: BorderSide(color: palette.border),
                      ),
                    ),
              ),
              child: AppSelectField<int>(
                key: ValueKey(chapterIndex),
                label: 'Chapter',
                value: chapterIndex,
                icon: AppIcons.menuBookOutlined,
                onChanged: (value) {
                  if (value != null) onChapterSelected(value);
                },
                items: List.generate(
                  story.chapters.length,
                  (index) => DropdownMenuItem(
                    value: index,
                    child: Text(
                      'Chapter ${index + 1} of ${story.chapters.length} · ${story.chapters[index].title}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Theme(
              data: Theme.of(context).copyWith(
                chipTheme: Theme.of(context).chipTheme.copyWith(
                  backgroundColor: palette.background,
                  labelStyle: TextStyle(
                    color: palette.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(color: palette.border),
                ),
                iconTheme: IconThemeData(color: palette.text, size: 18),
              ),
              child: ChapterReaderPresence(
                key: ValueKey(chapter.id),
                storyId: story.id,
                chapterId: chapter.id,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({required this.story});

  final TextStory story;

  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      minTileHeight: 84,
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        child: AppIcon(
          story.isPublished ? AppIcons.public : AppIcons.menuBookOutlined,
        ),
      ),
      title: Text(story.title),
      subtitle: Text(
        '${story.chapters.length} chapter${story.chapters.length == 1 ? '' : 's'} · ${story.status}',
      ),
      trailing: const AppIcon(AppIcons.chevronRight),
      onTap: () => context.push('/stories/${story.id}/edit'),
    ),
  );
}

class CreateStoryScreen extends ConsumerStatefulWidget {
  const CreateStoryScreen({super.key});

  @override
  ConsumerState<CreateStoryScreen> createState() => _CreateStoryScreenState();
}

class _CreateStoryScreenState extends ConsumerState<CreateStoryScreen> {
  final title = TextEditingController();
  final synopsis = TextEditingController();
  bool saving = false;
  String? error;

  @override
  void dispose() {
    title.dispose();
    synopsis.dispose();
    super.dispose();
  }

  Future<void> create() async {
    if (saving) return;
    if (title.text.trim().isEmpty || synopsis.text.trim().isEmpty) {
      setState(() {
        error = 'Add a title and synopsis to start your story.';
      });
      return;
    }
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final story = await ref
          .read(storyRepositoryProvider)
          .create(title: title.text.trim(), synopsis: synopsis.text.trim());
      ref.invalidate(storiesProvider);
      if (mounted) context.go('/stories/${story.id}/edit');
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          error = 'The story could not be created. Please try again.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('New Story')),
    body: CinematicBackground(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            'Start with the words.',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Your draft stays private until you publish it. Writing and publishing are free.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(controller: title, label: 'Story title'),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: synopsis,
            minLines: 4,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: 'Synopsis',
              alignLabelWithHint: true,
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: AppSpacing.md),
            StatusPanel(message: error!, error: true),
          ],
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: saving ? 'Creating…' : 'Create Free Draft',
            loading: saving,
            onPressed: saving ? null : create,
          ),
        ],
      ),
    ),
  );
}

class StoryEditorScreen extends ConsumerWidget {
  const StoryEditorScreen({required this.storyId, super.key});

  final String storyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppTopBar(
      title: 'Story Editor',
      actions: [
        IconButton(
          tooltip: 'Back to stories',
          onPressed: () => context.go('/create'),
          icon: const AppIcon(AppIcons.libraryBooksOutlined),
        ),
      ],
    ),
    body: CinematicBackground(
      child: ref
          .watch(storyProvider(storyId))
          .when(
            loading: () => const AppLoadingIndicator(label: 'Opening story'),
            error: (_, _) => AppErrorState(
              message: 'This story could not be opened.',
              onRetry: () => ref.invalidate(storyProvider(storyId)),
            ),
            data: (story) => _StoryEditorBody(story: story),
          ),
    ),
  );
}

class _StoryEditorBody extends ConsumerStatefulWidget {
  const _StoryEditorBody({required this.story});

  final TextStory story;

  @override
  ConsumerState<_StoryEditorBody> createState() => _StoryEditorBodyState();
}

class _StoryEditorBodyState extends ConsumerState<_StoryEditorBody> {
  late List<TextChapter> chapters;
  TextChapter? active;
  final chapterTitle = TextEditingController();
  final chapterContent = TextEditingController();
  bool saving = false;
  String? message;

  @override
  void initState() {
    super.initState();
    chapters = [...widget.story.chapters];
    if (chapters.isNotEmpty) select(chapters.first);
  }

  @override
  void dispose() {
    chapterTitle.dispose();
    chapterContent.dispose();
    super.dispose();
  }

  void select(TextChapter chapter) {
    active = chapter;
    chapterTitle.text = chapter.title;
    chapterContent.text = chapter.content;
  }

  Future<void> addChapter() async {
    if (saving || widget.story.isPublished) return;
    setState(() => saving = true);
    try {
      final chapter = await ref
          .read(storyRepositoryProvider)
          .addChapter(
            widget.story.id,
            title: 'Chapter ${chapters.length + 1}',
            content: '',
          );
      setState(() {
        chapters.add(chapter);
        select(chapter);
        saving = false;
        message = 'Chapter added. Start writing below.';
      });
    } catch (_) {
      setState(() {
        saving = false;
        message = 'The chapter could not be added.';
      });
    }
  }

  Future<void> saveChapter() async {
    final chapter = active;
    if (chapter == null || saving || widget.story.isPublished) return;
    setState(() => saving = true);
    try {
      final updated = await ref
          .read(storyRepositoryProvider)
          .updateChapter(
            widget.story.id,
            chapter.id,
            title: chapterTitle.text.trim(),
            content: chapterContent.text,
          );
      setState(() {
        chapters = chapters
            .map((item) => item.id == updated.id ? updated : item)
            .toList();
        active = updated;
        saving = false;
        message = 'Chapter saved.';
      });
    } catch (_) {
      setState(() {
        saving = false;
        message = 'Your changes could not be saved.';
      });
    }
  }

  Future<void> publish() async {
    if (saving || widget.story.isPublished) return;
    setState(() => saving = true);
    try {
      await ref.read(storyRepositoryProvider).publish(widget.story.id);
      ref.invalidate(storiesProvider);
      ref.invalidate(storyProvider(widget.story.id));
      if (mounted) context.go('/create');
    } catch (_) {
      if (mounted) {
        setState(() {
          saving = false;
          message =
              'Add a synopsis and complete every chapter before publishing.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.lg),
    children: [
      Text(widget.story.title, style: Theme.of(context).textTheme.displaySmall),
      const SizedBox(height: AppSpacing.xs),
      Text(
        widget.story.isPublished
            ? 'Published story'
            : 'Private draft · Free writing',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: AppSpacing.lg),
      Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xs,
        children: [
          for (final chapter in chapters)
            ChoiceChip(
              label: Text(chapter.title),
              selected: active?.id == chapter.id,
              onSelected: (_) => setState(() => select(chapter)),
            ),
          ActionChip(
            avatar: const AppIcon(AppIcons.add, size: 18),
            label: const Text('Add chapter'),
            onPressed: widget.story.isPublished ? null : addChapter,
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.lg),
      if (active != null) ...[
        TextField(
          controller: chapterTitle,
          readOnly: widget.story.isPublished,
          decoration: const InputDecoration(labelText: 'Chapter title'),
        ),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: chapterContent,
          readOnly: widget.story.isPublished,
          minLines: 14,
          maxLines: null,
          decoration: const InputDecoration(
            labelText: 'Chapter content',
            alignLabelWithHint: true,
            hintText: 'Begin this chapter…',
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(
          label: saving ? 'Saving…' : 'Save Chapter',
          loading: saving,
          onPressed: widget.story.isPublished ? null : saveChapter,
        ),
      ] else
        const AppEmptyState(
          title: 'Your first chapter is waiting',
          message: 'Add a chapter to begin writing.',
        ),
      if (message != null) ...[
        const SizedBox(height: AppSpacing.md),
        StatusPanel(message: message!),
      ],
      if (!widget.story.isPublished) ...[
        const SizedBox(height: AppSpacing.xl),
        SecondaryButton(
          label: 'Publish Story for Free',
          onPressed: saving ? null : publish,
        ),
      ],
    ],
  );
}
