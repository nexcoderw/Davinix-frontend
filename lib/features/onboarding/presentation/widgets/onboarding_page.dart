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
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  child: SizedBox(
                    height: constraints.maxHeight * .44,
                    child: Image.asset(
                      index == 0
                          ? 'assets/images/introduction1.png'
                          : 'assets/images/introduction2.png',
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppReveal(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        index == 0 ? 'YOUR NEXT CHAPTER' : 'READ TOGETHER',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        index == 0
                            ? 'Stories\nWithout Limits'
                            : 'Originals.\nCreators. You.',
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        index == 0
                            ? 'Find an original story. Open a chapter and read at your own pace.'
                            : 'Meet the readers on your chapter. Share a thought, follow an author, or start a conversation.',
                        style: theme.textTheme.bodyLarge,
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
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outlineVariant,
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
