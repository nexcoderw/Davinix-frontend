import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../icons/app_icon.dart';
import '../motion/app_reveal.dart';

/// Shared keyboard-safe form shell for every authentication route.
class AuthPageLayout extends StatelessWidget {
  const AuthPageLayout({
    required this.child,
    required this.title,
    required this.subtitle,
    this.onClose,
    super.key,
  });
  final Widget child;
  final String title;
  final String subtitle;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, bounds) => SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.contentMaxWidth,
              ),
              child: AppReveal(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Image.asset(
                          'assets/images/d_logo.png',
                          width: 56,
                          height: 56,
                          fit: BoxFit.contain,
                          semanticLabel: 'DANIVIX',
                        ),
                        const Spacer(),
                        if (onClose != null)
                          IconButton(
                            tooltip: 'Close',
                            onPressed: onClose,
                            icon: const AppIcon(
                              AppIcons.closeRounded,
                              size: 20,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      title,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    child,
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
