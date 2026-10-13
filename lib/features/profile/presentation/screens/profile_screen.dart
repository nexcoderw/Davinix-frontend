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
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          const DanivixWordmark(compact: true),
          const SizedBox(height: AppSpacing.xl),
          CircleAvatar(
            radius: 48,
            backgroundColor: AppColors.primaryDark,
            child: Text(
              (user?.displayName.isNotEmpty ?? false)
                  ? user!.displayName[0].toUpperCase()
                  : 'D',
              style: Theme.of(context).textTheme.displaySmall,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            user?.displayName ?? 'DANIVIX viewer',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            user?.email ?? '',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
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
    );
  }
}
