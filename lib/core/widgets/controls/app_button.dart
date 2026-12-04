import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../icons/app_icon.dart';

enum AppButtonVariant { primary, secondary, tertiary, destructive }

class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.leadingIcon,
    this.trailingIcon,
    this.selected = false,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool loading;
  final AppIconData? leadingIcon;
  final AppIconData? trailingIcon;
  final bool selected;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = _LoadingButtonContent(
      label: label,
      loading: loading,
      leadingIcon: leadingIcon,
      trailingIcon: trailingIcon,
      indicatorColor: _foregroundColor(context),
    );
    final callback = loading ? null : onPressed;
    final style = _style(context);
    final button = switch (variant) {
      AppButtonVariant.primary => ElevatedButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
      AppButtonVariant.tertiary => TextButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
      AppButtonVariant.destructive => ElevatedButton(
        onPressed: callback,
        style: style,
        child: child,
      ),
    };
    return Semantics(
      button: true,
      enabled: callback != null,
      selected: selected,
      label: loading ? '$label, in progress' : label,
      child: SizedBox(width: expand ? double.infinity : null, child: button),
    );
  }

  ButtonStyle? _style(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final selectedStyle = selected
        ? ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(
              colors.informationContainer,
            ),
            foregroundColor: WidgetStatePropertyAll(colors.information),
            side: WidgetStatePropertyAll(BorderSide(color: colors.information)),
          )
        : null;
    return switch (variant) {
      AppButtonVariant.primary => theme.elevatedButtonTheme.style,
      AppButtonVariant.secondary => theme.outlinedButtonTheme.style?.merge(
        selectedStyle,
      ),
      AppButtonVariant.tertiary => theme.textButtonTheme.style?.merge(
        selectedStyle,
      ),
      AppButtonVariant.destructive => theme.elevatedButtonTheme.style?.copyWith(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? colors.secondarySurface
              : colors.error,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? colors.mutedText
              : theme.brightness == Brightness.dark
              ? AppColors.darkBackground
              : Colors.white,
        ),
      ),
    };
  }

  Color _foregroundColor(BuildContext context) {
    final colors = context.appColors;
    return switch (variant) {
      AppButtonVariant.primary => colors.onPrimaryButton,
      AppButtonVariant.secondary ||
      AppButtonVariant.tertiary => colors.information,
      AppButtonVariant.destructive =>
        Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkBackground
            : Colors.white,
    };
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    this.trailingIcon,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final AppIconData? icon;
  final AppIconData? trailingIcon;
  final bool expand;

  @override
  Widget build(BuildContext context) => AppButton(
    label: label,
    onPressed: onPressed,
    loading: loading,
    leadingIcon: icon ?? _actionIcon(label),
    trailingIcon: trailingIcon,
    expand: expand,
  );
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.selected = false,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppIconData? icon;
  final AppIconData? trailingIcon;
  final bool selected;
  final bool expand;

  @override
  Widget build(BuildContext context) => AppButton(
    label: label,
    onPressed: onPressed,
    variant: AppButtonVariant.secondary,
    leadingIcon: icon ?? _actionIcon(label),
    trailingIcon: trailingIcon,
    selected: selected,
    expand: expand,
  );
}

class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
    this.destructive = false,
    this.foregroundColor,
    super.key,
  });

  final AppIconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool selected;
  final bool destructive;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      isSelected: selected,
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(
          Size.square(AppSizes.minTouchTarget),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (selected) return colors.informationContainer;
          return Colors.transparent;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return colors.mutedText;
          if (destructive) return colors.error;
          if (foregroundColor != null) return foregroundColor;
          return selected ? colors.information : colors.secondaryText;
        }),
      ),
      icon: AppIcon(icon, size: 20),
    );
  }
}

class _LoadingButtonContent extends StatelessWidget {
  const _LoadingButtonContent({
    required this.label,
    required this.loading,
    required this.indicatorColor,
    this.leadingIcon,
    this.trailingIcon,
  });

  final String label;
  final bool loading;
  final Color indicatorColor;
  final AppIconData? leadingIcon;
  final AppIconData? trailingIcon;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      Opacity(
        opacity: loading ? 0 : 1,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leadingIcon != null) ...[
              AppIcon(leadingIcon!, size: 20),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(child: Text(label, textAlign: TextAlign.center)),
            if (trailingIcon != null) ...[
              const SizedBox(width: AppSpacing.xs),
              AppIcon(trailingIcon!, size: 20),
            ],
          ],
        ),
      ),
      if (loading)
        SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: indicatorColor,
          ),
        ),
    ],
  );
}

AppIconData _actionIcon(String label) {
  final action = label.toLowerCase();
  if (action.contains('login') || action.contains('sign in')) {
    return AppIcons.loginRounded;
  }
  if (action.contains('sign up') || action.contains('account')) {
    return AppIcons.personAddAlt1Rounded;
  }
  if (action.contains('save') || action.contains('following')) {
    return AppIcons.checkRounded;
  }
  if (action.contains('message')) return AppIcons.chatBubbleOutlineRounded;
  if (action.contains('share')) return AppIcons.iosShareRounded;
  if (action.contains('search')) return AppIcons.searchRounded;
  if (action.contains('retry') || action.contains('try again')) {
    return AppIcons.refreshRounded;
  }
  if (action.contains('read') || action.contains('story')) {
    return AppIcons.menuBookRounded;
  }
  if (action.contains('cancel') || action.contains('close')) {
    return AppIcons.closeRounded;
  }
  if (action.contains('pay') || action.contains('checkout')) {
    return AppIcons.paymentRounded;
  }
  return AppIcons.arrowForwardRounded;
}
