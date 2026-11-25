import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/auth/auth_gate.dart';
import '../../../../core/widgets/controls/app_button.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../community/domain/community_models.dart';
import '../../../community/presentation/community_providers.dart';
import '../../../writing/domain/text_story.dart';
import '../../../writing/presentation/story_providers.dart';
import '../providers/home_providers.dart';

class WriterStoriesSheet extends ConsumerStatefulWidget {
  const WriterStoriesSheet({
    required this.writer,
    required this.stories,
    super.key,
  });
  final CreatorProfile writer;
  final List<TextStory> stories;
  @override
  ConsumerState<WriterStoriesSheet> createState() => _WriterStoriesSheetState();
}

class _WriterStoriesSheetState extends ConsumerState<WriterStoriesSheet> {
  late bool following = widget.writer.isFollowing;
  bool busy = false;
  String? error;

  Future<void> toggleFollow() async {
    if (busy) return;
    if (!await requireAuthentication(context, ref, action: 'follow writers')) {
      return;
    }
    if (!mounted) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final repository = ref.read(communityRepositoryProvider);
      if (following) {
        await repository.unfollow(widget.writer.id);
      } else {
        await repository.follow(widget.writer.id);
      }
      if (!mounted) return;
      setState(() => following = !following);
      ref.invalidate(homeWritersProvider);
      ref.invalidate(creatorsProvider(''));
      ref.invalidate(creatorProfileProvider(widget.writer.id));
    } catch (_) {
      if (mounted) {
        setState(
          () => error = 'Your follow could not be updated. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final opened = ref.watch(openedStoriesProvider).asData?.value;
    final stories = [...widget.stories];
    if (opened != null) {
      stories.sort(
        (a, b) => (opened.contains(a.id) ? 1 : 0).compareTo(
          opened.contains(b.id) ? 1 : 0,
        ),
      );
    }
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.writer.displayName,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            const Text(
              'Unread stories appear first. Follow this writer to keep them at the front of your home feed.',
            ),
            const SizedBox(height: AppSpacing.md),
            if (ref.watch(authControllerProvider).user?.id !=
                widget.writer.userId)
              PrimaryButton(
                label: following ? 'Following' : 'Follow writer',
                icon: following
                    ? AppIcons.checkRounded
                    : AppIcons.personAddAlt1Outlined,
                loading: busy,
                onPressed: toggleFollow,
              ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            TextButton.icon(
              onPressed: () {
                Navigator.of(context).pop();
                context.push('/creators/${widget.writer.id}');
              },
              icon: const AppIcon(
                AppIcons.personOutline,
                size: AppSizes.inputIcon,
              ),
              label: const Text('View profile'),
            ),
            for (final story in stories)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const AppIcon(AppIcons.menuBookRounded),
                title: Text(story.title),
                subtitle: Text(
                  opened == null
                      ? 'Published story'
                      : opened.contains(story.id)
                      ? 'Opened'
                      : 'Unread',
                ),
                trailing: const AppIcon(
                  AppIcons.arrowForwardIosRounded,
                  size: AppSizes.inputIcon,
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  context.push('/stories/${story.id}/read');
                },
              ),
          ],
        ),
      ),
    );
  }
}
