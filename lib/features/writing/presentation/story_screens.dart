import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_components.dart';
import '../domain/text_story.dart';
import '../../community/presentation/story_social_screens.dart';
import 'story_providers.dart';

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
              icon: Icons.edit_outlined,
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

class StoryReaderScreen extends ConsumerWidget {
  const StoryReaderScreen({required this.storyId, super.key});

  final String storyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Read Story')),
    body: CinematicBackground(
      child: ref
          .watch(publicStoryProvider(storyId))
          .when(
            loading: () => const AppLoadingIndicator(label: 'Opening story'),
            error: (_, _) => AppErrorState(
              message: 'This published story could not be opened.',
              onRetry: () => ref.invalidate(publicStoryProvider(storyId)),
            ),
            data: (story) => SelectionArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                children: [
                  Text(
                    story.genreName.isEmpty
                        ? 'DANIVIX STORY'
                        : story.genreName.toUpperCase(),
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.secondary,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    story.title,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  if (story.ownerName.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    TextButton(
                      onPressed: story.ownerProfileId == null
                          ? null
                          : () => context.push(
                              '/creators/${story.ownerProfileId}',
                            ),
                      child: Text('By ${story.ownerName}'),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    story.synopsis,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  for (final chapter in story.chapters) ...[
                    Text(
                      chapter.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      chapter.content,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyLarge?.copyWith(height: 1.75),
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                  ],
                  StoryEngagement(
                    storyId: story.id,
                    storyTitle: story.title,
                    ownerProfileId: story.ownerProfileId,
                    ownerUserId: story.ownerUserId,
                  ),
                ],
              ),
            ),
          ),
    ),
  );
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
        child: Icon(
          story.isPublished ? Icons.public : Icons.menu_book_outlined,
        ),
      ),
      title: Text(story.title),
      subtitle: Text(
        '${story.chapters.length} chapter${story.chapters.length == 1 ? '' : 's'} · ${story.status}',
      ),
      trailing: const Icon(Icons.chevron_right),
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
    appBar: AppBar(
      title: const Text('Story Editor'),
      actions: [
        IconButton(
          tooltip: 'Back to stories',
          onPressed: () => context.go('/create'),
          icon: const Icon(Icons.library_books_outlined),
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
            avatar: const Icon(Icons.add, size: 18),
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
