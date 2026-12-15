import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';

enum AppViewport { compact, mobile, largeMobile, tablet, desktop, largeDesktop }

/// One application-wide source of truth for adaptive layout decisions.
abstract final class AppBreakpoints {
  static const compact = 375.0;
  static const largeMobile = 600.0;
  static const tablet = 768.0;
  static const desktop = 1024.0;
  static const largeDesktop = 1440.0;

  static AppViewport viewportFor(double width) {
    if (width < compact) return AppViewport.compact;
    if (width < largeMobile) return AppViewport.mobile;
    if (width < tablet) return AppViewport.largeMobile;
    if (width < desktop) return AppViewport.tablet;
    if (width < largeDesktop) return AppViewport.desktop;
    return AppViewport.largeDesktop;
  }
}

abstract final class AppResponsive {
  static const pageMaxWidth = 1200.0;
  static const accountMaxWidth = 760.0;
  static const formMaxWidth = 440.0;
  static const dialogMaxWidth = 560.0;
  static const messageMaxWidth = 520.0;
  static const toastMaxWidth = 520.0;

  static double horizontalPadding(double width) =>
      switch (AppBreakpoints.viewportFor(width)) {
        AppViewport.compact => AppSpacing.md,
        AppViewport.mobile => AppSpacing.ml,
        AppViewport.largeMobile => AppSpacing.lg,
        AppViewport.tablet => AppSpacing.xl,
        AppViewport.desktop => AppSpacing.xxl,
        AppViewport.largeDesktop => 48,
      };

  static EdgeInsets pagePadding(
    double width, {
    double top = AppSpacing.md,
    double bottom = AppSpacing.xxl,
  }) {
    final horizontal = horizontalPadding(width);
    return EdgeInsets.fromLTRB(horizontal, top, horizontal, bottom);
  }

  static bool useNavigationRail(double width) =>
      width >= AppBreakpoints.desktop;
}

/// Centers page content without allowing readable surfaces to stretch forever.
class AppConstrainedContent extends StatelessWidget {
  const AppConstrainedContent({
    required this.child,
    this.maxWidth = AppResponsive.pageMaxWidth,
    this.padding,
    this.alignment = Alignment.topCenter,
    super.key,
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry? padding;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => Align(
    alignment: alignment,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: Padding(
        padding: padding ?? EdgeInsets.zero,
        child: SizedBox(width: double.infinity, child: child),
      ),
    ),
  );
}
