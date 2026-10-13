import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose Your Role')),
      body: ref
          .watch(interactiveStoryProviderById(widget.storyId))
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                const Center(child: Text('Roles could not be loaded.')),
            data: (value) => ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                Text(
                  'Who will you become?',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                ...value.characters.map(
                  (character) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Card(
                      child: ListTile(
                        onTap: () => setState(() => _selected = character),
                        selected: _selected?.id == character.id,
                        title: Text(character.name),
                        subtitle: Text(
                          '${character.role}\n${character.description}',
                        ),
                        leading: const Icon(Icons.person_outline),
                        trailing: Icon(
                          _selected?.id == character.id
                              ? Icons.check_circle
                              : Icons.circle_outlined,
                        ),
                      ),
                    ),
                  ),
                ),
                PrimaryButton(
                  label: 'Continue',
                  loading: _saving,
                  onPressed: _selected == null
                      ? null
                      : () async {
                          setState(() => _saving = true);
                          await ref
                              .read(interactiveRepositoryProvider)
                              .selectCharacter(widget.sessionId, _selected!.id);
                          ref.invalidate(
                            interactiveSessionProvider(widget.sessionId),
                          );
                          if (context.mounted) {
                            context.push(
                              '/interactive/sessions/${widget.sessionId}/customize',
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
