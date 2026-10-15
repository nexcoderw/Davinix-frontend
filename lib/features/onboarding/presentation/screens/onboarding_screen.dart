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
  static const _indicatorCount = 3;

  final _controller = PageController();
  int _page = 0;

  static const _pages = [
    _OnboardingPage(
      imageAsset: 'assets/images/introduction1.png',
      title: 'Stories\nWithout Limits',
      description: 'Watch, create and enter a new\nworld of AI movies.',
    ),
    _OnboardingPage(
      imageAsset: 'assets/images/introduction2.png',
      title: 'Originals.\nCreators. You.',
      description: 'Stream exclusive films or create\nyour own world with AI.',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    try {
      await (widget.onComplete?.call() ??
          AppPreferences().completeOnboarding());
    } catch (_) {
      // A preference failure must not trap the viewer in onboarding.
    }
    if (mounted) context.go('/signup');
  }

  void _next() {
    if (_page == _pages.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: AppMotion.standard,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.background,
    body: Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: _pages.length,
          onPageChanged: (value) => setState(() => _page = value),
          itemBuilder: (context, index) => _OnboardingPageView(
            page: _pages[index],
            pageIndex: index,
            indicatorCount: _indicatorCount,
            onNext: _next,
          ),
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: Padding(
              padding: const EdgeInsets.only(
                top: AppSpacing.sm,
                right: AppSpacing.md,
              ),
              child: IconButton(
                tooltip: 'Skip onboarding',
                onPressed: _finish,
                iconSize: 34,
                color: AppColors.text,
                icon: const Icon(Icons.close_rounded),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _OnboardingPageView extends StatelessWidget {
  const _OnboardingPageView({
    required this.page,
    required this.pageIndex,
    required this.indicatorCount,
    required this.onNext,
  });

  final _OnboardingPage page;
  final int pageIndex;
  final int indicatorCount;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        page.imageAsset,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        excludeFromSemantics: true,
      ),
      SafeArea(
        child: Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xxl,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    page.title,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppColors.text,
                      fontWeight: FontWeight.w800,
                      height: 1.12,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  page.description,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Semantics(
                  label: 'Onboarding page ${pageIndex + 1} of $indicatorCount',
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      indicatorCount,
                      (index) => Container(
                        width: 12,
                        height: 12,
                        margin: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: index == pageIndex
                              ? AppColors.primary
                              : AppColors.disabled,
                          boxShadow: index == pageIndex
                              ? const [
                                  BoxShadow(
                                    color: AppColors.primary,
                                    blurRadius: 12,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(label: 'Next', onPressed: onNext),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

class _OnboardingPage {
  const _OnboardingPage({
    required this.imageAsset,
    required this.title,
    required this.description,
  });

  final String imageAsset;
  final String title;
  final String description;
}
