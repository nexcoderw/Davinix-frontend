import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../../core/widgets/feedback/primary_toast.dart';
import '../providers/auth_providers.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) => const AuthScreen(register: false);
}

class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) => const AuthScreen(register: true);
}

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({required this.register, super.key});

  final bool register;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final form = GlobalKey<FormState>();
  final fullName = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool loading = false;
  String? error;

  @override
  void dispose() {
    fullName.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  String? _passwordError(String? value) {
    final candidate = value ?? '';
    if (candidate.length < 8) {
      return 'Use at least 8 characters.';
    }
    if (RegExp(r'^\d+$').hasMatch(candidate)) {
      return 'Password cannot be entirely numeric.';
    }
    return null;
  }

  Future<void> submit() async {
    FocusScope.of(context).unfocus();
    if (loading || !form.currentState!.validate()) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final controller = ref.read(authControllerProvider.notifier);
      if (widget.register) {
        await controller.register(
          fullName.text.trim(),
          email.text.trim(),
          password.text,
        );
      } else {
        await controller.login(email.text.trim(), password.text);
      }
      if (mounted) context.go('/');
    } on DioException catch (exception) {
      if (mounted) setState(() => error = _messageFor(exception));
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String _messageFor(DioException exception) {
    final data = exception.response?.data;
    if (data is Map) {
      final fields = data['fields'];
      if (fields is Map && fields.isNotEmpty) {
        final value = fields.values.first;
        return value is List && value.isNotEmpty
            ? value.first.toString()
            : value.toString();
      }
      if (data['detail'] != null) return data['detail'].toString();
    }
    return exception.response == null
        ? 'Could not reach DANIVIX. Check your connection.'
        : 'Please check your details and try again.';
  }

  void _socialUnavailable(String provider) {
    showAppToast(
      context,
      message: '$provider sign-in is not available yet.',
      variant: AppToastVariant.information,
    );
  }

  @override
  Widget build(BuildContext context) => AuthPageLayout(
    title: widget.register ? 'Create Your Account' : 'Welcome Back',
    subtitle: widget.register
        ? 'Join the readers and writers behind your next favourite story.'
        : 'Sign in to join conversations and connect with readers.',
    onClose: loading ? null : () => context.go('/'),
    child: AutofillGroup(
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (error != null) ...[
              StatusPanel(message: error!, error: true),
              const SizedBox(height: AppSpacing.md),
            ],
            if (widget.register) ...[
              AppTextField(
                controller: fullName,
                label: 'Name',
                icon: AppIcons.personOutline,
                enabled: !loading,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                validator: (value) => (value?.trim().length ?? 0) >= 2
                    ? null
                    : 'Enter your full name.',
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            AppTextField(
              controller: email,
              label: 'Email',
              icon: AppIcons.mailOutline,
              enabled: !loading,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: _emailError,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: password,
              label: 'Password',
              obscureText: true,
              enabled: !loading,
              textInputAction: TextInputAction.done,
              autofillHints: [
                widget.register
                    ? AutofillHints.newPassword
                    : AutofillHints.password,
              ],
              validator: _passwordError,
              onFieldSubmitted: (_) => submit(),
            ),
            if (!widget.register)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: loading
                      ? null
                      : () => context.push('/forgot-password'),
                  child: const Text('Forgot password?'),
                ),
              )
            else
              const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: widget.register ? 'Sign Up' : 'Login',
              icon: widget.register
                  ? AppIcons.personAddAlt1Rounded
                  : AppIcons.loginRounded,
              loading: loading,
              onPressed: submit,
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  child: Text(
                    'or',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            SecondaryButton(
              label: 'Continue with Google',
              icon: AppIcons.google,
              onPressed: loading ? null : () => _socialUnavailable('Google'),
            ),
            const SizedBox(height: AppSpacing.sm),
            SecondaryButton(
              label: 'Continue with Apple',
              icon: AppIcons.apple,
              onPressed: loading ? null : () => _socialUnavailable('Apple'),
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  widget.register
                      ? 'Already have an account?'
                      : 'Don’t have an account?',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                TextButton(
                  onPressed: loading
                      ? null
                      : () =>
                            context.go(widget.register ? '/login' : '/signup'),
                  child: Text(widget.register ? 'Login' : 'Sign up'),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  String? _emailError(String? value) {
    final normalized = value?.trim() ?? '';
    return normalized.contains('@') && normalized.contains('.')
        ? null
        : 'Enter a valid email address.';
  }
}
