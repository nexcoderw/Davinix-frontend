import 'package:flutter/material.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/motion/app_reveal.dart';

class OnboardingPage extends StatelessWidget {
  const OnboardingPage({required this.index, super.key});
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reducedMotion = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              constraints.maxHeight > 400
                  ? constraints.maxHeight * .38
                  : AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppReveal(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        index == 0 ? 'YOUR NEXT CHAPTER' : 'READ TOGETHER',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppColors.onArtwork,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        index == 0
                            ? 'Stories\nWithout Limits'
                            : 'Originals.\nCreators. You.',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: AppColors.onArtwork,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        index == 0
                            ? 'Find an original story. Open a chapter and read at your own pace.'
                            : 'Meet the readers on your chapter. Share a thought, follow an author, or start a conversation.',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: AppColors.onArtwork,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Semantics(
                  label: 'Onboarding page ${index + 1} of 2',
                  child: Row(
                    children: List.generate(
                      2,
                      (step) => AnimatedContainer(
                        duration: reducedMotion
                            ? Duration.zero
                            : AppMotion.quick,
                        width: step == index ? AppSpacing.xl : AppSpacing.xs,
                        height: AppSpacing.xs,
                        margin: const EdgeInsets.only(right: AppSpacing.xs),
                        decoration: BoxDecoration(
                          color: step == index
                              ? AppColors.onArtwork
                              : AppColors.onArtwork.withValues(alpha: .35),
                          borderRadius: BorderRadius.circular(AppRadii.xl),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
