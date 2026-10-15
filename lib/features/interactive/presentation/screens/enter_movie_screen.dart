import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../movies/presentation/widgets/cinematic_movie_widgets.dart';
import '../providers/interactive_providers.dart';

class EnterMovieScreen extends ConsumerWidget {
  const EnterMovieScreen({required this.movieId, super.key});
  final String movieId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final story = ref.watch(interactiveStoryProvider(movieId));
    return Scaffold(
      body: story.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: StatusPanel(
            message: 'This interactive experience is unavailable.',
            error: true,
          ),
        ),
        data: (value) => Stack(
          fit: StackFit.expand,
          children: [
            const MovieArtwork(fallbackAsset: 'assets/images/home7.png'),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.cinematicScrim],
                  stops: [0.4, 0.78],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.topRight,
                      child: IconButton(
                        tooltip: 'Close',
                        onPressed: () => context.pop(),
                        iconSize: 36,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'ENTER\nTHE MOVIE',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: 44,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      value.description.isEmpty
                          ? 'Be the hero. Change the story.\nMake decisions. Your choices matter.'
                          : value.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: AppColors.lavender,
                      ),
                    ),
                    if (value.estimatedDurationMinutes != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${value.title} • About ${value.estimatedDurationMinutes} minutes',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    PrimaryButton(
                      label: 'Start Your Journey',
                      onPressed: () => _start(context, ref, value.id),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    TextButton(
                      onPressed: () => _resume(context, ref, value.id),
                      child: const Text('Resume saved journey'),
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

  Future<void> _start(
    BuildContext context,
    WidgetRef ref,
    String storyId,
  ) async {
    final session = await ref
        .read(interactiveRepositoryProvider)
        .createSession(storyId);
    if (context.mounted) {
      context.push('/interactive/$storyId/characters?session=${session.id}');
    }
  }

  Future<void> _resume(
    BuildContext context,
    WidgetRef ref,
    String storyId,
  ) async {
    final session = await ref
        .read(interactiveRepositoryProvider)
        .resumeSession(storyId);
    if (!context.mounted) return;
    if (session == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No saved experience was found.')),
      );
    } else if (session.status == 'completed') {
      context.push('/interactive/sessions/${session.id}/ending');
    } else if (session.status == 'active') {
      context.push('/interactive/sessions/${session.id}/play');
    } else {
      context.push('/interactive/$storyId/characters?session=${session.id}');
    }
  }
}
