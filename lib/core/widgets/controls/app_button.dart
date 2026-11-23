import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.icon,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final AppIconData? icon;

  @override
  Widget build(BuildContext context) => ElevatedButton(
    style: ElevatedButton.styleFrom(
      shape: const StadiumBorder(),
      elevation: 0,
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.onArtwork,
      minimumSize: const Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      textStyle: const TextStyle(
        fontFamily: 'Outfit',
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    ),
    onPressed: loading ? null : onPressed,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (loading)
          SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          )
        else
          AppIcon(icon ?? _actionIcon(label), size: 20),
        const SizedBox(width: AppSpacing.xs),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    ),
  );
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });
  final String label;
  final VoidCallback? onPressed;
  final AppIconData? icon;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      shape: const StadiumBorder(),
      minimumSize: const Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.sm,
      ),
      textStyle: const TextStyle(
        fontFamily: 'Outfit',
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    ),
    onPressed: onPressed,
    icon: AppIcon(icon ?? _actionIcon(label), size: 20),
    label: Text(label),
  );
}

// Legacy callers can omit the icon; new callers should supply the action icon.
AppIconData _actionIcon(String label) {
  final action = label.toLowerCase();
  if (action.contains('login') || action.contains('sign in')) {
    return AppIcons.loginRounded;
  }
  if (action.contains('sign up') || action.contains('account')) {
    return AppIcons.personAddAlt1Rounded;
  }
  if (action.contains('save')) {
    return AppIcons.checkRounded;
  }
  if (action.contains('message')) {
    return AppIcons.chatBubbleOutlineRounded;
  }
  if (action.contains('share')) {
    return AppIcons.iosShareRounded;
  }
  if (action.contains('search')) {
    return AppIcons.searchRounded;
  }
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
