import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/theme/app_theme.dart';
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
    final repository = ref.read(communityRepositoryProvider);
    reaction.liked
        ? await repository.unlikeStory(widget.storyId)
        : await repository.likeStory(widget.storyId);
    ref.invalidate(storyReactionProvider(widget.storyId));
  }

  Future<void> comment() async {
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
    final repository = ref.read(communityRepositoryProvider);
    profile.isFollowing
        ? await repository.unfollow(profile.id)
        : await repository.follow(profile.id);
    ref.invalidate(creatorProfileProvider(profile.id));
  }

  Future<void> messageAuthor() async {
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

  @override
  Widget build(BuildContext context) {
    final reaction = ref.watch(storyReactionProvider(widget.storyId));
    final comments = ref.watch(storyCommentsProvider(widget.storyId));
    final viewerId = ref.watch(authControllerProvider).user?.id;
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
            reaction.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const Text('Likes are unavailable.'),
              data: (value) => TextButton.icon(
                onPressed: () => toggleLike(value),
                icon: Icon(
                  value.liked ? Icons.favorite : Icons.favorite_border,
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
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                  label: Text(profile.isFollowing ? 'Following' : 'Follow'),
                ),
              ),
            TextButton.icon(
              onPressed: commentFocus.requestFocus,
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Comment'),
            ),
            if (!isOwnStory && widget.ownerUserId != null)
              TextButton.icon(
                onPressed: messageAuthor,
                icon: const Icon(Icons.mail_outline),
                label: const Text('Message'),
              ),
            TextButton.icon(
              onPressed: shareStory,
              icon: const Icon(Icons.share_outlined),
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
              icon: const Icon(Icons.send_outlined),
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
    heartbeat();
    timer = Timer.periodic(const Duration(seconds: 25), (_) => heartbeat());
  }

  @override
  void didUpdateWidget(covariant ChapterReaderPresence oldWidget) {
    super.didUpdateWidget(oldWidget);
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
                                      icon: const Icon(Icons.call_outlined),
                                    ),
                                    IconButton(
                                      tooltip: 'Video call',
                                      onPressed: () {
                                        Navigator.pop(context);
                                        startCall(reader, 'video');
                                      },
                                      icon: const Icon(Icons.videocam_outlined),
                                    ),
                                    IconButton(
                                      tooltip: 'Message',
                                      onPressed: () {
                                        Navigator.pop(context);
                                        message(reader);
                                      },
                                      icon: const Icon(Icons.mail_outline),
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
    if (error != null) return Text(error!);
    final count = snapshot?.activeCount ?? 0;
    return ActionChip(
      avatar: loading
          ? const SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.people_outline, size: 18),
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
                          trailing: const Icon(Icons.chevron_right),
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

  @override
  void dispose() {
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

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Conversation')),
    body: CinematicBackground(
      child: Column(
        children: [
          Expanded(
            child: ref
                .watch(messagesProvider(widget.conversationId))
                .when(
                  loading: () => const AppLoadingIndicator(),
                  error: (_, _) => const AppErrorState(
                    message: 'This conversation could not be loaded.',
                  ),
                  data: (items) => ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[items.length - index - 1];
                      return Card(
                        child: ListTile(
                          title: Text(item.sender.displayName),
                          subtitle: Text(item.content),
                        ),
                      );
                    },
                  ),
                ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: composer,
                      maxLines: 4,
                      minLines: 1,
                      decoration: const InputDecoration(
                        hintText: 'Write a message…',
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Send message',
                    onPressed: sending ? null : send,
                    icon: const Icon(Icons.send_outlined),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
