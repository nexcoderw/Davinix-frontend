import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_components.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/widgets/navigation/profile_avatar_button.dart';
import '../../community/presentation/widgets/chapter_invite_sheet.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../domain/text_story.dart';
import '../../community/presentation/story_social_screens.dart';
import '../../shell/presentation/app_shell.dart';
import 'story_providers.dart';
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Reading history could not be saved on this device.',
              ),
            ),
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
      WidgetsBinding.instance.addPostFrameCallback((_) => previous?.dispose());
    }
  }

  Future<void> inviteFriend(TextStory story) async {
    if (story.chapters.isEmpty) return;
    final chapter = story.chapters[chapterIndex];
    if (!await requireAuthentication(context, ref, action: 'invite friends')) {
      return;
    }
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ChapterInviteSheet(
        storyId: story.id,
        chapterId: chapter.id,
        chapterTitle: chapter.title,
      ),
    );
  }

  void showDiscussion(TextStory story) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .78,
        minChildSize: .45,
        maxChildSize: .94,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.xl,
          ),
          children: [
            Text(
              'Story community',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            StoryEngagement(
              storyId: story.id,
              storyTitle: story.title,
              ownerProfileId: story.ownerProfileId,
              ownerUserId: story.ownerUserId,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: ref
        .watch(publicStoryProvider(widget.storyId))
        .when(
          loading: () => const AppLoadingIndicator(label: 'Opening story'),
          error: (_, _) => AppErrorState(
            message: 'This published story could not be opened.',
            onRetry: () => ref.invalidate(publicStoryProvider(widget.storyId)),
          ),
          data: (story) {
            recordOpenedStory(story);
            if (pages == null) {
              final target = story.chapters.indexWhere(
                (chapter) => chapter.id == widget.initialChapterId,
              );
              chapterIndex = target < 0 ? 0 : target;
              pages = PageController(initialPage: chapterIndex);
            }
            return _BookReader(
              story: story,
              pages: pages!,
              chapterIndex: chapterIndex,
              onChapterChanged: (value) => setState(() => chapterIndex = value),
              onDiscussion: () => showDiscussion(story),
              onInvite: () => inviteFriend(story),
            );
          },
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

class _BookReader extends ConsumerWidget {
  const _BookReader({
    required this.story,
    required this.pages,
    required this.chapterIndex,
    required this.onChapterChanged,
    required this.onDiscussion,
    required this.onInvite,
  });

  final TextStory story;
  final PageController pages;
  final int chapterIndex;
  final ValueChanged<int> onChapterChanged;
  final VoidCallback onDiscussion;
  final VoidCallback onInvite;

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
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _ReaderTopBar(
            avatarUrl: ref.watch(authControllerProvider).user?.avatarUrl ?? '',
            displayName:
                ref.watch(authControllerProvider).user?.displayName ?? '',
            signedIn: ref.watch(authControllerProvider).user != null,
            onCommunity: onDiscussion,
            onInvite: onInvite,
          ),
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: StoryReaderHeader(story: story),
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: ClipRRect(
                key: const ValueKey('reader-paper-card'),
                borderRadius: BorderRadius.circular(AppRadii.lg),
                child: Column(
                  children: [
                    _ReaderControls(
                      story: story,
                      chapterIndex: chapterIndex,
                      onChapterSelected: (index) => pages.animateToPage(
                        index,
                        duration: AppMotion.standard,
                        curve: Curves.easeOutCubic,
                      ),
                    ),
                    Expanded(
                      child: PageView.builder(
                        controller: pages,
                        itemCount: story.chapters.length,
                        onPageChanged: onChapterChanged,
                        itemBuilder: (context, index) => _ChapterPage(
                          story: story,
                          chapter: story.chapters[index],
                          chapterNumber: index + 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReaderTopBar extends StatelessWidget {
  const _ReaderTopBar({
    required this.avatarUrl,
    required this.displayName,
    required this.signedIn,
    required this.onCommunity,
    required this.onInvite,
  });

  final String avatarUrl;
  final String displayName;
  final bool signedIn;
  final VoidCallback onCommunity;
  final VoidCallback onInvite;

  @override
  Widget build(BuildContext context) => Container(
    height: 56,
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    decoration: const BoxDecoration(
      color: AppColors.background,
      border: Border(bottom: BorderSide(color: AppColors.surfaceElevated)),
    ),
    child: Row(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(AppRadii.md),
          onTap: () => context.go('/'),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Image.asset(
              'assets/images/logo.png',
              width: 48,
              height: 48,
              semanticLabel: 'DANIVIX home',
            ),
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Invite a friend',
          onPressed: onInvite,
          icon: const AppIcon(AppIcons.peopleOutline, size: 20),
        ),
        IconButton.filledTonal(
          tooltip: 'Story community',
          onPressed: onCommunity,
          icon: const AppIcon(AppIcons.forumOutlined, size: 20),
        ),
        const SizedBox(width: AppSpacing.xs),
        if (signedIn)
          ProfileAvatarButton(
            avatarUrl: avatarUrl,
            displayName: displayName,
            onPressed: () => context.go('/profile'),
          )
        else
          TextButton.icon(
            onPressed: () => context.push('/login'),
            icon: const AppIcon(AppIcons.loginRounded, size: 16),
            label: const Text('Sign in'),
          ),
      ],
    ),
  );
}

class _ReaderControls extends StatelessWidget {
  const _ReaderControls({
    required this.story,
    required this.chapterIndex,
    required this.onChapterSelected,
  });

  final TextStory story;
  final int chapterIndex;
  final ValueChanged<int> onChapterSelected;

  @override
  Widget build(BuildContext context) {
    final chapter = story.chapters[chapterIndex];
    return ColoredBox(
      color: AppColors.readerPaperAlt,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 72,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.readerPaper,
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(
                  color: AppColors.readerMuted.withValues(alpha: .25),
                ),
              ),
              child: DropdownButtonHideUnderline(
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
            ),
            const SizedBox(height: AppSpacing.xs),
            Theme(
              data: Theme.of(context).copyWith(
                chipTheme: Theme.of(context).chipTheme.copyWith(
                  backgroundColor: AppColors.readerPaper,
                  labelStyle: const TextStyle(
                    color: AppColors.readerInk,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(
                    color: AppColors.readerMuted.withValues(alpha: .18),
                  ),
                ),
                iconTheme: const IconThemeData(
                  color: AppColors.readerInk,
                  size: 18,
                ),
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

class _ChapterPage extends StatelessWidget {
  const _ChapterPage({
    required this.story,
    required this.chapter,
    required this.chapterNumber,
  });

  final TextStory story;
  final TextChapter chapter;
  final int chapterNumber;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.zero,
    child: DecoratedBox(
      decoration: BoxDecoration(color: AppColors.readerPaper),
      child: SelectionArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                chapter.title,
                style: const TextStyle(
                  color: AppColors.readerInk,
                  fontFamily: 'Outfit',
                  fontSize: 28,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _DropCapBody(content: chapter.content),
              const SizedBox(height: AppSpacing.xl),
              const Divider(color: AppColors.readerPaperAlt),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  const Text(
                    'DANIVIX',
                    style: TextStyle(
                      color: AppColors.readerMuted,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$chapterNumber',
                    style: const TextStyle(
                      color: AppColors.readerMuted,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              const Center(
                child: Text(
                  'Swipe or scroll sideways to turn chapters. Arrow keys also work.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.readerMuted, fontSize: 10),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DropCapBody extends StatelessWidget {
  const _DropCapBody({required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    final normalized = content.trimLeft();
    if (normalized.isEmpty) {
      return const Text(
        'This chapter has no text yet.',
        style: TextStyle(color: AppColors.readerMuted),
      );
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: normalized.substring(0, 1),
            style: const TextStyle(
              color: AppColors.primary,
              fontFamily: 'Outfit',
              fontSize: 52,
              height: .75,
              fontWeight: FontWeight.w800,
            ),
          ),
          TextSpan(
            text: normalized.substring(1),
            style: const TextStyle(
              color: AppColors.readerInk,
              fontFamily: 'Outfit',
              fontSize: 16,
              height: 1.75,
            ),
          ),
        ],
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
