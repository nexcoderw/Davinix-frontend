import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/app_theme.dart';
import '../../features/authentication/presentation/providers/auth_providers.dart';

Future<bool> requireAuthentication(
  BuildContext context,
  WidgetRef ref, {
  required String action,
}) async {
  if (ref.read(authControllerProvider).user != null) return true;

  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (sheetContext) => SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.xs,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AppIcon(
                AppIcons.lockPersonOutlined,
                color: AppColors.lavender,
                size: 40,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Join the conversation',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Sign in to $action. You can keep discovering and reading stories without an account.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  context.push('/login');
                },
                child: const Text('Sign in'),
              ),
              const SizedBox(height: AppSpacing.xs),
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  context.push('/signup');
                },
                child: const Text('Create account'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(sheetContext),
                child: const Text('Not now'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return false;
}
