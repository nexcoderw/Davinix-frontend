import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../providers/interactive_providers.dart';

class StoryEndingScreen extends ConsumerWidget {
  const StoryEndingScreen({required this.sessionId, super.key});
  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: ref
        .watch(interactiveSessionProvider(sessionId))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('The ending could not be restored.')),
          data: (session) {
            final scene = session.currentScene;
            return SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  const CinematicArtwork(
                    icon: Icons.auto_awesome,
                    semanticLabel: 'Story ending',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    scene?.endingTitle ?? 'Story Complete',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(scene?.endingDescription ?? ''),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'Your path',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  ...session.choices.map(
                    (choice) => ListTile(
                      leading: const Icon(Icons.check_circle_outline),
                      title: Text(choice.prompt),
                      subtitle: Text(choice.choiceText),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Try Another Path',
                    onPressed: () async {
                      await ref
                          .read(interactiveRepositoryProvider)
                          .restart(sessionId);
                      ref.invalidate(interactiveSessionProvider(sessionId));
                      if (context.mounted) {
                        context.go('/interactive/sessions/$sessionId/play');
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SecondaryButton(
                    label: 'Return to Movie Details',
                    onPressed: () async {
                      final story = await ref
                          .read(interactiveRepositoryProvider)
                          .story(session.storyId);
                      if (context.mounted) {
                        context.go('/movies/${story.movieId}');
                      }
                    },
                  ),
                ],
              ),
            );
          },
        ),
  );
}
