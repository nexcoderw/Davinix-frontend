import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/feedback/primary_toast.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../domain/community_models.dart';
import '../community_providers.dart';
import '../community_widgets.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});
  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool markingAll = false;
  final marking = <String>{};
  void refresh() {
    ref.invalidate(notificationsProvider);
    ref.invalidate(unreadNotificationsProvider);
  }

  Future<bool> mark(CommunityNotification item) async {
    if (item.isRead) return true;
    if (!marking.add(item.id)) return false;
    try {
      await ref.read(communityRepositoryProvider).markRead(item.id);
      if (mounted) refresh();
      return true;
    } catch (_) {
      if (mounted) {
        showPrimaryToast(
          context,
          'Could not mark this notification as read. Please try again.',
        );
      }
      return false;
    } finally {
      marking.remove(item.id);
    }
  }

  Future<void> readAll() async {
    if (markingAll) return;
    setState(() => markingAll = true);
    try {
      await ref.read(communityRepositoryProvider).markAllRead();
      if (mounted) {
        refresh();
        showPrimaryToast(
          context,
          'Notifications marked as read.',
          icon: AppIcons.checkRounded,
        );
      }
    } catch (_) {
      if (mounted) {
        showPrimaryToast(
          context,
          'Could not mark notifications as read. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => markingAll = false);
    }
  }

  Future<void> open(CommunityNotification item) async {
    if (!await mark(item) || !mounted) return;
    final path = item.destinationPath;
    if (path.startsWith('/studio/')) {
      showPrimaryToast(context, 'Open this update on the Danivix website.');
      return;
    }
    if (path.startsWith('/') && !path.startsWith('//')) {
      context.push(path);
    } else {
      showPrimaryToast(context, 'This notification has no linked page.');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(notificationsProvider, (previous, next) {
      if (next.hasError && previous?.error != next.error) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            showPrimaryToast(
              context,
              'Notifications could not be loaded. Check your connection and retry.',
            );
          }
        });
      }
    });
    final items = ref.watch(notificationsProvider);
    final theme = AppTheme.dark.copyWith(
      scaffoldBackgroundColor: AppNotifications.background,
      colorScheme: AppTheme.dark.colorScheme.copyWith(
        surface: AppNotifications.card,
        onSurface: AppNotifications.text,
      ),
    );
    return Theme(
      data: theme,
      child: Scaffold(
        backgroundColor: AppNotifications.background,
        appBar: AppBar(
          backgroundColor: AppNotifications.background,
          foregroundColor: AppNotifications.text,
          surfaceTintColor: Colors.transparent,
          title: const Text('Notifications'),
          leading: IconButton(
            tooltip: 'Back',
            icon: const AppIcon(AppIcons.arrowBack),
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                context.go('/profile');
              }
            },
          ),
          actions: [
            IconButton(
              tooltip: 'Notification settings',
              onPressed: () => context.push('/settings/notifications'),
              icon: const AppIcon(AppIcons.settingsOutlined),
            ),
          ],
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            refresh();
            try {
              await ref.read(notificationsProvider.future);
            } catch (_) {
              if (context.mounted) {
                showPrimaryToast(
                  context,
                  'Notifications could not be loaded. Please try again.',
                );
              }
            }
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              if (items.asData?.value.any((item) => !item.isRead) == true)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: markingAll ? null : readAll,
                    icon: const AppIcon(
                      AppIcons.checkRounded,
                      size: AppSizes.inputIcon,
                    ),
                    label: Text(markingAll ? 'Marking…' : 'Read all'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppNotifications.text,
                    ),
                  ),
                ),
              ...items.when(
                loading: () => const [
                  Center(child: CircularProgressIndicator()),
                ],
                error: (_, _) => [
                  const Text(
                    'Notifications are unavailable.',
                    style: TextStyle(color: AppNotifications.text),
                  ),
                  TextButton.icon(
                    onPressed: refresh,
                    icon: const AppIcon(AppIcons.refreshRounded),
                    label: const Text('Try again'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppNotifications.text,
                    ),
                  ),
                ],
                data: (values) => values.isEmpty
                    ? const [
                        Padding(
                          padding: EdgeInsets.all(AppSpacing.lg),
                          child: Text(
                            'No notifications yet.',
                            style: TextStyle(color: AppNotifications.muted),
                          ),
                        ),
                      ]
                    : values
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.xs,
                              ),
                              child: NotificationTile(
                                notification: item,
                                onTap: () => open(item),
                                onMarkRead: item.isRead
                                    ? null
                                    : () => mark(item),
                              ),
                            ),
                          )
                          .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
