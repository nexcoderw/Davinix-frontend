import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/theme_controller.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../community/domain/community_models.dart';
import '../../../community/presentation/community_providers.dart';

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
    final profile = ref.watch(myCreatorProfileProvider);
    return CinematicBackground(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryDark,
                    AppColors.surface,
                    AppColors.background,
                  ],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(AppRadii.xl),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(child: DanivixWordmark(compact: true)),
                      IconButton(
                        tooltip: 'Notifications',
                        onPressed: () => context.push('/notifications'),
                        icon: const Icon(Icons.notifications_none),
                      ),
                      IconButton(
                        tooltip: 'Settings',
                        onPressed: () => context.push('/settings'),
                        icon: const Icon(Icons.settings_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    width: 124,
                    height: 124,
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppGradients.cinematic,
                      boxShadow: [
                        BoxShadow(color: AppColors.primaryGlow, blurRadius: 30),
                      ],
                    ),
                    child: ClipOval(
                      child: user?.avatarUrl.isNotEmpty == true
                          ? Image.network(
                              user!.avatarUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) =>
                                  _ProfilePlaceholder(name: user.displayName),
                            )
                          : _ProfilePlaceholder(name: user?.displayName ?? ''),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    user?.displayName ?? 'DANIVIX reader',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(
                    user?.email ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/profile/edit'),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit profile'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  profile.when(
                    loading: () =>
                        const AppLoadingIndicator(label: 'Loading profile'),
                    error: (_, _) => const SizedBox.shrink(),
                    data: (value) => _ProfileStats(profile: value),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Your DANIVIX',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _AccountTile(
                    icon: Icons.forum_outlined,
                    title: 'Messages',
                    subtitle: 'Conversations with readers and authors',
                    onTap: () => context.go('/messages'),
                  ),
                  _AccountTile(
                    icon: Icons.notifications_none,
                    title: 'Notifications',
                    subtitle: 'Follows, replies and story updates',
                    onTap: () => context.push('/notifications'),
                  ),
                  _AccountTile(
                    icon: Icons.workspace_premium_outlined,
                    title: 'Subscription',
                    subtitle: 'Plans and membership',
                    onTap: () => context.push('/billing/plans'),
                  ),
                  _AccountTile(
                    icon: Icons.receipt_long_outlined,
                    title: 'Payment history',
                    onTap: () => context.push('/billing/history'),
                  ),
                  _AccountTile(
                    icon: Icons.help_outline,
                    title: 'Help and support',
                    onTap: () => context.push('/help'),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  OutlinedButton.icon(
                    onPressed: loading ? null : logout,
                    icon: const Icon(Icons.logout),
                    label: Text(loading ? 'Signing out…' : 'Sign out'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStats extends StatelessWidget {
  const _ProfileStats({required this.profile});
  final CreatorProfile profile;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          _ProfileStat(value: profile.followingCount, label: 'Following'),
          const VerticalDivider(),
          _ProfileStat(value: profile.followerCount, label: 'Followers'),
          const VerticalDivider(),
          _ProfileStat(value: profile.publishedStoryCount, label: 'Stories'),
        ],
      ),
    ),
  );
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text('$value', style: Theme.of(context).textTheme.titleLarge),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    ),
  );
}

class _AccountTile extends StatelessWidget {
  const _AccountTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: ListTile(
      minTileHeight: 72,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Icon(icon, color: AppColors.lavender),
      ),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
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

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});
  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final name = TextEditingController();
  final bio = TextEditingController();
  final picker = ImagePicker();
  Uint8List? avatarBytes;
  String? avatarFilename;
  String? avatarContentType;
  bool initialized = false;
  bool saving = false;
  String? error;

  @override
  void dispose() {
    name.dispose();
    bio.dispose();
    super.dispose();
  }

  Future<void> chooseAvatar() async {
    final selected = await picker.pickImage(source: ImageSource.gallery);
    if (selected == null) return;
    final bytes = await selected.readAsBytes();
    final extension = selected.name.split('.').last.toLowerCase();
    final contentType = switch (extension) {
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => null,
    };
    if (contentType == null || bytes.length > 5 * 1024 * 1024) {
      setState(() {
        error = 'Choose a JPEG, PNG, or WebP image up to 5 MB.';
      });
      return;
    }
    setState(() {
      avatarBytes = bytes;
      avatarFilename = selected.name;
      avatarContentType = contentType;
      error = null;
    });
  }

  Future<void> save() async {
    if (name.text.trim().isEmpty || saving) return;
    setState(() {
      saving = true;
      error = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .updateProfile(displayName: name.text.trim(), bio: bio.text.trim());
      if (avatarBytes != null) {
        await ref
            .read(authControllerProvider.notifier)
            .uploadProfileImage(
              bytes: avatarBytes!,
              filename: avatarFilename!,
              contentType: avatarContentType!,
            );
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Profile updated.')));
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Profile could not be updated.');
      }
    } finally {
      if (mounted) {
        setState(() => saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    if (!initialized && user != null) {
      initialized = true;
      name.text = user.displayName;
      bio.text = user.bio;
    }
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
                child: avatarBytes != null
                    ? Image.memory(avatarBytes!, fit: BoxFit.cover)
                    : user?.avatarUrl.isNotEmpty == true
                    ? Image.network(
                        user!.avatarUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            _ProfilePlaceholder(name: name.text),
                      )
                    : _ProfilePlaceholder(name: name.text),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Semantics(
            button: true,
            label: 'Choose profile image from device',
            child: InkWell(
              onTap: saving ? null : chooseAvatar,
              borderRadius: BorderRadius.circular(AppRadii.lg),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainer,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  borderRadius: BorderRadius.circular(AppRadii.lg),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.cloud_upload_outlined, size: 32),
                    SizedBox(height: AppSpacing.sm),
                    Text('Choose profile image'),
                    SizedBox(height: AppSpacing.xs),
                    Text('JPEG, PNG, or WebP · up to 5 MB'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          TextFormField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            initialValue: user?.email ?? '',
            readOnly: true,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: bio,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Bio'),
          ),
          if (error != null) ...[
            const SizedBox(height: AppSpacing.md),
            StatusPanel(message: error!),
          ],
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: saving ? 'Saving…' : 'Save Changes',
            onPressed: saving ? null : save,
          ),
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
        Builder(
          builder: (context) {
            final themeController = DanivixThemeController.of(context);
            final usesLightTheme = themeController.themeMode == ThemeMode.light;
            return SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              secondary: Icon(
                usesLightTheme
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                color: Theme.of(context).colorScheme.secondary,
                size: 32,
              ),
              title: const Text('Light appearance'),
              subtitle: Text(
                usesLightTheme
                    ? 'Soft lavender surfaces are on'
                    : 'Cinematic dark mode is on',
              ),
              value: usesLightTheme,
              onChanged: (enabled) => themeController.onChanged(
                enabled ? ThemeMode.light : ThemeMode.dark,
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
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
          onTap: () => context.push('/settings/notifications'),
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

class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  Future<void> update(WidgetRef ref, NotificationPreferences value) async {
    await ref
        .read(communityRepositoryProvider)
        .updateNotificationPreferences(value);
    ref.invalidate(notificationPreferencesProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => _ProfilePage(
    title: 'Notifications',
    child: ref
        .watch(notificationPreferencesProvider)
        .when(
          loading: () => const AppLoadingIndicator(),
          error: (_, _) => AppErrorState(
            message: 'Notification preferences could not be loaded.',
            onRetry: () => ref.invalidate(notificationPreferencesProvider),
          ),
          data: (value) => Column(
            children: [
              SwitchListTile(
                title: const Text('New followers'),
                value: value.newFollowerEnabled,
                onChanged: (enabled) =>
                    update(ref, value.copyWith(newFollowerEnabled: enabled)),
              ),
              SwitchListTile(
                title: const Text('Comment replies'),
                value: value.commentReplyEnabled,
                onChanged: (enabled) =>
                    update(ref, value.copyWith(commentReplyEnabled: enabled)),
              ),
              SwitchListTile(
                title: const Text('Creator releases'),
                value: value.creatorReleaseEnabled,
                onChanged: (enabled) =>
                    update(ref, value.copyWith(creatorReleaseEnabled: enabled)),
              ),
              SwitchListTile(
                title: const Text('Publication updates'),
                value: value.publicationUpdatesEnabled,
                onChanged: (enabled) => update(
                  ref,
                  value.copyWith(publicationUpdatesEnabled: enabled),
                ),
              ),
            ],
          ),
        ),
  );
}

class _ProfilePlaceholder extends StatelessWidget {
  const _ProfilePlaceholder({required this.name});
  final String name;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(gradient: AppGradients.cinematic),
    child: Center(
      child: Text(
        name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
        style: Theme.of(context).textTheme.displayMedium,
      ),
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
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      tileColor: Theme.of(context).colorScheme.surface.withValues(alpha: .82),
      leading: Icon(
        icon,
        color: Theme.of(context).colorScheme.secondary,
        size: 34,
      ),
      title: Text(title, style: Theme.of(context).textTheme.bodyLarge),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: onTap == null
          ? null
          : Icon(
              Icons.chevron_right,
              color: Theme.of(context).colorScheme.secondary,
            ),
    ),
  );
}
