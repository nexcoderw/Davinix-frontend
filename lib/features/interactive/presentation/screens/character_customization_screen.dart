import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../../core/widgets/feedback/primary_toast.dart';
import '../../../movies/presentation/widgets/cinematic_movie_widgets.dart';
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
    body: SafeArea(
      child: ref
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
                  CinematicPageHeader(
                    title: 'Character Customization',
                    onClose: () => context.pop(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AspectRatio(
                    aspectRatio: 1.18,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      child: MovieArtwork(
                        url: character.imageUrl,
                        fallbackAsset: 'assets/images/home5.png',
                      ),
                    ),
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
                      .map(
                        (entry) => _PresetSelector(
                          label: _label(entry.key),
                          options: _options(entry.value),
                          selected: _attributes[entry.key] as String?,
                          onSelected: (value) =>
                              setState(() => _attributes[entry.key] = value),
                        ),
                      ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: 'Next',
                    loading: _saving,
                    onPressed: () => _save(config),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Presets personalize session metadata only and do not generate new likeness or voice footage.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              );
            },
          ),
    ),
  );

  List<String> _options(Object? value) {
    final rule = value as Map<String, dynamic>? ?? const {};
    return (rule['options'] as List<dynamic>? ?? const []).cast<String>();
  }

  Future<void> _save(Map<String, dynamic> config) async {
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
      ref.invalidate(interactiveSessionProvider(widget.sessionId));
      if (mounted) {
        context.go(
          started.status == 'completed'
              ? '/interactive/sessions/${widget.sessionId}/ending'
              : '/interactive/sessions/${widget.sessionId}/play',
        );
      }
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      if (mounted) {
        showAppToast(
          context,
          message: 'Complete each supported customization.',
          variant: AppToastVariant.warning,
        );
      }
    }
  }

  String _label(String value) => value
      .split('_')
      .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
      .join(' ');
}

class _PresetSelector extends StatelessWidget {
  const _PresetSelector({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    if (options.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: options
                .map(
                  (option) => ChoiceChip(
                    label: Text(option),
                    selected: selected == option,
                    onSelected: (_) => onSelected(option),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
