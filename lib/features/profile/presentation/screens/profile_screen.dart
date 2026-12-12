export 'help_support_screen.dart';
import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/theme_controller.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../../core/widgets/feedback/primary_toast.dart';
import '../../../../core/widgets/layouts/responsive_layout.dart';
import '../../../authentication/domain/entities/auth_user.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../community/domain/community_models.dart';
import '../../../community/presentation/community_providers.dart';
import '../../../writing/domain/reading_preferences.dart';
import '../../../writing/presentation/story_providers.dart';
import '../../../writing/presentation/widgets/reading_preferences_sheet.dart';
import '../widgets/account_components.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool loading = false;

  Future<void> logout() async {
    if (loading) return;
    final confirmed = await showAccountConfirmationDialog(
      context,
      title: 'Sign out?',
      message:
          'You will need to sign in again to access messages, notifications, and account settings.',
      confirmLabel: 'Sign out',
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => loading = true);
    try {
      await ref.read(authControllerProvider.notifier).logout();
      if (mounted) context.go('/');
    } catch (_) {
      if (mounted) {
        setState(() => loading = false);
        showAppToast(
          context,
          message: 'Sign out could not be completed. Please try again.',
          variant: AppToastVariant.error,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final profile = ref.watch(myCreatorProfileProvider);
    final creator = profile.asData?.value;
    return CinematicBackground(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppResponsive.accountMaxWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.xxl,
              ),
              children: [
                Row(
                  children: [
                    const Expanded(child: DanivixWordmark(compact: true)),
                    IconButton(
                      tooltip: 'Notifications',
                      onPressed: () => context.push('/notifications'),
                      icon: const AppIcon(AppIcons.notificationsNone),
                    ),
                    IconButton(
                      tooltip: 'Settings',
                      onPressed: () => context.push('/settings'),
                      icon: const AppIcon(AppIcons.settingsOutlined),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _PersonalProfileHeader(user: user, profile: creator),
                const SizedBox(height: AppSpacing.md),
                profile.when(
                  loading: () =>
                      const AppLoadingIndicator(label: 'Loading profile'),
                  error: (_, _) => AppErrorState(
                    message: 'Your social profile could not be loaded.',
                    onRetry: () => ref.invalidate(myCreatorProfileProvider),
                  ),
                  data: (value) => _ProfileStats(profile: value),
                ),
                const SizedBox(height: AppSpacing.lg),
                AccountSection(
                  title: 'Community',
                  children: [
                    AccountMenuTile(
                      icon: AppIcons.forumOutlined,
                      title: 'Messages',
                      description: 'Conversations with readers and authors',
                      onTap: () => context.go('/community'),
                    ),
                    AccountMenuTile(
                      icon: AppIcons.notificationsNone,
                      title: 'Notifications',
                      description: 'Follows, replies, and story updates',
                      onTap: () => context.push('/notifications'),
                    ),
                    AccountMenuTile(
                      icon: AppIcons.peopleOutline,
                      title: 'Contact discovery',
                      description:
                          'Control verified-phone discoverability and invitations',
                      onTap: () => context.push('/settings/contacts'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AccountSection(
                  title: 'Membership',
                  children: [
                    AccountMenuTile(
                      icon: AppIcons.workspacePremiumOutlined,
                      title: 'Subscription',
                      description: 'View plans and current membership',
                      onTap: () => context.push('/billing/plans'),
                    ),
                    AccountMenuTile(
                      icon: AppIcons.receiptLongOutlined,
                      title: 'Payment history',
                      description: 'Transactions recorded for your account',
                      onTap: () => context.push('/billing/history'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AccountSection(
                  title: 'Account',
                  children: [
                    AccountMenuTile(
                      icon: AppIcons.settingsOutlined,
                      title: 'Settings',
                      description: 'Appearance, reading, and notifications',
                      onTap: () => context.push('/settings'),
                    ),
                    AccountMenuTile(
                      icon: AppIcons.helpOutline,
                      title: 'Help and support',
                      description: 'Answers for supported Danivix features',
                      onTap: () => context.push('/help'),
                    ),
                    AccountMenuTile(
                      icon: AppIcons.logout,
                      title: loading ? 'Signing out…' : 'Sign out',
                      description: 'End this session on this device',
                      destructive: true,
                      onTap: loading ? null : logout,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonalProfileHeader extends StatelessWidget {
  const _PersonalProfileHeader({required this.user, required this.profile});

  final AuthUser? user;
  final CreatorProfile? profile;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final name = user?.displayName.trim().isNotEmpty == true
        ? user!.displayName.trim()
        : profile?.displayName.trim().isNotEmpty == true
        ? profile!.displayName.trim()
        : 'Danivix reader';
    final biography = user?.bio.trim().isNotEmpty == true
        ? user!.bio.trim()
        : profile?.biography.trim() ?? '';
    return Material(
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.large),
        side: BorderSide(color: colors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            AccountProfileAvatar(name: name, avatarUrl: user?.avatarUrl ?? ''),
            const SizedBox(height: AppSpacing.sm),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (profile != null)
              Text(
                '@${profile!.username}',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: colors.secondaryText),
              ),
            if (biography.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                biography,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: colors.secondaryText),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: 'Edit profile',
              leadingIcon: AppIcons.editOutlined,
              variant: AppButtonVariant.secondary,
              onPressed: () => context.push('/profile/edit'),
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
          AccountStat(
            value: profile.followingCount,
            label: 'Following',
            onTap: () => context.push('/creators/${profile.id}/following'),
          ),
          const VerticalDivider(),
          AccountStat(
            value: profile.followerCount,
            label: 'Followers',
            onTap: () => context.push('/creators/${profile.id}/followers'),
          ),
          const VerticalDivider(),
          AccountStat(value: profile.publishedStoryCount, label: 'Stories'),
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
                    icon: const AppIcon(AppIcons.arrowBackIosNew),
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
                    icon: const AppIcon(AppIcons.close, size: 34),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.xxl,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppResponsive.accountMaxWidth,
                    ),
                    child: SizedBox(width: double.infinity, child: child),
                  ),
                ),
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
  final email = TextEditingController();
  final picker = ImagePicker();
  Uint8List? avatarBytes;
  String? avatarFilename;
  String? avatarContentType;
  bool initialized = false;
  bool saving = false;
  String? error;
  String initialName = '';
  String initialBio = '';

  bool get valid =>
      name.text.trim().isNotEmpty &&
      name.text.trim().length <= 80 &&
      bio.text.trim().length <= 500;
  bool get changed =>
      name.text.trim() != initialName ||
      bio.text.trim() != initialBio ||
      avatarBytes != null;

  @override
  void initState() {
    super.initState();
    name.addListener(formChanged);
    bio.addListener(formChanged);
  }

  void formChanged() {
    if (initialized && mounted) setState(() {});
  }

  @override
  void dispose() {
    name.removeListener(formChanged);
    bio.removeListener(formChanged);
    name.dispose();
    bio.dispose();
    email.dispose();
    super.dispose();
  }

  Future<void> chooseAvatar() async {
    try {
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
    } catch (_) {
      if (mounted) {
        setState(() => error = 'The selected image could not be opened.');
      }
    }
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
        ref.invalidate(myCreatorProfileProvider);
        initialName = name.text.trim();
        initialBio = bio.text.trim();
        avatarBytes = null;
        avatarFilename = null;
        avatarContentType = null;
        showAppToast(
          context,
          message: 'Profile updated.',
          variant: AppToastVariant.success,
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Profile could not be updated.');
        showAppToast(
          context,
          message: 'Profile could not be updated. Your changes were kept.',
          variant: AppToastVariant.error,
        );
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
      name.text = user.displayName;
      bio.text = user.bio;
      email.text = user.email;
      initialName = user.displayName.trim();
      initialBio = user.bio.trim();
      initialized = true;
    }
    return _ProfilePage(
      title: 'Edit Profile',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: AccountProfileAvatar(
              name: name.text,
              avatarUrl: user?.avatarUrl ?? '',
              bytes: avatarBytes,
              size: 96,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: avatarBytes == null
                ? 'Choose profile image'
                : 'Change image',
            leadingIcon: AppIcons.cloudUploadOutlined,
            variant: AppButtonVariant.secondary,
            onPressed: saving ? null : chooseAvatar,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'JPEG, PNG, or WebP · up to 5 MB',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: context.appColors.secondaryText,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          AppTextField(
            controller: name,
            label: 'Display name',
            hint: 'How your name appears on Danivix',
            icon: AppIcons.personOutline,
            maxLength: 80,
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: email,
            label: 'Email address',
            icon: AppIcons.mailOutline,
            readOnly: true,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Email is used for account access and cannot be changed here.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: context.appColors.secondaryText,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(
            controller: bio,
            label: 'Biography',
            hint: 'Tell readers a little about yourself',
            icon: AppIcons.editOutlined,
            minLines: 3,
            maxLines: 6,
            maxLength: 500,
          ),
          if (error != null) ...[
            const SizedBox(height: AppSpacing.md),
            StatusPanel(message: error!),
          ],
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: 'Save changes',
            loading: saving,
            icon: AppIcons.checkRounded,
            onPressed: saving || !changed || !valid ? null : save,
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> openReadingPreferences(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final accountId = ref.read(authControllerProvider).user?.id;
    final repository = ref.read(readingPreferencesRepositoryProvider);
    final darkApplicationTheme =
        Theme.of(context).brightness == Brightness.dark;
    final current =
        await repository.load(accountId) ??
        ReadingPreferences.defaults(darkApplicationTheme: darkApplicationTheme);
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(
        maxWidth: AppResponsive.dialogMaxWidth,
      ),
      builder: (sheetContext) => ReadingPreferencesSheet(
        initialPreferences: current,
        onChanged: (value) async {
          try {
            await repository.save(accountId, value);
          } catch (_) {
            if (sheetContext.mounted) {
              showAppToast(
                sheetContext,
                message: 'Reading preferences could not be saved.',
                variant: AppToastVariant.error,
              );
            }
          }
        },
        onReset: () async {
          try {
            await repository.reset(accountId);
          } catch (_) {
            if (context.mounted) {
              showAppToast(
                context,
                message: 'Reading preferences could not be reset.',
                variant: AppToastVariant.error,
              );
            }
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => _ProfilePage(
    title: 'Settings',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountSection(
          title: 'Account',
          children: [
            AccountMenuTile(
              icon: AppIcons.personOutline,
              title: 'Personal information',
              description: 'Display name, biography, and profile image',
              onTap: () => context.push('/profile/edit'),
            ),
            AccountMenuTile(
              icon: AppIcons.peopleOutline,
              title: 'Contact discovery',
              description: 'Phone verification and discoverability',
              onTap: () => context.push('/settings/contacts'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AccountSection(
          title: 'Preferences',
          children: [
            const _AppearanceControl(),
            AccountMenuTile(
              icon: AppIcons.menuBookOutlined,
              title: 'Reading preferences',
              description: 'Reading theme, text size, spacing, and font',
              onTap: () => openReadingPreferences(context, ref),
            ),
            AccountMenuTile(
              icon: AppIcons.notificationsNone,
              title: 'Notification preferences',
              description: 'Choose which supported updates you receive',
              onTap: () => context.push('/settings/notifications'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AccountSection(
          title: 'Membership',
          children: [
            AccountMenuTile(
              icon: AppIcons.workspacePremiumOutlined,
              title: 'Subscription',
              description: 'Plans and current membership status',
              onTap: () => context.push('/billing/plans'),
            ),
            AccountMenuTile(
              icon: AppIcons.receiptLongOutlined,
              title: 'Payment history',
              description: 'Transactions recorded for your account',
              onTap: () => context.push('/billing/history'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AccountSection(
          title: 'About and support',
          children: [
            AccountMenuTile(
              icon: AppIcons.helpOutline,
              title: 'Help and support',
              description: 'Frequently asked questions and account guidance',
              onTap: () => context.push('/help'),
            ),
            const AccountMenuTile(
              icon: AppIcons.information,
              title: 'Danivix',
              description: 'Version 1.0.0',
            ),
          ],
        ),
      ],
    ),
  );
}

class _AppearanceControl extends StatelessWidget {
  const _AppearanceControl();

  @override
  Widget build(BuildContext context) {
    final controller = DanivixThemeController.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon(
                controller.themeMode == ThemeMode.dark
                    ? AppIcons.darkModeOutlined
                    : AppIcons.lightModeOutlined,
                color: context.appColors.information,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Application appearance',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'System follows your device. Reading themes remain independent.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: context.appColors.secondaryText,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.system, label: Text('System')),
              ButtonSegment(value: ThemeMode.light, label: Text('Light')),
              ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
            ],
            selected: {controller.themeMode},
            onSelectionChanged: (values) => controller.onChanged(values.single),
          ),
        ],
      ),
    );
  }
}

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  NotificationPreferences? local;
  final pending = <String>{};

  Future<void> update(
    String key,
    NotificationPreferences previous,
    NotificationPreferences next,
  ) async {
    if (!pending.add(key)) return;
    setState(() => local = next);
    try {
      final saved = await ref
          .read(communityRepositoryProvider)
          .updateNotificationPreferences(next);
      if (mounted) setState(() => local = saved);
      ref.invalidate(notificationPreferencesProvider);
    } catch (_) {
      if (mounted) {
        setState(() => local = previous);
        showAppToast(
          context,
          message: 'Notification preference could not be updated.',
          variant: AppToastVariant.error,
        );
      }
    } finally {
      if (mounted) setState(() => pending.remove(key));
    }
  }

  @override
  Widget build(BuildContext context) => _ProfilePage(
    title: 'Notifications',
    child: ref
        .watch(notificationPreferencesProvider)
        .when(
          loading: () => const AppLoadingIndicator(),
          error: (_, _) => AppErrorState(
            message: 'Notification preferences could not be loaded.',
            onRetry: () => ref.invalidate(notificationPreferencesProvider),
          ),
          data: (remote) {
            local ??= remote;
            final value = local!;
            return AccountSection(
              title: 'In-app notifications',
              description:
                  'These preferences control persistent Danivix notifications. Device push notifications are not currently configured.',
              children: [
                _PreferenceSwitch(
                  title: 'New followers',
                  description: 'When another member follows your profile',
                  value: value.newFollowerEnabled,
                  busy: pending.contains('followers'),
                  onChanged: (enabled) => update(
                    'followers',
                    value,
                    value.copyWith(newFollowerEnabled: enabled),
                  ),
                ),
                _PreferenceSwitch(
                  title: 'Comment replies',
                  description: 'Replies to comments you have written',
                  value: value.commentReplyEnabled,
                  busy: pending.contains('comments'),
                  onChanged: (enabled) => update(
                    'comments',
                    value,
                    value.copyWith(commentReplyEnabled: enabled),
                  ),
                ),
                _PreferenceSwitch(
                  title: 'Creator releases',
                  description: 'New releases from creators you follow',
                  value: value.creatorReleaseEnabled,
                  busy: pending.contains('releases'),
                  onChanged: (enabled) => update(
                    'releases',
                    value,
                    value.copyWith(creatorReleaseEnabled: enabled),
                  ),
                ),
                _PreferenceSwitch(
                  title: 'Publication updates',
                  description: 'Review updates for your submitted publications',
                  value: value.publicationUpdatesEnabled,
                  busy: pending.contains('publication'),
                  onChanged: (enabled) => update(
                    'publication',
                    value,
                    value.copyWith(publicationUpdatesEnabled: enabled),
                  ),
                ),
              ],
            );
          },
        ),
  );
}

class _PreferenceSwitch extends StatelessWidget {
  const _PreferenceSwitch({
    required this.title,
    required this.description,
    required this.value,
    required this.busy,
    required this.onChanged,
  });

  final String title;
  final String description;
  final bool value;
  final bool busy;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    toggled: value,
    label: title,
    child: SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      title: Text(title),
      subtitle: Text(description),
      value: value,
      onChanged: busy ? null : onChanged,
      secondary: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
    ),
  );
}
