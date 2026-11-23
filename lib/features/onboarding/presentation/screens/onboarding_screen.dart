import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../../../core/widgets/controls/app_button.dart';
import '../widgets/onboarding_page.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({this.onComplete, super.key});
  final Future<void> Function()? onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int page = 0;
  bool finishing = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> finish() async {
    if (finishing) return;
    finishing = true;
    try {
      await (widget.onComplete?.call() ??
          AppPreferences().completeOnboarding());
    } catch (_) {
      // Preference storage must not prevent access to public reading.
    }
    if (mounted) context.go('/');
  }

  void next() {
    if (page == 1) {
      finish();
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.jumpToPage(1);
    } else {
      controller.nextPage(
        duration: AppMotion.standard,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    body: Stack(
      fit: StackFit.expand,
      children: [
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppMotion.standard,
          child: SizedBox.expand(
            key: ValueKey(page),
            child: Image.asset(
              page == 0
                  ? 'assets/images/introduction1.png'
                  : 'assets/images/introduction2.png',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              excludeFromSemantics: true,
            ),
          ),
        ),
        const ColoredBox(color: AppColors.scrim),
        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Row(
                  children: [
                    Text(
                      'DANIVIX',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppColors.onArtwork,
                        letterSpacing: 2,
                      ),
                    ),
                    const Spacer(),
                    Tooltip(
                      message: 'Skip onboarding',
                      child: TextButton.icon(
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.onArtwork,
                        ),
                        onPressed: finish,
                        icon: const Icon(Icons.skip_next_rounded),
                        label: const Text('Skip'),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: controller,
                  itemCount: 2,
                  onPageChanged: (value) => setState(() => page = value),
                  itemBuilder: (context, index) => OnboardingPage(index: index),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: SizedBox(
                  width: double.infinity,
                  child: PrimaryButton(
                    label: page == 0 ? 'Next' : 'Start reading',
                    icon: page == 0
                        ? Icons.arrow_forward_rounded
                        : Icons.menu_book_rounded,
                    onPressed: next,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
