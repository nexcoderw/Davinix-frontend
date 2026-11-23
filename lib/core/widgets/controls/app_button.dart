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
  final IconData? icon;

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
          Icon(icon ?? _actionIcon(label), size: 20),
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
  final IconData? icon;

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
    icon: Icon(icon ?? _actionIcon(label), size: 20),
    label: Text(label),
  );
}

// Legacy callers can omit the icon; new callers should supply the action icon.
IconData _actionIcon(String label) {
  final action = label.toLowerCase();
  if (action.contains('login') || action.contains('sign in')) {
    return Icons.login_rounded;
  }
  if (action.contains('sign up') || action.contains('account')) {
    return Icons.person_add_alt_1_rounded;
  }
  if (action.contains('save')) {
    return Icons.check_rounded;
  }
  if (action.contains('message')) {
    return Icons.chat_bubble_outline_rounded;
  }
  if (action.contains('share')) {
    return Icons.ios_share_rounded;
  }
  if (action.contains('search')) {
    return Icons.search_rounded;
  }
  if (action.contains('retry') || action.contains('try again')) {
    return Icons.refresh_rounded;
  }
  if (action.contains('read') || action.contains('story')) {
    return Icons.menu_book_rounded;
  }
  if (action.contains('cancel') || action.contains('close')) {
    return Icons.close_rounded;
  }
  if (action.contains('pay') || action.contains('checkout')) {
    return Icons.payment_rounded;
  }
  return Icons.arrow_forward_rounded;
}
