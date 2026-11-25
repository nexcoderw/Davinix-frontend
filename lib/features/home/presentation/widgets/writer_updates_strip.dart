import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../../writing/domain/text_story.dart';
import '../../../writing/presentation/story_providers.dart';
import '../../../community/presentation/community_providers.dart';
import '../providers/home_providers.dart';
import 'writer_stories_sheet.dart';

class WriterUpdatesStrip extends ConsumerWidget {
  const WriterUpdatesStrip({required this.stories, super.key});
  final List<TextStory> stories;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (stories.isEmpty) return const SizedBox.shrink();
    final opened = ref.watch(openedStoriesProvider).asData?.value;
    return ref
        .watch(homeWritersProvider)
        .when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: LinearProgressIndicator(semanticsLabel: 'Loading writers'),
          ),
          error: (_, _) => Row(
            children: [
              const Expanded(child: Text('Writers could not be loaded.')),
              TextButton.icon(
                onPressed: () => ref.invalidate(creatorsProvider('')),
                icon: const AppIcon(
                  AppIcons.refreshRounded,
                  size: AppSizes.inputIcon,
                ),
                label: const Text('Retry'),
              ),
            ],
          ),
          data: (profiles) {
            final byWriter = <String, List<TextStory>>{};
            for (final story in stories) {
              final id = story.ownerProfileId;
              if (id != null) {
                (byWriter[id] ??= []).add(story);
              }
            }
            final writers = profiles
                .where((writer) => byWriter.containsKey(writer.id))
                .toList();
            bool hasUnread(String id) =>
                opened != null &&
                byWriter[id]!.any((story) => !opened.contains(story.id));
            writers.sort((a, b) {
              final followed = (b.isFollowing ? 1 : 0).compareTo(
                a.isFollowing ? 1 : 0,
              );
              if (followed != 0) return followed;
              final unread = (hasUnread(b.id) ? 1 : 0).compareTo(
                hasUnread(a.id) ? 1 : 0,
              );
              return unread != 0
                  ? unread
                  : a.displayName.compareTo(b.displayName);
            });
            if (writers.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Writers', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final writer in writers)
                        Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: Semantics(
                            label:
                                '${writer.displayName}${hasUnread(writer.id) ? ', unread stories' : ''}${writer.isFollowing ? ', following' : ''}',
                            button: true,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(AppRadii.md),
                              onTap: () => showModalBottomSheet<void>(
                                context: context,
                                isScrollControlled: true,
                                showDragHandle: true,
                                builder: (_) => WriterStoriesSheet(
                                  writer: writer,
                                  stories: byWriter[writer.id]!,
                                ),
                              ),
                              child: SizedBox(
                                width: AppHome.writerWidth,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: AppSpacing.xxs,
                                  ),
                                  child: Column(
                                    children: [
                                      AnimatedContainer(
                                        duration:
                                            MediaQuery.disableAnimationsOf(
                                              context,
                                            )
                                            ? Duration.zero
                                            : AppMotion.quick,
                                        width:
                                            AppHome.writerAvatar +
                                            AppSpacing.xs,
                                        height:
                                            AppHome.writerAvatar +
                                            AppSpacing.xs,
                                        padding: const EdgeInsets.all(
                                          AppSpacing.xxs,
                                        ),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: hasUnread(writer.id)
                                                ? AppColors.primary
                                                : Theme.of(
                                                    context,
                                                  ).colorScheme.outlineVariant,
                                            width: hasUnread(writer.id) ? 2 : 1,
                                          ),
                                        ),
                                        child: ClipOval(
                                          child: _WriterPhoto(
                                            url: writer.avatarUrl,
                                            name: writer.displayName,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.xs),
                                      Text(
                                        writer.displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.labelMedium,
                                      ),
                                      Text(
                                        hasUnread(writer.id)
                                            ? 'Unread'
                                            : writer.isFollowing
                                            ? 'Following'
                                            : 'Writer',
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                              color: hasUnread(writer.id)
                                                  ? AppColors.primary
                                                  : null,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (ref.watch(openedStoriesProvider).hasError)
                  const Text('Reading status is unavailable on this device.'),
              ],
            );
          },
        );
  }
}

class _WriterPhoto extends StatelessWidget {
  const _WriterPhoto({required this.url, required this.name});
  final String? url;
  final String name;
  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Center(
        child: Text(
          name.trim().isEmpty
              ? '?'
              : name.trim().characters.first.toUpperCase(),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
    return url == null || url!.isEmpty
        ? fallback
        : Image.network(
            url!,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
          );
  }
}
