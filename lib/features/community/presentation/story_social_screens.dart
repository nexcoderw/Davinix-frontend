import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/config/app_config.dart';
import '../../../core/widgets/app_components.dart';
import '../../authentication/presentation/providers/auth_providers.dart';
import '../domain/community_models.dart';
import 'community_providers.dart';

class StoryEngagement extends ConsumerStatefulWidget {
  const StoryEngagement({
    required this.storyId,
    required this.storyTitle,
    required this.ownerProfileId,
    required this.ownerUserId,
    super.key,
  });

  final String storyId;
  final String storyTitle;
  final String? ownerProfileId;
  final String? ownerUserId;

  @override
  ConsumerState<StoryEngagement> createState() => _StoryEngagementState();
}

class _StoryEngagementState extends ConsumerState<StoryEngagement> {
  final composer = TextEditingController();
  final commentFocus = FocusNode();
  bool sending = false;

  @override
  void dispose() {
    composer.dispose();
    commentFocus.dispose();
    super.dispose();
  }

  Future<void> toggleLike(StoryReaction reaction) async {
    if (!await requireAuthentication(context, ref, action: 'like stories')) {
      return;
    }
    final repository = ref.read(communityRepositoryProvider);
    reaction.liked
        ? await repository.unlikeStory(widget.storyId)
        : await repository.likeStory(widget.storyId);
    ref.invalidate(storyReactionProvider(widget.storyId));
  }

  Future<void> comment() async {
    if (!await requireAuthentication(context, ref, action: 'post comments')) {
      return;
    }
    final content = composer.text.trim();
    if (content.isEmpty || sending) return;
    setState(() => sending = true);
    try {
      await ref
          .read(communityRepositoryProvider)
          .addStoryComment(widget.storyId, content);
      composer.clear();
      ref.invalidate(storyCommentsProvider(widget.storyId));
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  Future<void> toggleFollow(CreatorProfile profile) async {
    if (!await requireAuthentication(context, ref, action: 'follow readers')) {
      return;
    }
    final repository = ref.read(communityRepositoryProvider);
    profile.isFollowing
        ? await repository.unfollow(profile.id)
        : await repository.follow(profile.id);
    ref.invalidate(creatorProfileProvider(profile.id));
  }

  Future<void> messageAuthor() async {
    if (!await requireAuthentication(context, ref, action: 'send messages')) {
      return;
    }
    final ownerId = widget.ownerUserId;
    if (ownerId == null) return;
    final conversation = await ref
        .read(communityRepositoryProvider)
        .startConversation(ownerId);
    if (mounted) context.push('/messages/${conversation.id}');
  }

  Future<void> shareStory() async {
    await SharePlus.instance.share(
      ShareParams(
        title: widget.storyTitle,
        text:
            '${widget.storyTitle}\n${AppConfig.webBaseUrl}/stories/${widget.storyId}/read',
      ),
    );
  }

  Future<void> focusComment() async {
    if (await requireAuthentication(context, ref, action: 'write comments')) {
      commentFocus.requestFocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    final comments = ref.watch(storyCommentsProvider(widget.storyId));
    final viewerId = ref.watch(authControllerProvider).user?.id;
    final authenticated = viewerId != null;
    final reaction = authenticated
        ? ref.watch(storyReactionProvider(widget.storyId))
        : null;
    final isOwnStory = viewerId != null && viewerId == widget.ownerUserId;
    final author = widget.ownerProfileId == null
        ? null
        : ref.watch(creatorProfileProvider(widget.ownerProfileId!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Divider(color: AppColors.surfaceElevated),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            if (!authenticated)
              TextButton.icon(
                onPressed: () =>
                    requireAuthentication(context, ref, action: 'like stories'),
                icon: const AppIcon(AppIcons.favoriteBorder),
                label: const Text('Like'),
              )
            else
              reaction!.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const Text('Likes are unavailable.'),
                data: (value) => TextButton.icon(
                  onPressed: () => toggleLike(value),
                  icon: AppIcon(
                    value.liked ? AppIcons.favorite : AppIcons.favoriteBorder,
                  ),
                  label: Text(
                    '${value.count} ${value.count == 1 ? 'like' : 'likes'}',
                  ),
                ),
              ),
            if (!isOwnStory && author != null)
              author.when(
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
                data: (profile) => TextButton.icon(
                  onPressed: () => toggleFollow(profile),
                  icon: const AppIcon(AppIcons.personAddAlt1Outlined),
                  label: Text(profile.isFollowing ? 'Following' : 'Follow'),
                ),
              ),
            TextButton.icon(
              onPressed: focusComment,
              icon: const AppIcon(AppIcons.chatBubbleOutline),
              label: const Text('Comment'),
            ),
            if (!isOwnStory && widget.ownerUserId != null)
              TextButton.icon(
                onPressed: messageAuthor,
                icon: const AppIcon(AppIcons.mailOutline),
                label: const Text('Message'),
              ),
            TextButton.icon(
              onPressed: shareStory,
              icon: const AppIcon(AppIcons.shareOutlined),
              label: const Text('Share'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Conversation', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: composer,
                focusNode: commentFocus,
                readOnly: !authenticated,
                onTap: authenticated ? null : focusComment,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Add a thoughtful comment…',
                ),
              ),
            ),
            IconButton(
              tooltip: 'Post comment',
              onPressed: sending ? null : comment,
              icon: const AppIcon(AppIcons.sendOutlined),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        comments.when(
          loading: () => const AppLoadingIndicator(label: 'Loading comments'),
          error: (_, _) => const Text('Comments are temporarily unavailable.'),
          data: (items) => items.isEmpty
              ? const AppEmptyState(
                  title: 'Start the conversation',
                  message: 'Be the first reader to comment on this story.',
                )
              : Column(
                  children: items
                      .map(
                        (item) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            child: Text(
                              item.author.displayName.isEmpty
                                  ? '?'
                                  : item.author.displayName[0].toUpperCase(),
                            ),
                          ),
                          title: Text(item.author.displayName),
                          subtitle: Text(item.content),
                        ),
                      )
                      .toList(),
                ),
        ),
      ],
    );
  }
}

class ChapterReaderPresence extends ConsumerStatefulWidget {
  const ChapterReaderPresence({
    required this.storyId,
    required this.chapterId,
    super.key,
  });

  final String storyId;
  final String chapterId;

  @override
  ConsumerState<ChapterReaderPresence> createState() =>
      _ChapterReaderPresenceState();
}

class _ChapterReaderPresenceState extends ConsumerState<ChapterReaderPresence> {
  Timer? timer;
  ReaderPresenceSnapshot? snapshot;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    if (ref.read(authControllerProvider).user == null) return;
    heartbeat();
    timer = Timer.periodic(const Duration(seconds: 25), (_) => heartbeat());
  }

  @override
  void didUpdateWidget(covariant ChapterReaderPresence oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (ref.read(authControllerProvider).user == null) return;
    if (oldWidget.chapterId != widget.chapterId) {
      setState(() {
        loading = true;
        snapshot = null;
      });
      heartbeat();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> heartbeat() async {
    try {
      final value = await ref
          .read(communityRepositoryProvider)
          .readerPresence(widget.storyId, widget.chapterId);
      if (mounted) {
        setState(() {
          snapshot = value;
          loading = false;
          error = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'Readers unavailable';
        });
      }
    }
  }

  Future<void> follow(ReaderPresenceMember reader) async {
    await ref.read(communityRepositoryProvider).follow(reader.creatorProfileId);
    await heartbeat();
  }

  Future<void> message(ReaderPresenceMember reader) async {
    final conversation = await ref
        .read(communityRepositoryProvider)
        .startConversation(reader.id);
    if (mounted) context.push('/messages/${conversation.id}');
  }

  Future<void> startCall(ReaderPresenceMember reader, String mode) async {
    try {
      final call = await ref
          .read(communityRepositoryProvider)
          .startCall(reader.id, mode);
      if (mounted) context.push('/calls/${call.id}');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('The call could not be started.')),
        );
      }
    }
  }

  void showReaders() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (context) {
        final readers = snapshot?.readers ?? const <ReaderPresenceMember>[];
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Reading this chapter',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text('Visible only while this chapter is open.'),
                const SizedBox(height: AppSpacing.md),
                if (readers.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Text('You are the only reader here right now.'),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: readers.length,
                      separatorBuilder: (_, _) => const Divider(),
                      itemBuilder: (context, index) {
                        final reader = readers[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundImage: reader.avatarUrl == null
                                ? null
                                : NetworkImage(reader.avatarUrl!),
                            child: reader.avatarUrl == null
                                ? Text(
                                    (reader.displayName.isEmpty
                                            ? reader.username
                                            : reader.displayName)[0]
                                        .toUpperCase(),
                                  )
                                : null,
                          ),
                          title: Text(
                            reader.displayName.isEmpty
                                ? reader.username
                                : reader.displayName,
                          ),
                          subtitle: Text(
                            reader.canMessage
                                ? 'You follow each other'
                                : reader.followsYou
                                ? 'Follows you'
                                : reader.isFollowing
                                ? 'Waiting for follow back'
                                : 'Reading with you',
                          ),
                          trailing: reader.canMessage
                              ? Wrap(
                                  children: [
                                    IconButton(
                                      tooltip: 'Voice call',
                                      onPressed: () {
                                        Navigator.pop(context);
                                        startCall(reader, 'voice');
                                      },
                                      icon: const AppIcon(
                                        AppIcons.callOutlined,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Video call',
                                      onPressed: () {
                                        Navigator.pop(context);
                                        startCall(reader, 'video');
                                      },
                                      icon: const AppIcon(
                                        AppIcons.videocamOutlined,
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Message',
                                      onPressed: () {
                                        Navigator.pop(context);
                                        message(reader);
                                      },
                                      icon: const AppIcon(AppIcons.mailOutline),
                                    ),
                                  ],
                                )
                              : reader.isFollowing
                              ? const Text('Following')
                              : TextButton(
                                  onPressed: () {
                                    Navigator.pop(context);
                                    follow(reader);
                                  },
                                  child: Text(
                                    reader.followsYou
                                        ? 'Follow back'
                                        : 'Follow',
                                  ),
                                ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (ref.watch(authControllerProvider).user == null) {
      return ActionChip(
        avatar: const AppIcon(AppIcons.peopleOutline, size: 18),
        label: const Text('Meet readers'),
        onPressed: () => requireAuthentication(
          context,
          ref,
          action: 'meet readers on this chapter',
        ),
      );
    }
    if (error != null) return Text(error!);
    final count = snapshot?.activeCount ?? 0;
    return ActionChip(
      avatar: loading
          ? const SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const AppIcon(AppIcons.peopleOutline, size: 18),
      label: Text(
        loading
            ? 'Checking readers…'
            : count <= 1
            ? 'Only you here'
            : '$count reading here',
      ),
      onPressed: loading ? null : showReaders,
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('You must follow each other before calling.'),
          ),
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
