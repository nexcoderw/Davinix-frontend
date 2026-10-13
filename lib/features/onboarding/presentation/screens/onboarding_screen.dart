import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../../../core/widgets/app_components.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({this.onComplete, super.key});
  final Future<void> Function()? onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int page = 0;

  static const pages = [
    _OnboardingPage(
      Icons.local_movies_outlined,
      'Watch Incredible Stories',
      'Discover DANIVIX Originals and creator-produced movies from bold new voices.',
    ),
    _OnboardingPage(
      Icons.alt_route_rounded,
      'Enter the Movie',
      'Choose characters and influence interactive stories where every decision can change the journey.',
    ),
    _OnboardingPage(
      Icons.auto_awesome_outlined,
      'Create Your Universe',
      'Explore planned AI-assisted filmmaking and publishing tools as they become available.',
    ),
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    try {
      await (widget.onComplete?.call() ??
          AppPreferences().completeOnboarding());
    } catch (_) {
      // Onboarding remains usable if preferences are temporarily unavailable.
    }
    if (mounted) context.go('/signup');
  }

  void _next() {
    if (page == pages.length - 1) {
      _finish();
      return;
    }
    controller.nextPage(
      duration: AppMotion.standard,
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (page == 0) return;
    controller.previousPage(
      duration: AppMotion.standard,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: CinematicBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  page == 0
                      ? const DanivixWordmark(compact: true)
                      : IconButton(
                          tooltip: 'Previous page',
                          onPressed: _back,
                          icon: const Icon(Icons.arrow_back),
                        ),
                  TextButton(onPressed: _finish, child: const Text('Skip')),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: controller,
                itemCount: pages.length,
                onPageChanged: (value) => setState(() => page = value),
                itemBuilder: (context, index) {
                  final item = pages[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      AppSpacing.md,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    child: Column(
                      children: [
                        CinematicArtwork(
                          icon: item.icon,
                          semanticLabel: item.title,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          item.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          item.description,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    label: 'Onboarding page ${page + 1} of ${pages.length}',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        pages.length,
                        (index) => AnimatedContainer(
                          duration: AppMotion.quick,
                          width: index == page ? 24 : 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxs,
                          ),
                          decoration: BoxDecoration(
                            color: index == page
                                ? AppColors.primary
                                : AppColors.disabled,
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: page == pages.length - 1 ? 'Get Started' : 'Next',
                    icon: Icons.arrow_forward,
                    onPressed: _next,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Text('I already have an account'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _OnboardingPage {
  const _OnboardingPage(this.icon, this.title, this.description);
  final IconData icon;
  final String title;
  final String description;
}
