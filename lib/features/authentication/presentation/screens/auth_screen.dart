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

  bool loading = false;
  bool rememberMe = false;
  bool passwordObscured = true;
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
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$provider sign-in is not available yet.')),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFF020B18)),
      child: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xxl,
                  AppSpacing.xl,
                  AppSpacing.xl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppSizes.contentMaxWidth,
                    ),
                    child: AutofillGroup(
                      child: Form(
                        key: form,
                        child: widget.register
                            ? _buildRegistration(context)
                            : _buildLogin(context),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(
                  top: AppSpacing.sm,
                  right: AppSpacing.md,
                ),
                child: IconButton(
                  tooltip: 'Close',
                  onPressed: loading ? null : () => context.go('/'),
                  color: AppColors.text,
                  iconSize: 34,
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildLogin(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SizedBox(height: AppSpacing.xl),
      _AuthLogo(asset: 'assets/images/login_logo.png', size: 156),
      const SizedBox(height: AppSpacing.md),
      _AuthHeading('Welcome Back'),
      const SizedBox(height: AppSpacing.xl),
      if (error != null) ...[
        StatusPanel(message: error!, error: true),
        const SizedBox(height: AppSpacing.md),
      ],
      _field(
        controller: email,
        hint: 'Email',
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.email],
        validator: _emailError,
      ),
      const SizedBox(height: AppSpacing.sm),
      _passwordField(textInputAction: TextInputAction.done),
      Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Checkbox(
                  value: rememberMe,
                  onChanged: loading
                      ? null
                      : (value) => setState(() => rememberMe = value ?? false),
                ),
                const Flexible(
                  child: Text(
                    'Remember me',
                    maxLines: 1,
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            ),
            onPressed: loading ? null : () => context.push('/forgot-password'),
            child: const Text('Forgot password?'),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      PrimaryButton(label: 'Login', loading: loading, onPressed: submit),
      const SizedBox(height: AppSpacing.lg),
      _socialButtons(),
      const SizedBox(height: AppSpacing.xl),
      _AuthSwitch(
        prefix: "Don’t have an account?",
        action: 'Sign up',
        onPressed: loading ? null : () => context.go('/signup'),
      ),
    ],
  );

  Widget _buildRegistration(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _AuthLogo(asset: 'assets/images/signuo_logo.png', size: 132),
      const Center(child: DanivixWordmark()),
      const SizedBox(height: AppSpacing.lg),
      _AuthHeading('Create Your Account'),
      const SizedBox(height: AppSpacing.xl),
      if (error != null) ...[
        StatusPanel(message: error!, error: true),
        const SizedBox(height: AppSpacing.md),
      ],
      _field(
        controller: fullName,
        hint: 'Name',
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.name],
        validator: (value) =>
            (value?.trim().length ?? 0) >= 2 ? null : 'Enter your full name.',
      ),
      const SizedBox(height: AppSpacing.sm),
      _field(
        controller: email,
        hint: 'Email',
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        autofillHints: const [AutofillHints.email],
        validator: _emailError,
      ),
      const SizedBox(height: AppSpacing.sm),
      _passwordField(textInputAction: TextInputAction.done),
      const SizedBox(height: AppSpacing.xl),
      PrimaryButton(label: 'Sign Up', loading: loading, onPressed: submit),
      const SizedBox(height: AppSpacing.lg),
      _socialButtons(),
      const SizedBox(height: AppSpacing.xl),
      _AuthSwitch(
        prefix: 'Already have an account?',
        action: 'Login',
        onPressed: loading ? null : () => context.go('/login'),
      ),
    ],
  );

  String? _emailError(String? value) {
    final normalized = value?.trim() ?? '';
    return normalized.contains('@') && normalized.contains('.')
        ? null
        : 'Enter a valid email address.';
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    required TextInputAction textInputAction,
    required Iterable<String> autofillHints,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
  }) => TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    textInputAction: textInputAction,
    autofillHints: autofillHints,
    validator: validator,
    decoration: _fieldDecoration(hint),
  );

  Widget _passwordField({required TextInputAction textInputAction}) =>
      TextFormField(
        controller: password,
        obscureText: passwordObscured,
        textInputAction: textInputAction,
        autofillHints: [
          widget.register ? AutofillHints.newPassword : AutofillHints.password,
        ],
        validator: _passwordError,
        onFieldSubmitted: (_) => submit(),
        decoration: _fieldDecoration('Password').copyWith(
          suffixIcon: IconButton(
            tooltip: passwordObscured ? 'Show password' : 'Hide password',
            onPressed: () =>
                setState(() => passwordObscured = !passwordObscured),
            icon: Icon(
              passwordObscured
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
          ),
        ),
      );

  InputDecoration _fieldDecoration(String hint) => InputDecoration(
    prefixIcon: Icon(
      hint == 'Password'
          ? Icons.lock_outline
          : hint == 'Email'
          ? Icons.mail_outline
          : Icons.person_outline,
    ),
    hintText: hint,
    hintStyle: const TextStyle(
      color: AppColors.textSecondary,
      fontWeight: FontWeight.w600,
    ),
    filled: true,
    fillColor: const Color(0x66141E2D),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      borderSide: const BorderSide(color: AppColors.disabled),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      borderSide: const BorderSide(color: AppColors.disabled),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.lg),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
  );

  Widget _socialButtons() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SocialButton(
        label: 'Continue with Google',
        leading: const Text(
          'G',
          style: TextStyle(
            color: Color(0xFF4285F4),
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        onPressed: () => _socialUnavailable('Google'),
      ),
      const SizedBox(height: AppSpacing.sm),
      _SocialButton(
        label: 'Continue with Apple',
        leading: const Icon(Icons.apple, color: AppColors.text, size: 32),
        onPressed: () => _socialUnavailable('Apple'),
      ),
    ],
  );
}

class _AuthLogo extends StatelessWidget {
  const _AuthLogo({required this.asset, required this.size});

  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) => Center(
    child: Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: 'DANIVIX logo',
    ),
  );
}

class _AuthHeading extends StatelessWidget {
  const _AuthHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: Theme.of(context).textTheme.displaySmall?.copyWith(
      fontWeight: FontWeight.w800,
      color: AppColors.text,
    ),
  );
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.leading,
    required this.onPressed,
  });

  final String label;
  final Widget leading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.text,
      side: const BorderSide(color: AppColors.disabled),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.md,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(width: 36, child: Center(child: leading)),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}

class _AuthSwitch extends StatelessWidget {
  const _AuthSwitch({
    required this.prefix,
    required this.action,
    required this.onPressed,
  });

  final String prefix;
  final String action;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(prefix, style: const TextStyle(color: AppColors.textSecondary)),
      TextButton(onPressed: onPressed, child: Text(action)),
    ],
  );
}
