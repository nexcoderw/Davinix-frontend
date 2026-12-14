import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../../core/widgets/feedback/primary_toast.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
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
  bool loadingMore = false;
  bool exhausted = false;
  int page = 1;
  String? accountId;
  final marking = <String>{};
  final readOverrides = <String>{};
  final additional = <CommunityNotification>[];
  void refresh() {
    setState(() {
      page = 1;
      exhausted = false;
      additional.clear();
      readOverrides.clear();
    });
    ref.invalidate(notificationsProvider);
    ref.invalidate(unreadNotificationsProvider);
  }

  Future<bool> mark(CommunityNotification item) async {
    if (item.isRead) return true;
    if (!marking.add(item.id)) return false;
    setState(() => readOverrides.add(item.id));
    try {
      await ref.read(communityRepositoryProvider).markRead(item.id);
      if (mounted) {
        ref.invalidate(notificationsProvider);
        ref.invalidate(unreadNotificationsProvider);
      }
      return true;
    } catch (_) {
      if (mounted) {
        setState(() => readOverrides.remove(item.id));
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
    final visibleIds = _mergedItems(
      ref.read(notificationsProvider).asData?.value ?? const [],
    ).map((item) => item.id).toSet();
    setState(() {
      markingAll = true;
      readOverrides.addAll(visibleIds);
    });
    try {
      await ref.read(communityRepositoryProvider).markAllRead();
      if (mounted) {
        refresh();
        showPrimaryToast(
          context,
          'Notifications marked as read.',
          variant: AppToastVariant.success,
          icon: AppIcons.checkRounded,
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => readOverrides.removeAll(visibleIds));
        showPrimaryToast(
          context,
          'Could not mark notifications as read. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => markingAll = false);
    }
  }

  Future<void> loadMore() async {
    if (loadingMore || exhausted) return;
    setState(() => loadingMore = true);
    try {
      final next = await ref
          .read(communityRepositoryProvider)
          .notifications(page: page + 1);
      if (!mounted) return;
      setState(() {
        page++;
        additional.addAll(next);
        exhausted = next.length < 50;
      });
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          message: 'More notifications could not be loaded.',
          variant: AppToastVariant.error,
        );
      }
    } finally {
      if (mounted) setState(() => loadingMore = false);
    }
  }

  Future<void> open(CommunityNotification item) async {
    if (!await mark(item) || !mounted) return;
    final path = item.destinationPath;
    if (path.startsWith('/studio/')) {
      showPrimaryToast(
        context,
        'Open this update on the Danivix website.',
        variant: AppToastVariant.information,
      );
      return;
    }
    if (path.startsWith('/') && !path.startsWith('//')) {
      context.push(path);
    } else {
      showPrimaryToast(
        context,
        'This notification has no linked page.',
        variant: AppToastVariant.information,
      );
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
    final currentAccount = ref.watch(
      authControllerProvider.select((state) => state.user?.id),
    );
    if (accountId != currentAccount) {
      accountId = currentAccount;
      page = 1;
      exhausted = false;
      additional.clear();
      readOverrides.clear();
    }
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        foregroundColor: colors.onSurface,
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
        child: items.when(
          loading: () => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 240),
              AppLoadingIndicator(label: 'Loading notifications'),
            ],
          ),
          error: (_, _) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const SizedBox(height: 120),
              AppErrorState(
                message: 'Notifications are unavailable.',
                onRetry: refresh,
              ),
            ],
          ),
          data: (initial) {
            final values = _mergedItems(initial);
            final rows = _notificationRows(values);
            if (values.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 120),
                  AppEmptyState(
                    title: 'You are all caught up',
                    message: 'New account and community updates appear here.',
                  ),
                ],
              );
            }
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.xxl,
              ),
              itemCount: rows.length + 2,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: values.any((item) => !_isRead(item))
                        ? TextButton.icon(
                            onPressed: markingAll ? null : readAll,
                            icon: const AppIcon(
                              AppIcons.checkRounded,
                              size: AppSizes.inputIcon,
                            ),
                            label: Text(
                              markingAll ? 'Marking…' : 'Mark all as read',
                            ),
                          )
                        : const SizedBox(height: AppSpacing.xs),
                  );
                }
                if (index == rows.length + 1) {
                  if (exhausted || initial.length < 50 && page == 1) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Center(
                      child: AppButton(
                        label: 'Load more notifications',
                        leadingIcon: AppIcons.refreshRounded,
                        variant: AppButtonVariant.secondary,
                        loading: loadingMore,
                        onPressed: loadMore,
                      ),
                    ),
                  );
                }
                return rows[index - 1];
              },
            );
          },
        ),
      ),
    );
  }

  bool _isRead(CommunityNotification item) =>
      item.isRead || readOverrides.contains(item.id);

  List<CommunityNotification> _mergedItems(
    List<CommunityNotification> initial,
  ) {
    final values = <String, CommunityNotification>{};
    for (final item in [...initial, ...additional]) {
      values[item.id] = item;
    }
    return values.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<Widget> _notificationRows(List<CommunityNotification> values) {
    final rows = <Widget>[];
    String? previousGroup;
    for (final item in values) {
      final group = _dateGroup(item.createdAt);
      if (group != previousGroup) {
        rows.add(_NotificationGroupHeader(label: group));
        previousGroup = group;
      }
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.xs),
          child: NotificationTile(
            notification: item,
            readOverride: _isRead(item),
            onTap: () => open(item),
            onMarkRead: _isRead(item) ? null : () => mark(item),
          ),
        ),
      );
    }
    return rows;
  }
}

class _NotificationGroupHeader extends StatelessWidget {
  const _NotificationGroupHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      child: Text(label, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

String _dateGroup(DateTime value) {
  final local = value.toLocal();
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(local.year, local.month, local.day);
  if (day == today) return 'Today';
  if (day == today.subtract(const Duration(days: 1))) return 'Yesterday';
  return 'Earlier';
}
