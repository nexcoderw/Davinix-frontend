import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../../../core/storage/token_storage.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({this.destinationResolver, super.key});
  final Future<String> Function()? destinationResolver;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController animation;

  @override
  void initState() {
    super.initState();
    animation = AnimationController(vsync: this, duration: AppMotion.ambient)
      ..repeat(reverse: true);
    _continue();
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final destination =
        await (widget.destinationResolver?.call() ?? _defaultDestination());
    if (mounted) context.go(destination);
  }

  Future<String> _defaultDestination() async {
    const secureStorage = FlutterSecureStorage();
    try {
      if (await const TokenStorage(secureStorage).access() != null) {
        try {
          await ref.read(authControllerProvider.notifier).restore();
          return '/';
        } catch (_) {
          return '/login';
        }
      }
      if (await AppPreferences().hasCompletedOnboarding()) {
        return '/login';
      }
    } catch (_) {
      // A storage failure must not trap the user on the splash screen.
    }
    return '/onboarding';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CinematicBackground(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: Tween<double>(begin: .96, end: 1.04).animate(
                CurvedAnimation(parent: animation, curve: Curves.easeInOut),
              ),
              child: Container(
                width: AppSizes.splashMark,
                height: AppSizes.splashMark,
                decoration: BoxDecoration(
                  gradient: AppGradients.cinematic,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  size: AppSizes.splashIcon,
                  color: AppColors.text,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const DanivixWordmark(),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Beyond Watching.',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.xxl),
            const SizedBox.square(
              dimension: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ],
        ),
      ),
    ),
  );
}
