import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/widgets/app_components.dart';
import '../../../core/widgets/feedback/primary_toast.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../domain/community_models.dart';
import 'community_providers.dart';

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
                  Text(
                    'Messages',
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Talk directly with writers and readers you meet on DANIVIX.',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (items.isEmpty)
                    const AppEmptyState(
                      title: 'No conversations yet',
                      message:
                          'Open a member profile to send your first message.',
                    )
                  else
                    ...items.map(
                      (item) => Card(
                        child: ListTile(
                          title: Text(item.otherMember.displayName),
                          subtitle: Text(
                            item.lastMessage?.content ??
                                'Start the conversation',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const AppIcon(AppIcons.chevronRight),
                          onTap: () => context.push('/messages/${item.id}'),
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

class _ConversationScreenState extends ConsumerState<ConversationScreen> {
  final composer = TextEditingController();
  bool sending = false;
  Timer? refreshTimer;

  @override
  void initState() {
    super.initState();
    refreshTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      ref.invalidate(messagesProvider(widget.conversationId));
    });
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Row(
          children: [
            _MessageAvatar(author: member),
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
      body: Column(
        children: [
          const Divider(height: 1, color: AppColors.surfaceElevated),
          Expanded(
            child: ref
                .watch(messagesProvider(widget.conversationId))
                .when(
                  loading: () =>
                      const AppLoadingIndicator(label: 'Loading conversation'),
                  error: (_, _) => AppErrorState(
                    message: 'This conversation could not be loaded.',
                    onRetry: () =>
                        ref.invalidate(messagesProvider(widget.conversationId)),
                  ),
                  data: (items) => items.isEmpty
                      ? const AppEmptyState(
                          title: 'Start the conversation',
                          message: 'Send a message when you are ready.',
                        )
                      : ListView.builder(
                          reverse: true,
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.md,
                            AppSpacing.xl,
                            AppSpacing.md,
                            AppSpacing.md,
                          ),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[items.length - index - 1];
                            return _MessageBubble(
                              message: item,
                              own: item.sender.id == viewerId,
                            );
                          },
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
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(
                  top: BorderSide(color: AppColors.surfaceElevated),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: composer,
                      maxLines: 5,
                      minLines: 1,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: 'Write a message…',
                        fillColor: AppColors.surface,
                        suffixIcon: composer.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear message',
                                onPressed: composer.clear,
                                icon: const AppIcon(AppIcons.close, size: 18),
                              ),
                      ),
                      onSubmitted: (_) => send(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    tooltip: 'Send message',
                    onPressed: sending ? null : send,
                    icon: sending
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const AppIcon(AppIcons.arrowUpward),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message, required this.own});
  final DirectMessage message;
  final bool own;

  @override
  Widget build(BuildContext context) {
    final time = TimeOfDay.fromDateTime(
      message.createdAt.toLocal(),
    ).format(context);
    return Align(
      alignment: own ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .78,
        ),
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: own ? AppColors.primaryDark : AppColors.surface,
          border: Border.all(
            color: own ? AppColors.primary : AppColors.surfaceElevated,
          ),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(AppRadii.lg),
            topRight: const Radius.circular(AppRadii.lg),
            bottomLeft: Radius.circular(own ? AppRadii.lg : AppRadii.xs),
            bottomRight: Radius.circular(own ? AppRadii.xs : AppRadii.lg),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!own)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
                child: Text(
                  message.sender.displayName.isEmpty
                      ? message.sender.username
                      : message.sender.displayName,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: AppColors.lavender,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            Text(
              message.content,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: own ? AppColors.onArtwork : AppColors.text,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                time,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: own ? AppColors.onArtwork : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageAvatar extends StatelessWidget {
  const _MessageAvatar({required this.author});
  final CommunityAuthor? author;

  @override
  Widget build(BuildContext context) {
    final name = author == null
        ? '?'
        : author!.displayName.isEmpty
        ? author!.username
        : author!.displayName;
    return CircleAvatar(
      radius: 20,
      backgroundColor: AppColors.surfaceElevated,
      backgroundImage: author?.avatarUrl == null
          ? null
          : NetworkImage(author!.avatarUrl!),
      child: author?.avatarUrl == null
          ? Text(name.characters.first.toUpperCase())
          : null,
    );
  }
}
