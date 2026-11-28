import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/feedback/primary_toast.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../../core/widgets/navigation/app_top_bar.dart';
import '../../../../core/widgets/navigation/profile_avatar_button.dart';
import '../../domain/community_models.dart';
import '../community_providers.dart';

class ChapterReadersScreen extends ConsumerStatefulWidget {
  const ChapterReadersScreen({
    required this.storyId,
    required this.chapterId,
    super.key,
  });
  final String storyId, chapterId;
  @override
  ConsumerState<ChapterReadersScreen> createState() =>
      _ChapterReadersScreenState();
}

class _ChapterReadersScreenState extends ConsumerState<ChapterReadersScreen> {
  ReaderPresenceSnapshot? snapshot;
  bool loading = true;
  final busy = <String>{};
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final data = await ref
          .read(communityRepositoryProvider)
          .readerPresence(widget.storyId, widget.chapterId);
      if (mounted) {
        setState(() {
          snapshot = data;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => loading = false);
        showPrimaryToast(
          context,
          'Readers could not be loaded. Please try again.',
        );
      }
    }
  }

  Future<void> act(ReaderPresenceMember reader, String action) async {
    if (!busy.add(reader.id)) return;
    setState(() {});
    try {
      final repo = ref.read(communityRepositoryProvider);
      String? route;
      if (action == 'follow') {
        await repo.follow(reader.creatorProfileId);
        await load();
      } else if (action == 'message') {
        final value = await repo.startConversation(reader.id);
        route = '/messages/${value.id}';
      } else {
        final value = await repo.startCall(reader.id, action);
        route = '/calls/${value.id}';
      }
      if (mounted && route != null) context.push(route);
    } catch (_) {
      if (mounted) {
        final operation = switch (action) {
          'voice' => 'start a voice call',
          'video' => 'start a video call',
          'message' => 'open this conversation',
          _ => 'update this follow',
        };
        showPrimaryToast(context, 'Could not $operation. Please try again.');
      }
    } finally {
      busy.remove(reader.id);
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const AppTopBar(title: 'Chapter readers'),
    body: RefreshIndicator(
      onRefresh: load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (loading)
            const Center(child: CircularProgressIndicator())
          else if (snapshot == null)
            TextButton.icon(
              onPressed: load,
              icon: const AppIcon(AppIcons.refreshRounded),
              label: const Text('Try again'),
            )
          else if (snapshot!.readers.isEmpty)
            const Text('No other active readers on this chapter right now.')
          else
            for (final reader in snapshot!.readers)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ProfileAvatarButton(
                            avatarUrl: reader.avatarUrl ?? '',
                            displayName: reader.displayName.isEmpty
                                ? reader.username
                                : reader.displayName,
                            onPressed: () => context.push(
                              '/creators/${reader.creatorProfileId}',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Expanded(
                            child: Text(
                              reader.displayName.isEmpty
                                  ? reader.username
                                  : reader.displayName,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        reader.canMessage
                            ? 'You follow each other'
                            : reader.isFollowing
                            ? 'Waiting for follow back'
                            : 'Reading with you',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Wrap(
                        children: [
                          if (!reader.isFollowing)
                            TextButton.icon(
                              onPressed: busy.contains(reader.id)
                                  ? null
                                  : () => act(reader, 'follow'),
                              icon: const AppIcon(
                                AppIcons.personAddAlt1Outlined,
                                size: AppSizes.inputIcon,
                              ),
                              label: Text(
                                reader.followsYou ? 'Follow back' : 'Follow',
                              ),
                            ),
                          if (reader.canMessage) ...[
                            TextButton.icon(
                              onPressed: busy.contains(reader.id)
                                  ? null
                                  : () => act(reader, 'message'),
                              icon: const AppIcon(
                                AppIcons.mailOutline,
                                size: AppSizes.inputIcon,
                              ),
                              label: const Text('Message'),
                            ),
                            TextButton.icon(
                              onPressed: busy.contains(reader.id)
                                  ? null
                                  : () => act(reader, 'voice'),
                              icon: const AppIcon(
                                AppIcons.callOutlined,
                                size: AppSizes.inputIcon,
                              ),
                              label: const Text('Voice call'),
                            ),
                            TextButton.icon(
                              onPressed: busy.contains(reader.id)
                                  ? null
                                  : () => act(reader, 'video'),
                              icon: const AppIcon(
                                AppIcons.videocamOutlined,
                                size: AppSizes.inputIcon,
                              ),
                              label: const Text('Video call'),
                            ),
                          ],
                        ],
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
