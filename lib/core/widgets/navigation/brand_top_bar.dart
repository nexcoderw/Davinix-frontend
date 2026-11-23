import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../motion/app_reveal.dart';
import 'profile_avatar_button.dart';

/// Minimal brand navigation; authentication state is supplied by the screen.
class BrandTopBar extends StatelessWidget {
  const BrandTopBar({
    required this.signedIn,
    required this.onAction,
    required this.onHome,
    this.avatarUrl = '',
    this.displayName = '',
    super.key,
  });
  final bool signedIn;
  final VoidCallback onAction;
  final VoidCallback onHome;
  final String avatarUrl;
  final String displayName;

  @override
  Widget build(BuildContext context) => AppReveal(
    child: SizedBox(
      height: 76,
      child: Row(
        children: [
          Semantics(
            label: 'DANIVIX home',
            button: true,
            child: InkWell(
              onTap: onHome,
              borderRadius: BorderRadius.circular(AppRadii.md),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 48,
                  height: 48,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
          const Spacer(),
          Tooltip(
            message: signedIn ? 'Open profile' : 'Sign in',
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppMotion.quick,
              child: signedIn
                  ? ProfileAvatarButton(
                      key: const ValueKey('profile-avatar'),
                      onPressed: onAction,
                      avatarUrl: avatarUrl,
                      displayName: displayName,
                    )
                  : FilledButton.icon(
                      key: ValueKey(signedIn),
                      onPressed: onAction,
                      icon: AppIcon(
                        signedIn
                            ? AppIcons.personOutlineRounded
                            : AppIcons.loginRounded,
                        size: 20,
                      ),
                      label: Text(signedIn ? 'Profile' : 'Sign in'),
                    ),
            ),
          ),
        ],
      ),
    ),
  );
}
