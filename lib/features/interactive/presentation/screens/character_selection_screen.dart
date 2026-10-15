import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../movies/presentation/widgets/cinematic_movie_widgets.dart';
import '../../domain/entities/interactive_story.dart';
import '../providers/interactive_providers.dart';

class CharacterSelectionScreen extends ConsumerStatefulWidget {
  const CharacterSelectionScreen({
    required this.storyId,
    required this.sessionId,
    super.key,
  });
  final String storyId;
  final String sessionId;

  @override
  ConsumerState<CharacterSelectionScreen> createState() =>
      _CharacterSelectionScreenState();
}

class _CharacterSelectionScreenState
    extends ConsumerState<CharacterSelectionScreen> {
  InteractiveCharacter? _selected;
  bool _saving = false;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ref
          .watch(interactiveStoryProviderById(widget.storyId))
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                const Center(child: Text('Roles could not be loaded.')),
            data: (story) => CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  sliver: SliverToBoxAdapter(
                    child: CinematicPageHeader(
                      title: 'Choose Your Character',
                      onClose: () => context.pop(),
                    ),
                  ),
                ),
                if (story.characters.isEmpty)
                  const SliverFillRemaining(
                    child: Center(child: Text('No characters are available.')),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                    ),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.62,
                            crossAxisSpacing: AppSpacing.sm,
                            mainAxisSpacing: AppSpacing.sm,
                          ),
                      itemCount: story.characters.length,
                      itemBuilder: (context, index) {
                        final character = story.characters[index];
                        return _CharacterCard(
                          character: character,
                          fallbackAsset: cinematicPosterFor(index),
                          selected: _selected?.id == character.id,
                          onTap: () => setState(() => _selected = character),
                        );
                      },
                    ),
                  ),
                if (story.characters.isNotEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    sliver: SliverToBoxAdapter(
                      child: PrimaryButton(
                        label: 'Continue',
                        loading: _saving,
                        onPressed: _selected == null ? null : _continue,
                      ),
                    ),
                  ),
              ],
            ),
          ),
    ),
  );

  Future<void> _continue() async {
    setState(() => _saving = true);
    await ref
        .read(interactiveRepositoryProvider)
        .selectCharacter(widget.sessionId, _selected!.id);
    ref.invalidate(interactiveSessionProvider(widget.sessionId));
    if (mounted) {
      context.push('/interactive/sessions/${widget.sessionId}/customize');
    }
  }
}

class _CharacterCard extends StatelessWidget {
  const _CharacterCard({
    required this.character,
    required this.fallbackAsset,
    required this.selected,
    required this.onTap,
  });

  final InteractiveCharacter character;
  final String fallbackAsset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadii.xl),
    child: AnimatedContainer(
      duration: AppMotion.quick,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.disabled,
          width: selected ? 3 : 1,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          MovieArtwork(url: character.imageUrl, fallbackAsset: fallbackAsset),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.center,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, AppColors.posterScrim],
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    character.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    character.role,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.lavender),
                  ),
                ],
              ),
            ),
          ),
          if (selected)
            const Positioned(
              top: AppSpacing.sm,
              right: AppSpacing.sm,
              child: Icon(Icons.check_circle, color: AppColors.primary),
            ),
        ],
      ),
    ),
  );
}
