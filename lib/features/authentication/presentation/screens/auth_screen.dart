import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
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
  final confirmation = TextEditingController();
  bool loading = false;
  String? error;

  @override
  void dispose() {
    fullName.dispose();
    email.dispose();
    password.dispose();
    confirmation.dispose();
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
    if (loading || !form.currentState!.validate()) {
      return;
    }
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
      if (mounted) {
        context.go('/');
      }
    } on DioException catch (exception) {
      if (mounted) {
        setState(() => error = _messageFor(exception));
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Something went wrong. Please try again.');
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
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

  @override
  Widget build(BuildContext context) => AuthPageLayout(
    child: AutofillGroup(
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DanivixWordmark(compact: true),
            const SizedBox(height: AppSpacing.xl),
            Text(
              widget.register ? 'Create Your Account' : 'Welcome Back',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.register ? 'Watch. Enter. Create.' : 'Beyond Watching.',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (error != null) ...[
              StatusPanel(message: error!, error: true),
              const SizedBox(height: AppSpacing.md),
            ],
            if (widget.register) ...[
              AppTextField(
                controller: fullName,
                label: 'Full name',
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
              label: 'Email address',
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              validator: (value) {
                final normalized = value?.trim() ?? '';
                return normalized.contains('@') && normalized.contains('.')
                    ? null
                    : 'Enter a valid email address.';
              },
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: password,
              label: 'Password',
              obscureText: true,
              textInputAction: widget.register
                  ? TextInputAction.next
                  : TextInputAction.done,
              autofillHints: [
                widget.register
                    ? AutofillHints.newPassword
                    : AutofillHints.password,
              ],
              validator: _passwordError,
              onFieldSubmitted: widget.register ? null : (_) => submit(),
            ),
            if (widget.register) ...[
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: confirmation,
                label: 'Confirm password',
                obscureText: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                validator: (value) =>
                    value == password.text ? null : 'Passwords do not match.',
                onFieldSubmitted: (_) => submit(),
              ),
              const SizedBox(height: AppSpacing.sm),
              const CheckboxListTile(
                value: false,
                onChanged: null,
                contentPadding: EdgeInsets.zero,
                title: Text('Terms and Privacy acceptance'),
                subtitle: Text(
                  'Policies are pending publication; acceptance is not collected yet.',
                ),
              ),
            ],
            if (!widget.register)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: loading
                      ? null
                      : () => context.push('/forgot-password'),
                  child: const Text('Forgot password?'),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: widget.register ? 'Sign Up' : 'Login',
              loading: loading,
              onPressed: submit,
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: loading
                  ? null
                  : () => context.go(widget.register ? '/login' : '/signup'),
              child: Text(
                widget.register
                    ? 'Already have an account? Login'
                    : "Don't have an account? Sign up",
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
