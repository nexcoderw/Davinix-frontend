import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../providers/interactive_providers.dart';

class EnterMovieScreen extends ConsumerWidget {
  const EnterMovieScreen({required this.movieId, super.key});
  final String movieId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final story = ref.watch(interactiveStoryProvider(movieId));
    return Scaffold(
      appBar: AppBar(title: const Text('Enter Movie')),
      body: story.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: StatusPanel(
            message: 'This interactive experience is unavailable.',
            error: true,
          ),
        ),
        data: (value) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const CinematicArtwork(
              icon: Icons.alt_route,
              semanticLabel: 'Branching interactive story',
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(value.title, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              value.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Your choices influence the story${value.estimatedDurationMinutes == null ? '' : ' • About ${value.estimatedDurationMinutes} minutes'}.',
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Start Experience',
              icon: Icons.play_arrow,
              onPressed: () async {
                final session = await ref
                    .read(interactiveRepositoryProvider)
                    .createSession(value.id);
                if (context.mounted) {
                  context.push(
                    '/interactive/${value.id}/characters?session=${session.id}',
                  );
                }
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            SecondaryButton(
              label: 'Resume Experience',
              onPressed: () async {
                final session = await ref
                    .read(interactiveRepositoryProvider)
                    .resumeSession(value.id);
                if (!context.mounted) return;
                if (session == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No saved experience was found.'),
                    ),
                  );
                } else if (session.status == 'completed') {
                  context.push('/interactive/sessions/${session.id}/ending');
                } else if (session.status == 'active') {
                  context.push('/interactive/sessions/${session.id}/play');
                } else {
                  context.push(
                    '/interactive/${value.id}/characters?session=${session.id}',
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
