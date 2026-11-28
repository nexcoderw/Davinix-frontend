import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/auth/auth_gate.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/widgets/feedback/primary_toast.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../writing/domain/text_story.dart';
import '../community_providers.dart';
import 'chapter_invite_sheet.dart';
import 'story_comments_sheet.dart';

typedef StoryShareHandler = Future<void> Function(ShareParams params);
final storyShareHandlerProvider = Provider<StoryShareHandler>(
  (ref) => (params) async {
    await SharePlus.instance.share(params);
  },
);

class StoryActionBar extends ConsumerStatefulWidget {
  const StoryActionBar({
    required this.story,
    this.chapter,
    this.compact = false,
    super.key,
  });
  final TextStory story;
  final TextChapter? chapter;
  final bool compact;
  static double compactHeight(double width) =>
      AppSizes.minTouchTarget * (width >= AppSizes.minTouchTarget * 4 ? 1 : 2);
  @override
  ConsumerState<StoryActionBar> createState() => _StoryActionBarState();
}

class _StoryActionBarState extends ConsumerState<StoryActionBar> {
  bool liking = false;
  bool sharing = false;

  Future<void> like() async {
    if (liking) return;
    if (!await requireAuthentication(context, ref, action: 'like stories')) {
      return;
    }
    if (!mounted) return;
    final reaction = ref.read(storyReactionProvider(widget.story.id));
    if (reaction.isLoading) return;
    if (reaction.hasError || !reaction.hasValue) {
      ref.invalidate(storyReactionProvider(widget.story.id));
      return;
    }
    setState(() => liking = true);
    try {
      final repo = ref.read(communityRepositoryProvider);
      if (reaction.requireValue.liked) {
        await repo.unlikeStory(widget.story.id);
      } else {
        await repo.likeStory(widget.story.id);
      }
      if (mounted) ref.invalidate(storyReactionProvider(widget.story.id));
    } catch (_) {
      if (mounted) {
        showPrimaryToast(
          context,
          'Could not update your like. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => liking = false);
    }
  }

  Future<void> share(BuildContext buttonContext) async {
    if (sharing) return;
    setState(() => sharing = true);
    try {
      final box = buttonContext.findRenderObject() as RenderBox?;
      await ref.read(storyShareHandlerProvider)(
        ShareParams(
          title: widget.story.title,
          text:
              '${widget.story.title}\n${AppConfig.webBaseUrl}/stories/${widget.story.id}/read',
          sharePositionOrigin: box == null
              ? null
              : box.localToGlobal(Offset.zero) & box.size,
        ),
      );
    } catch (_) {
      if (mounted) {
        showPrimaryToast(context, 'Sharing is unavailable. Please try again.');
      }
    } finally {
      if (mounted) setState(() => sharing = false);
    }
  }

  Future<void> invite() async {
    final chapter = widget.chapter ?? widget.story.chapters.firstOrNull;
    if (chapter == null) return;
    if (!await requireAuthentication(context, ref, action: 'invite friends')) {
      return;
    }
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => ChapterInviteSheet(
        storyId: widget.story.id,
        chapterId: chapter.id,
        chapterTitle: chapter.title,
      ),
    );
  }

  Future<void> comments() async {
    if (!await requireAuthentication(
      context,
      ref,
      action: 'comment on stories',
    )) {
      return;
    }
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => StoryCommentsSheet(storyId: widget.story.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authControllerProvider).user != null;
    final reaction = signedIn
        ? ref.watch(storyReactionProvider(widget.story.id))
        : null;
    final value = reaction?.asData?.value;
    final likeLabel = value == null
        ? 'Like'
        : '${value.count} ${value.count == 1 ? 'like' : 'likes'}';
    final icons = [
      value?.liked == true ? AppIcons.favorite : AppIcons.favoriteBorder,
      AppIcons.chatBubbleOutline,
      AppIcons.shareOutlined,
      AppIcons.peopleOutline,
    ];
    final labels = [likeLabel, 'Comment', 'Share', 'Invite'];
    final tips = [
      reaction?.hasError == true
          ? 'Retry likes'
          : value == null
          ? 'Like story'
          : '$likeLabel · ${value.liked ? 'Unlike' : 'Like'} story',
      'Comment on story',
      'Share story',
      'Invite a friend',
    ];
    final callbacks = <VoidCallback?>[
      liking || reaction?.isLoading == true ? null : like,
      comments,
      sharing ? null : () {},
      widget.chapter == null && widget.story.chapters.isEmpty ? null : invite,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= AppSizes.minTouchTarget * 4
            ? 4
            : 2;
        return Wrap(
          children: List.generate(
            4,
            (index) => Builder(
              key: ValueKey('story-action-${widget.story.id}-$index'),
              builder: (buttonContext) {
                final callback = index == 2 && !sharing
                    ? () => share(buttonContext)
                    : callbacks[index];
                final icon = AppIcon(
                  icons[index],
                  size: AppSizes.inputIcon,
                  color: value?.liked == true && index == 0
                      ? AppColors.primary
                      : null,
                );
                if (widget.compact) {
                  return SizedBox(
                    width: constraints.maxWidth / columns,
                    height: AppSizes.minTouchTarget,
                    child: IconButton(
                      tooltip: tips[index],
                      onPressed: callback,
                      icon: index == 0 && value != null
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                icon,
                                const SizedBox(width: AppSpacing.xxs),
                                Flexible(
                                  child: Text(
                                    '${value.count}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelSmall,
                                  ),
                                ),
                              ],
                            )
                          : icon,
                    ),
                  );
                }
                return Tooltip(
                  message: tips[index],
                  child: TextButton.icon(
                    onPressed: callback,
                    icon: icon,
                    label: Text(
                      labels[index],
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(
                        AppSizes.minTouchTarget,
                        AppSizes.minTouchTarget,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
