import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/auth/auth_gate.dart';
import '../../../../core/widgets/controls/app_text_field.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../community_providers.dart';

class StoryCommentsSheet extends ConsumerStatefulWidget {
  const StoryCommentsSheet({
    required this.storyId,
    this.chapterTitle,
    super.key,
  });
  final String storyId;
  final String? chapterTitle;
  @override
  ConsumerState<StoryCommentsSheet> createState() => _StoryCommentsSheetState();
}

class _StoryCommentsSheetState extends ConsumerState<StoryCommentsSheet> {
  final composer = TextEditingController();
  bool sending = false;
  String? error;
  @override
  void dispose() {
    composer.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (sending) return;
    if (!await requireAuthentication(
      context,
      ref,
      action: 'comment on stories',
    )) {
      return;
    }
    if (!mounted || composer.text.trim().isEmpty) return;
    final text = composer.text.trim();
    if (text.length > 2000) {
      setState(() => error = 'Keep your comment within 2,000 characters.');
      return;
    }
    setState(() {
      sending = true;
      error = null;
    });
    try {
      await ref
          .read(communityRepositoryProvider)
          .addStoryComment(widget.storyId, text);
      if (!mounted) return;
      composer.clear();
      ref.invalidate(storyCommentsProvider(widget.storyId));
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Your comment could not be posted. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final signedIn = ref.watch(authControllerProvider).user != null;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Story discussion',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (widget.chapterTitle != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'Opened from “${widget.chapterTitle}”. Comments are shared across the whole story.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: composer,
                      label: signedIn
                          ? 'Write a comment'
                          : 'Sign in to comment',
                      icon: AppIcons.chatBubbleOutline,
                      minLines: 1,
                      maxLines: 4,
                      enabled: !sending,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Post comment',
                    onPressed: sending ? null : submit,
                    icon: sending
                        ? const SizedBox.square(
                            dimension: AppSizes.inputIcon,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const AppIcon(
                            AppIcons.sendOutlined,
                            size: AppSizes.inputIcon,
                          ),
                  ),
                ],
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Text(
                    error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              ref
                  .watch(storyCommentsProvider(widget.storyId))
                  .when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, _) => TextButton.icon(
                      onPressed: () =>
                          ref.invalidate(storyCommentsProvider(widget.storyId)),
                      icon: const AppIcon(
                        AppIcons.refreshRounded,
                        size: AppSizes.inputIcon,
                      ),
                      label: const Text('Retry loading comments'),
                    ),
                    data: (comments) => comments.isEmpty
                        ? const Text('No comments yet. Start the conversation.')
                        : Column(
                            children: comments
                                .map(
                                  (comment) => ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(comment.author.displayName),
                                    subtitle: Text(comment.content),
                                  ),
                                )
                                .toList(),
                          ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
