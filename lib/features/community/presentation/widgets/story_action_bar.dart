import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/auth/auth_gate.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/widgets/feedback/primary_toast.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../writing/domain/text_story.dart';
import '../community_providers.dart';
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
    this.foregroundColor,
    this.accentColor,
    super.key,
  });
  final TextStory story;
  final TextChapter? chapter;
  final Color? foregroundColor;
  final Color? accentColor;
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
    await context.push(
      Uri(
        path: '/stories/${widget.story.id}/chapters/${chapter.id}/invite',
        queryParameters: {'title': chapter.title},
      ).toString(),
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
      builder: (_) => StoryCommentsSheet(
        storyId: widget.story.id,
        chapterTitle: widget.chapter?.title,
      ),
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
    return Wrap(
      alignment: WrapAlignment.start,
      children: List.generate(
        4,
        (index) => Builder(
          key: ValueKey('story-action-${widget.story.id}-$index'),
          builder: (buttonContext) {
            final callback = index == 2 && !sharing
                ? () => share(buttonContext)
                : callbacks[index];
            return Tooltip(
              message: tips[index],
              child: TextButton.icon(
                onPressed: callback,
                icon: AppIcon(
                  icons[index],
                  size: AppSizes.inputIcon,
                  color: value?.liked == true && index == 0
                      ? widget.accentColor ?? AppColors.primary
                      : widget.foregroundColor,
                ),
                label: Text(
                  labels[index],
                  style: Theme.of(context).textTheme.labelSmall,
                ),
                style: TextButton.styleFrom(
                  foregroundColor: widget.foregroundColor,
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
  }
}
