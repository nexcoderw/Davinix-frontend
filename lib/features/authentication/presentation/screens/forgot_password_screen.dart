import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:danivix/core/widgets/icons/app_icon.dart';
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
    title: 'Reset your password',
    subtitle: 'Enter your email to receive a password reset link.',
    onClose: () => context.go('/'),
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (submitted)
            const StatusPanel(
              message:
                  'If this email matches an account, check your inbox for password reset instructions.',
            )
          else ...[
            if (error != null) ...[
              StatusPanel(message: error!, error: true),
              const SizedBox(height: AppSpacing.md),
            ],
            AppTextField(
              controller: email,
              label: 'Email address',
              icon: AppIcons.mailOutline,
              enabled: !loading,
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
              icon: AppIcons.mailOutline,
              loading: loading,
              onPressed: submit,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          TextButton.icon(
            icon: const AppIcon(AppIcons.arrowBack, size: 18),
            onPressed: () => context.go('/login'),
            label: const Text('Back to Login'),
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
    title: 'Choose a new password',
    subtitle: 'Use a strong password that you do not use on another account.',
    onClose: () => context.go('/'),
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
              enabled: !loading,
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
              enabled: !loading,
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
          TextButton.icon(
            icon: const AppIcon(AppIcons.loginRounded, size: 18),
            onPressed: () => context.go('/login'),
            label: const Text('Return to Login'),
          ),
        ],
      ),
    ),
  );
}
