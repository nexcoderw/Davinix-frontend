import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

/// A single quiet entrance; disabled when the device requests less motion.
class AppReveal extends StatelessWidget {
  const AppReveal({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.standard,
    child: child,
    builder: (context, value, child) => Opacity(
      opacity: value,
      child: Transform.translate(
        offset: Offset(0, AppSpacing.xs * (1 - value)),
        child: child,
      ),
    ),
  );
}
