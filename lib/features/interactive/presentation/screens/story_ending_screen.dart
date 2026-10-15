import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../movies/presentation/widgets/cinematic_movie_widgets.dart';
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
                  CinematicPageHeader(
                    title: 'Story Ending',
                    onClose: () => context.go('/'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    'Your Journey Ends Here',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AspectRatio(
                    aspectRatio: 0.92,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const MovieArtwork(
                            fallbackAsset: 'assets/images/home7.png',
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.center,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  AppColors.posterScrim,
                                ],
                              ),
                            ),
                          ),
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Text(
                                scene?.endingTitle ?? 'Story Complete',
                                textAlign: TextAlign.center,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if ((scene?.endingDescription ?? '').isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      scene!.endingDescription!,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                  if (session.choices.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Your Path',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ...session.choices.indexed.map(
                      (entry) => Card(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ListTile(
                          leading: CircleAvatar(child: Text('${entry.$1 + 1}')),
                          title: Text(entry.$2.prompt),
                          subtitle: Text(entry.$2.choiceText),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Watch Again',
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
