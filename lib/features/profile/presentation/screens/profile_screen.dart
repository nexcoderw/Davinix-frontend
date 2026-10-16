import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool loading = false;

  Future<void> logout() async {
    if (loading) return;
    setState(() => loading = true);
    await ref.read(authControllerProvider.notifier).logout();
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    return CinematicBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('My Profile', style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: AppSpacing.lg),
            Center(
              child: Container(
                width: 170,
                height: 170,
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppGradients.cinematic,
                  boxShadow: [
                    BoxShadow(color: AppColors.primaryGlow, blurRadius: 24),
                  ],
                ),
                child: ClipOval(
                  child: user?.avatarUrl.isNotEmpty == true
                      ? Image.network(
                          user!.avatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Image.asset(
                            'assets/images/home5.png',
                            fit: BoxFit.cover,
                          ),
                        )
                      : Image.asset(
                          'assets/images/home5.png',
                          fit: BoxFit.cover,
                        ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              user?.displayName ?? 'DANIVIX viewer',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              user?.email.split('@').first ?? '',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadii.xl),
              child: AspectRatio(
                aspectRatio: 3.1,
                child: Image.asset(
                  'assets/images/home3.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: _ProfileAction(
                    icon: Icons.movie_outlined,
                    title: 'My Content',
                    subtitle: 'Watchlist and history',
                    onTap: () => context.go('/my-list'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _ProfileAction(
                    icon: Icons.person_outline,
                    title: 'Edit Profile',
                    subtitle: 'Name and biography',
                    onTap: () => context.push('/profile/edit'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _ProfileAction(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    subtitle: 'Account and privacy',
                    onTap: () => context.push('/settings'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            if (user?.role == 'creator' || user?.role == 'administrator') ...[
              PrimaryButton(
                label: 'Manage Creator Profile',
                icon: Icons.movie_creation_outlined,
                onPressed: () => context.push('/creator-profile/manage'),
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                label: 'Creator Earnings',
                onPressed: () => context.push('/creator/earnings'),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            if (user?.role == 'administrator' || user?.role == 'moderator') ...[
              PrimaryButton(
                label: 'Administration',
                icon: Icons.admin_panel_settings_outlined,
                onPressed: () => context.push('/admin'),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            SecondaryButton(
              label: 'Subscription Plans',
              onPressed: () => context.push('/billing/plans'),
            ),
            const SizedBox(height: AppSpacing.sm),
            SecondaryButton(
              label: 'AI Credit Wallet',
              onPressed: () => context.push('/credits/wallet'),
            ),
            const SizedBox(height: AppSpacing.sm),
            SecondaryButton(
              label: 'Billing History',
              onPressed: () => context.push('/billing/history'),
            ),
            const SizedBox(height: AppSpacing.sm),
            SecondaryButton(
              label: loading ? 'Signing out…' : 'Logout',
              onPressed: loading ? null : logout,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileAction extends StatelessWidget {
  const _ProfileAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppRadii.lg),
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: .72),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.surfaceElevated),
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.primary, width: 2),
            ),
            child: Icon(icon, color: AppColors.lavender),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    ),
  );
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: CinematicBackground(
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Back',
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back_ios_new),
                  ),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => context.go('/profile'),
                    icon: const Icon(Icons.close, size: 34),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: child,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    return _ProfilePage(
      title: 'Edit Profile',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 180,
              height: 180,
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppGradients.cinematic,
              ),
              child: ClipOval(
                child: Image.asset(
                  'assets/images/home5.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          TextFormField(
            initialValue: user?.displayName ?? '',
            readOnly: true,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            initialValue: user?.email.split('@').first ?? '',
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Username',
              prefixText: '@',
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            initialValue: user?.bio ?? '',
            readOnly: true,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Bio'),
          ),
          const SizedBox(height: AppSpacing.lg),
          const StatusPanel(
            message:
                'Profile and photo updates are unavailable until a documented account-update endpoint is added.',
          ),
          const SizedBox(height: AppSpacing.lg),
          const PrimaryButton(label: 'Save Changes', onPressed: null),
        ],
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => _ProfilePage(
    title: 'Settings',
    child: Column(
      children: [
        _SettingsTile(
          icon: Icons.person_outline,
          title: 'Account',
          onTap: () => context.push('/profile/edit'),
        ),
        _SettingsTile(
          icon: Icons.lock_outline,
          title: 'Privacy',
          subtitle: 'Managed by server policy',
        ),
        _SettingsTile(
          icon: Icons.notifications_none,
          title: 'Notifications',
          onTap: () => context.push('/notifications'),
        ),
        const _SettingsTile(
          icon: Icons.wifi,
          title: 'Streaming Quality',
          subtitle: 'Auto',
        ),
        const _SettingsTile(
          icon: Icons.download_outlined,
          title: 'Downloads',
          subtitle: 'Not available',
        ),
        const _SettingsTile(
          icon: Icons.language,
          title: 'Language',
          subtitle: 'English',
        ),
        _SettingsTile(
          icon: Icons.help_outline,
          title: 'Help & Support',
          onTap: () => context.push('/help'),
        ),
        const SizedBox(height: AppSpacing.xl),
        const DanivixWordmark(compact: true),
        const Text('Version 1.0.0', textAlign: TextAlign.center),
      ],
    ),
  );
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});
  @override
  Widget build(BuildContext context) => _ProfilePage(
    title: 'Help & Support',
    child: Column(
      children: const [
        TextField(
          readOnly: true,
          decoration: InputDecoration(
            hintText: 'Search help…',
            prefixIcon: Icon(Icons.search, color: AppColors.primary),
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        _SettingsTile(icon: Icons.person_outline, title: 'Account & Login'),
        _SettingsTile(icon: Icons.wifi, title: 'Streaming Issues'),
        _SettingsTile(
          icon: Icons.credit_card,
          title: 'Billing & Subscriptions',
        ),
        _SettingsTile(
          icon: Icons.movie_creation_outlined,
          title: 'Creating Movies',
        ),
        _SettingsTile(
          icon: Icons.sports_esports_outlined,
          title: 'Interactive Features',
        ),
        SizedBox(height: AppSpacing.lg),
        StatusPanel(
          message:
              'Direct support contact is not configured yet. No support request will be sent from this build.',
        ),
        SizedBox(height: AppSpacing.xl),
        DanivixWordmark(compact: true),
      ],
    ),
  );
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: ListTile(
      onTap: onTap,
      minTileHeight: 82,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        side: const BorderSide(color: AppColors.surfaceElevated),
      ),
      tileColor: AppColors.surface.withValues(alpha: .72),
      leading: Icon(icon, color: AppColors.lavender, size: 34),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: onTap == null
          ? null
          : const Icon(Icons.chevron_right, color: AppColors.lavender),
    ),
  );
}
