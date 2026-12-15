import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/feedback/primary_toast.dart';
import '../../../movies/presentation/widgets/cinematic_movie_widgets.dart';
import '../providers/interactive_providers.dart';

class DecisionScreen extends ConsumerStatefulWidget {
  const DecisionScreen({required this.sessionId, super.key});
  final String sessionId;

  @override
  ConsumerState<DecisionScreen> createState() => _DecisionScreenState();
}

class _DecisionScreenState extends ConsumerState<DecisionScreen> {
  Timer? _timer;
  int? _remaining;
  bool _submitting = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown(int seconds, String decisionId, String fallbackId) {
    if (_remaining != null) return;
    _remaining = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _remaining = (_remaining ?? 1) - 1);
      if (_remaining! <= 0) {
        timer.cancel();
        _submit(decisionId, fallbackId);
      }
    });
  }

  Future<void> _submit(String decisionId, String choiceId) async {
    if (_submitting) return;
    _submitting = true;
    _timer?.cancel();
    try {
      final session = await ref
          .read(interactiveRepositoryProvider)
          .choose(widget.sessionId, decisionId, choiceId);
      ref.invalidate(interactiveSessionProvider(widget.sessionId));
      if (mounted) {
        context.go(
          session.status == 'completed'
              ? '/interactive/sessions/${widget.sessionId}/ending'
              : '/interactive/sessions/${widget.sessionId}/play',
        );
      }
    } catch (_) {
      _submitting = false;
      if (mounted) {
        showAppToast(
          context,
          message: 'This decision is no longer available.',
          variant: AppToastVariant.warning,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: ref
          .watch(interactiveSessionProvider(widget.sessionId))
          .when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Center(
              child: Text('The decision could not be restored.'),
            ),
            data: (session) {
              final decision = session.currentScene?.decision;
              if (decision == null || decision.choices.isEmpty) {
                return const Center(child: Text('No decision is active.'));
              }
              if (decision.timeLimitSeconds != null) {
                WidgetsBinding.instance.addPostFrameCallback(
                  (_) => _startCountdown(
                    decision.timeLimitSeconds!,
                    decision.id,
                    decision.choices.first.id,
                  ),
                );
              }
              final limit = decision.timeLimitSeconds;
              final remaining = _remaining ?? limit;
              final fraction = limit == null || limit == 0
                  ? null
                  : (remaining! / limit).clamp(0.0, 1.0);
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  CinematicPageHeader(
                    title: 'Decision Screen',
                    onClose: () => context.pop(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AspectRatio(
                    aspectRatio: 1.15,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      child: const MovieArtwork(
                        fallbackAsset: 'assets/images/home4.png',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    decision.prompt,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ...decision.choices.indexed.map(
                    (entry) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: _ChoiceButton(
                        label: entry.$2.text,
                        selected: entry.$1 == 0,
                        icon: entry.$1.isEven
                            ? AppIcons.handshakeOutlined
                            : AppIcons.visibilityOffOutlined,
                        onPressed: _submitting
                            ? null
                            : () => _submit(decision.id, entry.$2.id),
                      ),
                    ),
                  ),
                  if (remaining != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '${remaining}s',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    LinearProgressIndicator(value: fraction),
                  ],
                ],
              );
            },
          ),
    ),
  );
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.selected,
    required this.icon,
    required this.onPressed,
  });
  final String label;
  final bool selected;
  final AppIconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onPressed,
    icon: AppIcon(icon, size: 32),
    label: Align(
      alignment: Alignment.centerLeft,
      child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
    ),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size.fromHeight(72),
      backgroundColor: selected
          ? context.appColors.primaryPressed
          : Theme.of(context).colorScheme.surface,
      foregroundColor: context.appColors.primaryText,
      side: BorderSide(
        color: selected
            ? Theme.of(context).colorScheme.primary
            : context.appColors.border,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
    ),
  );
}
