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
import '../../../writing/presentation/story_providers.dart';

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
                          errorBuilder: (_, _, _) =>
                              _ProfilePlaceholder(name: user.displayName),
                        )
                      : _ProfilePlaceholder(name: user?.displayName ?? ''),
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
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _ProfileAction(
                    icon: Icons.menu_book_outlined,
                    title: 'My Stories',
                    subtitle: 'Drafts and published work',
                    onTap: () => context.go('/create'),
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
            Text(
              'Stories I wrote',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppSpacing.md),
            ref
                .watch(storiesProvider)
                .when(
                  loading: () =>
                      const AppLoadingIndicator(label: 'Loading stories'),
                  error: (_, _) => AppErrorState(
                    message: 'Your stories could not be loaded.',
                    onRetry: () => ref.invalidate(storiesProvider),
                  ),
                  data: (stories) => stories.isEmpty
                      ? const AppEmptyState(
                          title: 'Your first story is waiting',
                          message: 'Start writing and it will appear here.',
                        )
                      : Column(
                          children: stories
                              .map(
                                (story) => Card(
                                  child: ListTile(
                                    leading: const Icon(
                                      Icons.auto_stories_outlined,
                                    ),
                                    title: Text(story.title),
                                    subtitle: Text(
                                      '${story.chapters.length} chapters · ${story.status}',
                                    ),
                                    trailing: const Icon(Icons.chevron_right),
                                    onTap: () => context.push(
                                      '/stories/${story.id}/edit',
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: 'Manage Public Profile',
              icon: Icons.person_outline,
              onPressed: () => context.push('/creator-profile/manage'),
            ),
            const SizedBox(height: AppSpacing.sm),
            if (user?.role == 'creator' || user?.role == 'administrator') ...[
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
