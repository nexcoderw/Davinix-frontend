import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_components.dart';
import '../../movies/presentation/providers/movie_providers.dart';
import 'studio_providers.dart';

class StudioPage extends StatelessWidget {
  const StudioPage({required this.title, required this.child, super.key});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: CinematicBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: child,
        ),
      ),
    ),
  );
}

String studioError(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['detail'] != null) return data['detail'].toString();
  }
  return 'The studio request could not be completed. Please try again.';
}

class CreatorDashboardScreen extends ConsumerWidget {
  const CreatorDashboardScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => StudioPage(
    title: 'Creation Studio',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Your stories', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Develop original movies from script to moderated publication.',
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Create a story',
          icon: Icons.add,
          onPressed: () => context.push('/studio/projects/new'),
        ),
        const SizedBox(height: AppSpacing.sm),
        SecondaryButton(
          label: 'AI Credit Wallet',
          onPressed: () => context.push('/credits/wallet'),
        ),
        const SizedBox(height: AppSpacing.lg),
        ref
            .watch(studioProjectsProvider)
            .when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  StatusPanel(message: studioError(error), error: true),
              data: (projects) => projects.isEmpty
                  ? const StatusPanel(
                      message:
                          'No projects yet. Start with an original story concept.',
                    )
                  : Column(
                      children: projects
                          .map(
                            (project) => Card(
                              child: ListTile(
                                leading: const Icon(
                                  Icons.movie_creation_outlined,
                                ),
                                title: Text(project.title),
                                subtitle: Text(
                                  '${project.genreName} • ${project.status.replaceAll('_', ' ')}',
                                ),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () => context.push(
                                  '/studio/projects/${project.id}/script',
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
            ),
      ],
    ),
  );
}

class CreateProjectScreen extends ConsumerStatefulWidget {
  const CreateProjectScreen({super.key});
  @override
  ConsumerState<CreateProjectScreen> createState() =>
      _CreateProjectScreenState();
}

class _CreateProjectScreenState extends ConsumerState<CreateProjectScreen> {
  final title = TextEditingController(),
      description = TextEditingController(),
      concept = TextEditingController();
  String? selectedGenre;
  bool saving = false;
  String? error;
  @override
  void dispose() {
    title.dispose();
    description.dispose();
    concept.dispose();
    super.dispose();
  }

  Future<void> save() async {
    setState(() {
      saving = true;
      error = null;
    });
    try {
      final project = await ref.read(studioRepositoryProvider).createProject({
        'title': title.text.trim(),
        'description': description.text.trim(),
        'story_concept': concept.text.trim(),
        'genre': selectedGenre,
        'language': 'English',
        'intended_audience': 'General audience',
        'estimated_duration_minutes': 8,
        'visual_style': 'Cinematic',
        'target_format': 'short_film',
      });
      ref.invalidate(studioProjectsProvider);
      if (mounted) context.go('/studio/projects/${project.id}/script');
    } catch (value) {
      setState(() => error = studioError(value));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => StudioPage(
    title: 'Create Story',
    child: Column(
      children: [
        AppTextField(controller: title, label: 'Story title'),
        const SizedBox(height: AppSpacing.md),
        AppTextField(controller: description, label: 'Short description'),
        const SizedBox(height: AppSpacing.md),
        AppTextField(controller: concept, label: 'Story concept'),
        const SizedBox(height: AppSpacing.md),
        ref
            .watch(genresProvider)
            .when(
              loading: () => const LinearProgressIndicator(),
              error: (value, _) =>
                  StatusPanel(message: studioError(value), error: true),
              data: (genres) => DropdownButtonFormField<String>(
                initialValue: selectedGenre,
                decoration: const InputDecoration(labelText: 'Genre'),
                items: genres
                    .map(
                      (genre) => DropdownMenuItem(
                        value: genre.id,
                        child: Text(genre.name),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => selectedGenre = value),
              ),
            ),
        if (error != null) ...[
          const SizedBox(height: AppSpacing.md),
          StatusPanel(message: error!, error: true),
        ],
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Create project',
          loading: saving,
          onPressed: save,
        ),
      ],
    ),
  );
}

class ScriptEditorScreen extends ConsumerStatefulWidget {
  const ScriptEditorScreen({required this.projectId, super.key});
  final String projectId;
  @override
  ConsumerState<ScriptEditorScreen> createState() => _ScriptEditorScreenState();
}

class _ScriptEditorScreenState extends ConsumerState<ScriptEditorScreen> {
  final content = TextEditingController();
  bool initialized = false;
  String? notice;
  @override
  void dispose() {
    content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final script = ref.watch(studioScriptProvider(widget.projectId));
    return StudioPage(
      title: 'AI Script Editor',
      child: script.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => StatusPanel(message: studioError(e), error: true),
        data: (value) {
          if (!initialized) {
            content.text = value.content;
            initialized = true;
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Version ${value.version} • edits are revisioned'),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: content,
                minLines: 14,
                maxLines: 24,
                decoration: const InputDecoration(labelText: 'Screenplay'),
              ),
              if (notice != null) ...[
                const SizedBox(height: AppSpacing.md),
                StatusPanel(message: notice!),
              ],
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: 'Save revision',
                onPressed: () async {
                  try {
                    await ref
                        .read(studioRepositoryProvider)
                        .saveScript(widget.projectId, content.text);
                    ref.invalidate(studioScriptProvider(widget.projectId));
                    setState(() => notice = 'Revision saved.');
                  } catch (e) {
                    setState(() => notice = studioError(e));
                  }
                },
              ),
              TextButton(
                onPressed: () => context.push(
                  '/studio/projects/${widget.projectId}/characters',
                ),
                child: const Text('Continue to characters'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class CharacterCreationScreen extends ConsumerStatefulWidget {
  const CharacterCreationScreen({required this.projectId, super.key});
  final String projectId;
  @override
  ConsumerState<CharacterCreationScreen> createState() => _CharacterState();
}

class _CharacterState extends ConsumerState<CharacterCreationScreen> {
  final name = TextEditingController(),
      role = TextEditingController(),
      biography = TextEditingController();
  String? notice;
  @override
  Widget build(BuildContext context) => StudioPage(
    title: 'Character Creation',
    child: Column(
      children: [
        AppTextField(controller: name, label: 'Character name'),
        const SizedBox(height: AppSpacing.md),
        AppTextField(controller: role, label: 'Role'),
        const SizedBox(height: AppSpacing.md),
        AppTextField(controller: biography, label: 'Biography'),
        if (notice != null) ...[
          const SizedBox(height: AppSpacing.md),
          StatusPanel(message: notice!),
        ],
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Add character',
          onPressed: () async {
            try {
              await ref
                  .read(studioRepositoryProvider)
                  .addCharacter(widget.projectId, {
                    'name': name.text,
                    'role': role.text,
                    'biography': biography.text,
                    'likeness_consent_confirmed': false,
                  });
              setState(() => notice = 'Character added.');
            } catch (e) {
              setState(() => notice = studioError(e));
            }
          },
        ),
        TextButton(
          onPressed: () =>
              context.push('/studio/projects/${widget.projectId}/scenes'),
          child: const Text('Continue to scenes'),
        ),
      ],
    ),
  );
}

class SceneEditorScreen extends ConsumerStatefulWidget {
  const SceneEditorScreen({required this.projectId, super.key});
  final String projectId;
  @override
  ConsumerState<SceneEditorScreen> createState() => _SceneState();
}

class _SceneState extends ConsumerState<SceneEditorScreen> {
  final title = TextEditingController(),
      description = TextEditingController(),
      prompt = TextEditingController();
  String? notice;
  @override
  Widget build(BuildContext context) => StudioPage(
    title: 'Scene Editor',
    child: Column(
      children: [
        AppTextField(controller: title, label: 'Scene title'),
        const SizedBox(height: AppSpacing.md),
        AppTextField(controller: description, label: 'Action'),
        const SizedBox(height: AppSpacing.md),
        AppTextField(controller: prompt, label: 'Visual direction'),
        if (notice != null) ...[
          const SizedBox(height: AppSpacing.md),
          StatusPanel(message: notice!),
        ],
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Add scene',
          onPressed: () async {
            try {
              await ref
                  .read(studioRepositoryProvider)
                  .addScene(widget.projectId, {
                    'scene_number': 1,
                    'title': title.text,
                    'description': description.text,
                    'visual_prompt': prompt.text,
                    'duration_target_seconds': 12,
                    'characters': [],
                  });
              setState(() => notice = 'Scene added.');
            } catch (e) {
              setState(() => notice = studioError(e));
            }
          },
        ),
        TextButton(
          onPressed: () =>
              context.push('/studio/projects/${widget.projectId}/generate'),
          child: const Text('Open generation'),
        ),
      ],
    ),
  );
}

class GenerationScreen extends StatelessWidget {
  const GenerationScreen({required this.projectId, super.key});
  final String projectId;
  @override
  Widget build(BuildContext context) => StudioPage(
    title: 'AI Video Generation',
    child: Column(
      children: [
        const CinematicArtwork(
          icon: Icons.auto_awesome,
          semanticLabel: 'AI generation preview',
        ),
        const SizedBox(height: AppSpacing.lg),
        const StatusPanel(
          message:
              'Paid generation is unavailable until credit reservation and an approved provider are configured.',
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(label: 'Generation unavailable', onPressed: null),
        TextButton(
          onPressed: () => context.push('/studio/projects/$projectId/preview'),
          child: const Text('Continue to preview'),
        ),
      ],
    ),
  );
}

class MoviePreviewScreen extends ConsumerStatefulWidget {
  const MoviePreviewScreen({required this.projectId, super.key});
  final String projectId;
  @override
  ConsumerState<MoviePreviewScreen> createState() => _PreviewState();
}

class _PreviewState extends ConsumerState<MoviePreviewScreen> {
  String? notice;
  @override
  Widget build(BuildContext context) => StudioPage(
    title: 'Movie Preview',
    child: Column(
      children: [
        const AspectRatio(
          aspectRatio: 16 / 9,
          child: Card(
            child: Center(child: Icon(Icons.play_circle_outline, size: 72)),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const StatusPanel(
          message:
              'A preview appears after private scene clips are ready. Export requires verified storage and FFmpeg.',
        ),
        if (notice != null) ...[
          const SizedBox(height: AppSpacing.md),
          StatusPanel(message: notice!, error: true),
        ],
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Request export',
          onPressed: () async {
            try {
              final value = await ref
                  .read(studioRepositoryProvider)
                  .requestExport(widget.projectId);
              setState(() => notice = 'Export status: ${value['status']}');
            } catch (e) {
              setState(() => notice = studioError(e));
            }
          },
        ),
        TextButton(
          onPressed: () =>
              context.push('/studio/projects/${widget.projectId}/publish'),
          child: const Text('Publication details'),
        ),
      ],
    ),
  );
}

class PublishMovieScreen extends ConsumerStatefulWidget {
  const PublishMovieScreen({required this.projectId, super.key});
  final String projectId;
  @override
  ConsumerState<PublishMovieScreen> createState() => _PublishState();
}

class _PublishState extends ConsumerState<PublishMovieScreen> {
  final rating = TextEditingController(text: 'PG-13'),
      warnings = TextEditingController(),
      disclosure = TextEditingController();
  bool rights = false;
  String? notice;
  @override
  Widget build(BuildContext context) => StudioPage(
    title: 'Publish Movie',
    child: Column(
      children: [
        AppTextField(controller: rating, label: 'Age rating'),
        const SizedBox(height: AppSpacing.md),
        AppTextField(controller: warnings, label: 'Content warnings'),
        const SizedBox(height: AppSpacing.md),
        AppTextField(controller: disclosure, label: 'AI disclosure'),
        CheckboxListTile(
          value: rights,
          onChanged: (value) => setState(() => rights = value ?? false),
          title: const Text('I own or license all submitted material.'),
        ),
        if (notice != null) StatusPanel(message: notice!),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(
          label: 'Submit for review',
          onPressed: () async {
            try {
              final value = await ref
                  .read(studioRepositoryProvider)
                  .submit(widget.projectId, {
                    'age_rating': rating.text,
                    'content_warnings': warnings.text,
                    'ai_disclosure': disclosure.text,
                    'rights_declaration': rights,
                  });
              setState(
                () => notice = 'Review status: ${value['review_status']}',
              );
            } catch (e) {
              setState(() => notice = studioError(e));
            }
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'Submission does not publish automatically. A moderator must review it.',
        ),
      ],
    ),
  );
}
