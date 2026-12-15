import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/widgets/app_components.dart';
import '../../../core/widgets/feedback/primary_toast.dart';
import '../../../core/widgets/layouts/responsive_layout.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../domain/community_models.dart';
import 'community_providers.dart';
import 'widgets/community_member_card.dart';
import 'widgets/conversation_components.dart';

class ChapterReaderPresence extends ConsumerStatefulWidget {
  const ChapterReaderPresence({
    required this.storyId,
    required this.chapterId,
    super.key,
  });
  final String storyId, chapterId;
  @override
  ConsumerState<ChapterReaderPresence> createState() =>
      _ChapterReaderPresenceState();
}

class _ChapterReaderPresenceState extends ConsumerState<ChapterReaderPresence> {
  Timer? timer;
  ReaderPresenceSnapshot? snapshot;
  bool loading = true;
  String? error;
  int generation = 0;
  int? pending;
  @override
  void initState() {
    super.initState();
    if (ref.read(authControllerProvider).user != null) start();
    ref.listenManual(authControllerProvider.select((state) => state.user?.id), (
      _,
      user,
    ) {
      timer?.cancel();
      generation++;
      setState(() {
        snapshot = null;
        error = null;
        loading = user != null;
      });
      if (user != null) start();
    });
  }

  void start() {
    heartbeat();
    timer?.cancel();
    timer = Timer.periodic(const Duration(seconds: 25), (_) => heartbeat());
  }

  @override
  void didUpdateWidget(covariant ChapterReaderPresence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.chapterId != widget.chapterId ||
        oldWidget.storyId != widget.storyId) {
      generation++;
      snapshot = null;
      error = null;
      loading = true;
      if (ref.read(authControllerProvider).user != null) heartbeat();
    }
  }

  @override
  void dispose() {
    generation++;
    timer?.cancel();
    super.dispose();
  }

  Future<void> heartbeat() async {
    if (pending == generation ||
        ref.read(authControllerProvider).user == null) {
      return;
    }
    final request = generation;
    pending = request;
    try {
      final value = await ref
          .read(communityRepositoryProvider)
          .readerPresence(widget.storyId, widget.chapterId);
      if (mounted && request == generation) {
        setState(() {
          snapshot = value;
          loading = false;
          error = null;
        });
      }
    } catch (_) {
      if (mounted && request == generation) {
        final firstError = error == null;
        setState(() {
          loading = false;
          error = 'Could not check chapter readers. Please try again.';
        });
        if (firstError) showPrimaryToast(context, error!);
      }
    } finally {
      if (pending == request) pending = null;
    }
  }

  void showStatus() {
    if (ref.read(authControllerProvider).user == null) {
      requireAuthentication(
        context,
        ref,
        action: 'see readers on this chapter',
      );
      return;
    }
    if (error != null) {
      showPrimaryToast(
        context,
        error!,
        actionLabel: 'Retry',
        actionIcon: AppIcons.refreshRounded,
        onAction: heartbeat,
      );
      return;
    }
    if (loading) {
      showPrimaryToast(
        context,
        'Checking who is reading this chapter.',
        variant: AppToastVariant.information,
      );
      return;
    }
    final others = (snapshot?.activeCount ?? 1) - 1;
    if (others <= 0) {
      showPrimaryToast(
        context,
        'You are the only active reader on this chapter right now.',
        variant: AppToastVariant.information,
        icon: AppIcons.menuBookRounded,
      );
    } else {
      showPrimaryToast(
        context,
        '$others ${others == 1 ? 'other reader is' : 'other readers are'} reading this chapter.',
        variant: AppToastVariant.information,
        icon: AppIcons.peopleOutline,
        actionLabel: 'View readers',
        actionIcon: AppIcons.peopleOutline,
        onAction: () {
          if (mounted) {
            context.push(
              '/stories/${widget.storyId}/chapters/${widget.chapterId}/readers',
            );
          }
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authControllerProvider).user != null;
    final known = signedIn && !loading && error == null;
    final count = snapshot?.activeCount ?? 1;
    final otherReaders = known ? (count - 1).clamp(0, 1 << 31) : 0;
    final color = !known
        ? AppColors.disabled
        : otherReaders > 0
        ? AppPresence.online
        : AppPresence.alone;
    final label = !signedIn
        ? 'Meet readers'
        : error != null
        ? 'Readers unavailable'
        : loading
        ? 'Checking readers…'
        : otherReaders == 0
        ? 'You’re the only reader here'
        : count == 2
        ? 'Reading together'
        : '$count readers on this chapter';
    return ActionChip(
      avatar: SizedBox.square(
        dimension: AppSizes.inputIcon,
        child: Center(
          child: Semantics(
            label: !known
                ? 'Reader status unknown'
                : otherReaders > 0
                ? 'Other readers online'
                : 'No other active readers',
            child: Container(
              key: const ValueKey('chapter-presence-dot'),
              width: AppPresence.dotSize,
              height: AppPresence.dotSize,
              decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            ),
          ),
        ),
      ),
      label: Text(label, style: const TextStyle(fontFamily: 'Outfit')),
      onPressed: showStatus,
    );
  }
}

class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => CinematicBackground(
    child: SafeArea(
      child: ref
          .watch(conversationsProvider)
          .when(
            loading: () => const AppLoadingIndicator(label: 'Loading messages'),
            error: (_, _) => AppErrorState(
              message: 'Your conversations could not be loaded.',
              onRetry: () => ref.invalidate(conversationsProvider),
            ),
            data: (items) => RefreshIndicator(
              onRefresh: () => ref.refresh(conversationsProvider.future),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 840),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Messages',
                            style: Theme.of(context).textTheme.displaySmall,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Private conversations with readers and writers.',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: context.appColors.secondaryText,
                                ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          if (items.isEmpty)
                            const AppEmptyState(
                              title: 'No conversations yet',
                              message:
                                  'Open a member profile to send your first message.',
                            )
                          else
                            for (final (index, item) in items.indexed) ...[
                              if (index > 0)
                                const SizedBox(height: AppSpacing.xs),
                              ConversationCard(conversation: item),
                            ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    ),
  );
}

class ConversationScreen extends ConsumerStatefulWidget {
  const ConversationScreen({required this.conversationId, super.key});
  final String conversationId;

  @override
  ConsumerState<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends ConsumerState<ConversationScreen>
    with WidgetsBindingObserver {
  final composer = TextEditingController();
  bool sending = false;
  Timer? refreshTimer;
  bool refreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    startPolling();
  }

  void startPolling() {
    refreshTimer?.cancel();
    refreshTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => refreshMessages(),
    );
  }

  Future<void> refreshMessages() async {
    if (refreshing || !mounted) return;
    refreshing = true;
    try {
      final refresh = ref.refresh(
        messagesProvider(widget.conversationId).future,
      );
      await refresh;
    } catch (_) {
      // The visible error state and the next poll provide recovery.
    } finally {
      refreshing = false;
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      startPolling();
      refreshMessages();
    } else {
      refreshTimer?.cancel();
    }
  }

  @override
  void didUpdateWidget(covariant ConversationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.conversationId != widget.conversationId) {
      startPolling();
      refreshMessages();
    }
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    composer.dispose();
    super.dispose();
  }

  Future<void> send() async {
    final content = composer.text.trim();
    if (content.isEmpty || sending) return;
    setState(() => sending = true);
    try {
      await ref
          .read(communityRepositoryProvider)
          .sendMessage(widget.conversationId, content);
      composer.clear();
      ref.invalidate(messagesProvider(widget.conversationId));
      ref.invalidate(conversationsProvider);
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          message: 'Message could not be sent. Your draft was kept.',
          variant: AppToastVariant.error,
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> startCall(DirectConversation conversation, String mode) async {
    try {
      final call = await ref
          .read(communityRepositoryProvider)
          .startCall(conversation.otherMember.id, mode);
      if (mounted) context.push('/calls/${call.id}');
    } catch (_) {
      if (mounted) {
        showAppToast(
          context,
          message: 'You must follow each other before calling.',
          variant: AppToastVariant.warning,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewerId = ref.watch(authControllerProvider).user?.id;
    final conversation = ref
        .watch(conversationsProvider)
        .maybeWhen(
          data: (items) {
            for (final item in items) {
              if (item.id == widget.conversationId) return item;
            }
            return null;
          },
          orElse: () => null,
        );
    final member = conversation?.otherMember;
    final memberName = member == null
        ? 'Conversation'
        : member.displayName.isEmpty
        ? member.username
        : member.displayName;
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Row(
          children: [
            CommunityAvatar(
              name: memberName,
              avatarUrl: member?.avatarUrl,
              size: 40,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    memberName,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    'Private conversation',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (conversation != null) ...[
            IconButton(
              tooltip: 'Voice call',
              onPressed: () => startCall(conversation, 'voice'),
              icon: const AppIcon(AppIcons.callOutlined),
            ),
            IconButton(
              tooltip: 'Video call',
              onPressed: () => startCall(conversation, 'video'),
              icon: const AppIcon(AppIcons.videocamOutlined),
            ),
          ],
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppResponsive.accountMaxWidth,
          ),
          child: Column(
            children: [
              Divider(height: 1, color: context.appColors.border),
              Expanded(
                child: ref
                    .watch(messagesProvider(widget.conversationId))
                    .when(
                      loading: () => const AppLoadingIndicator(
                        label: 'Loading conversation',
                      ),
                      error: (_, _) => AppErrorState(
                        message: 'This conversation could not be loaded.',
                        onRetry: () => ref.invalidate(
                          messagesProvider(widget.conversationId),
                        ),
                      ),
                      data: (items) => items.isEmpty
                          ? const AppEmptyState(
                              title: 'Start the conversation',
                              message: 'Send a message when you are ready.',
                            )
                          : ListView(
                              key: const PageStorageKey('conversation-scroll'),
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.md,
                                AppSpacing.xl,
                                AppSpacing.md,
                                AppSpacing.md,
                              ),
                              children: _messageChildren(items, viewerId),
                            ),
                    ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    AppSpacing.md,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    border: Border(
                      top: BorderSide(color: context.appColors.border),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: AppTextField(
                          controller: composer,
                          label: 'Message',
                          hint: 'Write a message…',
                          icon: AppIcons.editOutlined,
                          maxLines: 5,
                          minLines: 1,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton.filled(
                        tooltip: 'Send message',
                        onPressed: sending || composer.text.trim().isEmpty
                            ? null
                            : send,
                        icon: sending
                            ? const SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const AppIcon(AppIcons.arrowUpward),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _messageChildren(List<DirectMessage> values, String? viewerId) {
    final byId = <String, DirectMessage>{
      for (final item in values) item.id: item,
    };
    final items = byId.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    DateTime? previousDay;
    final children = <Widget>[];
    for (final item in items) {
      if (previousDay == null || !_sameDay(previousDay, item.createdAt)) {
        children.add(MessageDateSeparator(date: item.createdAt));
      }
      children.add(
        MessageBubble(
          message: item,
          own: item.sender.id == viewerId,
          showSender: item.sender.id != viewerId,
        ),
      );
      previousDay = item.createdAt;
    }
    return children;
  }

  bool _sameDay(DateTime first, DateTime second) {
    final a = first.toLocal();
    final b = second.toLocal();
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
