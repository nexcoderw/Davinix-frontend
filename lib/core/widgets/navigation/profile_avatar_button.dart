import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

class ProfileAvatarButton extends StatelessWidget {
  const ProfileAvatarButton({
    required this.onPressed,
    this.avatarUrl = '',
    this.displayName = '',
    super.key,
  });
  final VoidCallback onPressed;
  final String avatarUrl;
  final String displayName;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Center(
        child: Text(
          displayName.trim().isEmpty
              ? '?'
              : displayName.trim().characters.first.toUpperCase(),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
    return Semantics(
      label: 'Open profile',
      button: true,
      child: InkWell(
        onTap: onPressed,
        customBorder: const CircleBorder(),
        child: SizedBox.square(
          dimension: 56,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xxs),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: ClipOval(
                  child: avatarUrl.isEmpty
                      ? fallback
                      : Image.network(
                          avatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => fallback,
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
