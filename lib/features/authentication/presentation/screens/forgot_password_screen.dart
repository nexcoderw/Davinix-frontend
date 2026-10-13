import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../providers/auth_providers.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final form = GlobalKey<FormState>();
  final email = TextEditingController();
  bool loading = false;
  bool submitted = false;
  String? error;

  @override
  void dispose() {
    email.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (loading || !form.currentState!.validate()) {
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .requestPasswordReset(email.text.trim());
      if (mounted) {
        setState(() => submitted = true);
      }
    } on DioException catch (exception) {
      if (mounted) {
        setState(
          () => error = exception.response == null
              ? 'Could not reach DANIVIX. Check your connection.'
              : 'The request could not be completed. Please try again later.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => AuthPageLayout(
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DanivixWordmark(compact: true),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Reset your password',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Enter your account email. For privacy, the response is the same whether an account exists or not.',
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (submitted)
            const StatusPanel(
              message:
                  'If an eligible account exists and email delivery is configured, reset instructions will be delivered.',
            )
          else ...[
            if (error != null) ...[
              StatusPanel(message: error!, error: true),
              const SizedBox(height: AppSpacing.md),
            ],
            AppTextField(
              controller: email,
              label: 'Email address',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.email],
              validator: (value) {
                final normalized = value?.trim() ?? '';
                return normalized.contains('@') && normalized.contains('.')
                    ? null
                    : 'Enter a valid email address.';
              },
              onFieldSubmitted: (_) => submit(),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Request reset link',
              loading: loading,
              onPressed: submit,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: () => context.go('/login'),
            child: const Text('Back to Login'),
          ),
        ],
      ),
    ),
  );
}

class PasswordResetScreen extends ConsumerStatefulWidget {
  const PasswordResetScreen({
    required this.uid,
    required this.token,
    super.key,
  });
  final String uid;
  final String token;

  @override
  ConsumerState<PasswordResetScreen> createState() =>
      _PasswordResetScreenState();
}

class _PasswordResetScreenState extends ConsumerState<PasswordResetScreen> {
  final form = GlobalKey<FormState>();
  final password = TextEditingController();
  final confirmation = TextEditingController();
  bool loading = false;
  bool complete = false;
  String? error;

  @override
  void dispose() {
    password.dispose();
    confirmation.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (loading ||
        widget.uid.isEmpty ||
        widget.token.isEmpty ||
        !form.currentState!.validate()) {
      return;
    }
    setState(() {
      loading = true;
      error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .confirmPasswordReset(
            widget.uid,
            widget.token,
            password.text,
            confirmation.text,
          );
      if (mounted) {
        setState(() => complete = true);
      }
    } on DioException catch (exception) {
      if (mounted) {
        setState(
          () => error = exception.response == null
              ? 'Could not reach DANIVIX. Check your connection.'
              : 'This reset link is invalid or expired. Request a new link.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => AuthPageLayout(
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const DanivixWordmark(compact: true),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Choose a new password',
            style: Theme.of(context).textTheme.displaySmall,
          ),
          const SizedBox(height: AppSpacing.xl),
          if (widget.uid.isEmpty || widget.token.isEmpty)
            const StatusPanel(
              message: 'This reset link is incomplete. Request a new link.',
              error: true,
            )
          else if (complete)
            const StatusPanel(
              message: 'Your password has been reset. You can now log in.',
            )
          else ...[
            if (error != null) ...[
              StatusPanel(message: error!, error: true),
              const SizedBox(height: AppSpacing.md),
            ],
            AppTextField(
              controller: password,
              label: 'New password',
              obscureText: true,
              textInputAction: TextInputAction.next,
              validator: (value) => (value?.length ?? 0) >= 8
                  ? null
                  : 'Use at least 8 characters.',
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: confirmation,
              label: 'Confirm new password',
              obscureText: true,
              textInputAction: TextInputAction.done,
              validator: (value) =>
                  value == password.text ? null : 'Passwords do not match.',
              onFieldSubmitted: (_) => submit(),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Reset password',
              loading: loading,
              onPressed: submit,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          TextButton(
            onPressed: () => context.go('/login'),
            child: const Text('Return to Login'),
          ),
        ],
      ),
    ),
  );
}
