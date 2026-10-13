import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../providers/interactive_providers.dart';

class CharacterCustomizationScreen extends ConsumerStatefulWidget {
  const CharacterCustomizationScreen({required this.sessionId, super.key});
  final String sessionId;

  @override
  ConsumerState<CharacterCustomizationScreen> createState() =>
      _CharacterCustomizationScreenState();
}

class _CharacterCustomizationScreenState
    extends ConsumerState<CharacterCustomizationScreen> {
  final _name = TextEditingController();
  final Map<String, dynamic> _attributes = {};
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Customize Character')),
    body: ref
        .watch(interactiveSessionProvider(widget.sessionId))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('Customization could not be loaded.')),
          data: (session) {
            final character = session.selectedCharacter;
            if (character == null) {
              return const Center(child: Text('Select a character first.'));
            }
            final config = character.customizationConfig;
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                const CinematicArtwork(
                  icon: Icons.face_retouching_natural,
                  semanticLabel: 'Character preset preview',
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  character.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                if (config.containsKey('display_name')) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _name,
                    label: 'Display name',
                    onFieldSubmitted: (value) =>
                        _attributes['display_name'] = value.trim(),
                  ),
                ],
                ...config.entries
                    .where((entry) => entry.key != 'display_name')
                    .map((entry) {
                      final rule = entry.value as Map<String, dynamic>;
                      final options =
                          (rule['options'] as List<dynamic>? ?? const [])
                              .cast<String>();
                      if (options.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: DropdownButtonFormField<String>(
                          decoration: InputDecoration(
                            labelText: _label(entry.key),
                          ),
                          items: options
                              .map(
                                (option) => DropdownMenuItem(
                                  value: option,
                                  child: Text(option),
                                ),
                              )
                              .toList(),
                          onChanged: (value) =>
                              setState(() => _attributes[entry.key] = value),
                        ),
                      );
                    }),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: 'Save and Continue',
                  loading: _saving,
                  onPressed: () async {
                    if (config.containsKey('display_name')) {
                      _attributes['display_name'] = _name.text.trim();
                    }
                    setState(() => _saving = true);
                    try {
                      await ref
                          .read(interactiveRepositoryProvider)
                          .saveCustomization(widget.sessionId, _attributes);
                      final started = await ref
                          .read(interactiveRepositoryProvider)
                          .start(widget.sessionId);
                      ref.invalidate(
                        interactiveSessionProvider(widget.sessionId),
                      );
                      if (context.mounted) {
                        context.go(
                          started.status == 'completed'
                              ? '/interactive/sessions/${widget.sessionId}/ending'
                              : '/interactive/sessions/${widget.sessionId}/play',
                        );
                      }
                    } catch (_) {
                      if (mounted) setState(() => _saving = false);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Complete each supported customization.',
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'These presets personalize your session metadata. They do not generate new video footage.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            );
          },
        ),
  );

  String _label(String value) => value
      .split('_')
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}
