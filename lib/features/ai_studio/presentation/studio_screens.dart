import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_components.dart';
import '../../movies/presentation/providers/movie_providers.dart';
import 'studio_providers.dart';

class StudioPage extends StatelessWidget {
  const StudioPage({
    required this.title,
    required this.child,
    this.showTitle = true,
    super.key,
  });
  final String title;
  final Widget child;
  final bool showTitle;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CinematicBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (showTitle)
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    )
                  else
                    const Spacer(),
                  IconButton(
                    tooltip: 'Close',
                    iconSize: 34,
                    onPressed: () {
                      if (Navigator.of(context).canPop()) {
                        Navigator.of(context).pop();
                      } else {
                        context.go('/');
                      }
                    },
                    icon: const AppIcon(AppIcons.close),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

const _studioArtwork = <String>[
  'assets/images/home1.png',
  'assets/images/home3.png',
  'assets/images/home5.png',
];

class _StudioHeading extends StatelessWidget {
  const _StudioHeading(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: Theme.of(context).textTheme.displaySmall?.copyWith(fontSize: 40),
  );
}

class _StudioPanel extends StatelessWidget {
  const _StudioPanel({
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.surface.withValues(alpha: .72),
      borderRadius: BorderRadius.circular(AppRadii.xl),
      border: Border.all(color: AppColors.lavender.withValues(alpha: .72)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x22000000),
          blurRadius: 24,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: child,
  );
}

class _StudioArtwork extends StatelessWidget {
  const _StudioArtwork({required this.asset, this.aspectRatio = 1.05});
  final String asset;
  final double aspectRatio;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadii.xl),
    child: AspectRatio(
      aspectRatio: aspectRatio,
      child: Image.asset(asset, fit: BoxFit.cover),
    ),
  );
}

class _StudioGradientButton extends StatelessWidget {
  const _StudioGradientButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final AppIconData? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: onPressed == null ? .55 : 1,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surfaceElevated,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        boxShadow: const [
          BoxShadow(color: AppColors.primaryGlow, blurRadius: 22),
        ],
      ),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size.fromHeight(64),
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
        ),
        onPressed: loading ? null : onPressed,
        icon: loading
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : AppIcon(icon ?? AppIcons.arrowForward),
        label: Text(label, style: const TextStyle(fontSize: 18)),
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
    title: 'Creator Dashboard',
    showTitle: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Expanded(child: _StudioHeading('Creator\nDashboard')),
            Container(
              width: 82,
              height: 82,
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceElevated,
              ),
              child: const ClipOval(
                child: Image(
                  image: AssetImage('assets/images/home5.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        ref
            .watch(studioProjectsProvider)
            .when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) =>
                  StatusPanel(message: studioError(error), error: true),
              data: (projects) {
                final published = projects
                    .where((p) => p.status == 'published')
                    .length;
                final active = projects.length - published;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StudioPanel(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _Metric(
                            value: '${projects.length}',
                            label: 'Projects',
                          ),
                          _Metric(value: '$active', label: 'In progress'),
                          _Metric(value: '$published', label: 'Published'),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _StudioGradientButton(
                      label: 'Create New Movie',
                      icon: AppIcons.add,
                      onPressed: () => context.push('/studio/projects/new'),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Recent Projects',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (projects.isEmpty)
                      const StatusPanel(
                        message:
                            'No projects yet. Start with an original story concept.',
                      )
                    else
                      ...projects.take(3).toList().asMap().entries.map((entry) {
                        final project = entry.value;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: _ProjectCard(
                            title: project.title,
                            subtitle: project.genreName,
                            status: project.status,
                            asset:
                                _studioArtwork[entry.key %
                                    _studioArtwork.length],
                            onTap: () => context.push(
                              '/studio/projects/${project.id}/script',
                            ),
                          ),
                        );
                      }),
                    const SizedBox(height: AppSpacing.sm),
                    SecondaryButton(
                      label: 'AI Credit Wallet',
                      onPressed: () => context.push('/credits/wallet'),
                    ),
                  ],
                );
              },
            ),
      ],
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final String value;
  final String label;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(value, style: Theme.of(context).textTheme.headlineSmall),
      Text(label, style: Theme.of(context).textTheme.bodyMedium),
    ],
  );
}

class _ProjectCard extends StatelessWidget {
  const _ProjectCard({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.asset,
    required this.onTap,
  });
  final String title;
  final String subtitle;
  final String status;
  final String asset;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => _StudioPanel(
    padding: EdgeInsets.zero,
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadii.xl),
      onTap: onTap,
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(AppRadii.xl),
            ),
            child: Image.asset(
              asset,
              width: 130,
              height: 104,
              fit: BoxFit.cover,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle.isEmpty ? 'Original story' : subtitle),
                  const SizedBox(height: 6),
                  Text(
                    status.replaceAll('_', ' '),
                    style: const TextStyle(color: AppColors.lavender),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
  String selectedMode = 'idea';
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
    title: 'Create New Story',
    showTitle: false,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StudioHeading('Create\nNew Story'),
        const SizedBox(height: AppSpacing.xl),
        Text(
          'Start Your Story',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.md),
        ...[
          (
            'idea',
            AppIcons.lightbulbOutline,
            'From an Idea',
            'Turn your imagination into a story.',
          ),
          (
            'prompt',
            AppIcons.autoAwesome,
            'From a Prompt',
            'Describe your movie and shape its direction.',
          ),
          (
            'template',
            AppIcons.descriptionOutlined,
            'From a Template',
            'Begin with a guided story structure.',
          ),
          (
            'upload',
            AppIcons.uploadFileOutlined,
            'Upload a Script',
            'Script import is not available yet.',
          ),
        ].map(
          (mode) => Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _CreationModeCard(
              icon: mode.$2,
              title: mode.$3,
              subtitle: mode.$4,
              selected: selectedMode == mode.$1,
              enabled: mode.$1 != 'upload',
              onTap: () => setState(() => selectedMode = mode.$1),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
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
        _StudioGradientButton(
          label: 'Create project',
          loading: saving,
          icon: AppIcons.autoAwesome,
          onPressed: save,
        ),
      ],
    ),
  );
}

class _CreationModeCard extends StatelessWidget {
  const _CreationModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });
  final AppIconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Opacity(
    opacity: enabled ? 1 : .55,
    child: _StudioPanel(
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primaryDark
                    : AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(AppRadii.lg),
              ),
              child: AppIcon(icon, size: 36),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  Text(subtitle),
                ],
              ),
            ),
          ],
        ),
      ),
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
  bool saving = false;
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
              const _StudioHeading('AI Script Kingdom'),
              const SizedBox(height: AppSpacing.lg),
              _StudioPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Screenplay • Version ${value.version}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: content,
                      minLines: 18,
                      maxLines: 28,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        color: AppColors.lavender,
                        height: 1.65,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Write your screenplay…',
                        border: InputBorder.none,
                        filled: false,
                      ),
                    ),
                  ],
                ),
              ),
              if (notice != null) ...[
                const SizedBox(height: AppSpacing.md),
                StatusPanel(message: notice!),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      label: 'Save revision',
                      onPressed: () async {
                        setState(() => saving = true);
                        try {
                          await ref
                              .read(studioRepositoryProvider)
                              .saveScript(widget.projectId, content.text);
                          ref.invalidate(
                            studioScriptProvider(widget.projectId),
                          );
                          setState(() => notice = 'Revision saved.');
                        } catch (e) {
                          setState(() => notice = studioError(e));
                        } finally {
                          if (mounted) setState(() => saving = false);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _StudioGradientButton(
                      label: saving ? 'Saving' : 'Next',
                      onPressed: saving
                          ? null
                          : () => context.push(
                              '/studio/projects/${widget.projectId}/characters',
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'AI improvement remains unavailable until an approved provider and credit reservation are configured.',
                textAlign: TextAlign.center,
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
  void dispose() {
    name.dispose();
    role.dispose();
    biography.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StudioPage(
    title: 'Character Creation',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StudioHeading('Create Characters'),
        const SizedBox(height: AppSpacing.lg),
        const _StudioArtwork(
          asset: 'assets/images/home5.png',
          aspectRatio: 1.08,
        ),
        const SizedBox(height: AppSpacing.lg),
        const _StudioTabs(labels: ['Appearance', 'Personality', 'Voice']),
        const SizedBox(height: AppSpacing.lg),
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
        _StudioGradientButton(
          label: 'Save Character',
          icon: AppIcons.personAddAlt1,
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
  void dispose() {
    title.dispose();
    description.dispose();
    prompt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StudioPage(
    title: 'Scene Editor',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Text(
            'Scene 1',
            style: Theme.of(context).textTheme.displaySmall,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const _StudioArtwork(
          asset: 'assets/images/home5.png',
          aspectRatio: 1.05,
        ),
        const SizedBox(height: AppSpacing.lg),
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
        _StudioGradientButton(
          label: 'Save Scene',
          icon: AppIcons.autoAwesome,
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xxl),
        Text(
          'Generation is not configured',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: AppSpacing.xxl),
        Center(
          child: SizedBox.square(
            dimension: 240,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: 0,
                    strokeWidth: 22,
                    backgroundColor: AppColors.surfaceElevated,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    AppIcon(
                      AppIcons.lockOutline,
                      size: 54,
                      color: AppColors.lavender,
                    ),
                    SizedBox(height: 8),
                    Text(
                      '0%',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        const StatusPanel(
          message:
              'Paid generation is unavailable until credit reservation and an approved provider are configured.',
        ),
        const SizedBox(height: AppSpacing.lg),
        _StudioGradientButton(
          label: 'Generation unavailable',
          icon: AppIcons.autoAwesome,
          onPressed: null,
        ),
        TextButton(
          onPressed: () => context.push('/studio/projects/$projectId/preview'),
          child: const Text('Continue to preview'),
        ),
      ],
    ),
  );
}

class _StudioTabs extends StatelessWidget {
  const _StudioTabs({required this.labels});
  final List<String> labels;
  @override
  Widget build(BuildContext context) => Row(
    children: labels
        .asMap()
        .entries
        .map(
          (entry) => Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: entry.key == 0
                    ? AppColors.primaryDark
                    : AppColors.surface,
                border: Border.all(color: AppColors.lavender),
                borderRadius: BorderRadius.circular(AppRadii.xl),
              ),
              child: Text(
                entry.value,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        )
        .toList(),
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
    title: 'Movie Preview / Editing',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StudioArtwork(
          asset: 'assets/images/home5.png',
          aspectRatio: 1.05,
        ),
        const SizedBox(height: AppSpacing.md),
        const LinearProgressIndicator(value: 0, minHeight: 6),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              AppIcon(AppIcons.undo, color: AppColors.disabled),
              AppIcon(AppIcons.contentCut, color: AppColors.disabled),
              AppIcon(AppIcons.skipPrevious, color: AppColors.disabled),
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primaryDark,
                child: AppIcon(AppIcons.playArrow, size: 34),
              ),
              AppIcon(AppIcons.skipNext, color: AppColors.disabled),
              AppIcon(AppIcons.redo, color: AppColors.disabled),
            ],
          ),
        ),
        _StudioPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Editing timeline',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              const Row(
                children: [
                  AppIcon(AppIcons.movieOutlined, color: AppColors.lavender),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(child: LinearProgressIndicator(value: 0)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Row(
                children: [
                  AppIcon(AppIcons.micNone, color: AppColors.lavender),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(child: LinearProgressIndicator(value: 0)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Row(
                children: [
                  AppIcon(AppIcons.musicNote, color: AppColors.lavender),
                  SizedBox(width: AppSpacing.sm),
                  Expanded(child: LinearProgressIndicator(value: 0)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const StatusPanel(
          message:
              'Preview and timeline controls activate only after private scene clips are ready. Export requires verified storage and FFmpeg.',
        ),
        if (notice != null) ...[
          const SizedBox(height: AppSpacing.md),
          StatusPanel(message: notice!, error: true),
        ],
        const SizedBox(height: AppSpacing.lg),
        _StudioGradientButton(
          label: 'Request export',
          icon: AppIcons.movieCreationOutlined,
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
  void dispose() {
    rating.dispose();
    warnings.dispose();
    disclosure.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => StudioPage(
    title: 'Publish Movie',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _StudioHeading('Publish Your Movie'),
        const SizedBox(height: AppSpacing.lg),
        const _StudioArtwork(
          asset: 'assets/images/home1.png',
          aspectRatio: .82,
        ),
        const SizedBox(height: AppSpacing.lg),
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
        _StudioGradientButton(
          label: 'Submit for review',
          icon: AppIcons.publishOutlined,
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
