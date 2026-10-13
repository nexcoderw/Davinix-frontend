import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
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

  void _startCountdown(
    int seconds,
    String decisionId,
    String fallbackChoiceId,
  ) {
    if (_remaining != null) return;
    _remaining = seconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return timer.cancel();
      setState(() => _remaining = (_remaining ?? 1) - 1);
      if (_remaining! <= 0) {
        timer.cancel();
        _submit(decisionId, fallbackChoiceId);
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This decision is no longer available.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Your Choice')),
    body: ref
        .watch(interactiveSessionProvider(widget.sessionId))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) =>
              const Center(child: Text('The decision could not be restored.')),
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
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  const Icon(Icons.alt_route, size: 64),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    decision.prompt,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  if (_remaining != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Choose in $_remaining seconds',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  ...decision.choices.map(
                    (choice) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: SecondaryButton(
                        label: choice.text,
                        onPressed: _submitting
                            ? null
                            : () => _submit(decision.id, choice.id),
                      ),
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            );
          },
        ),
  );
}
