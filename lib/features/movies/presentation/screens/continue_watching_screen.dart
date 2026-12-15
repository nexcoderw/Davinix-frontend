import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/entities/movie.dart';
import '../providers/movie_providers.dart';
import '../widgets/cinematic_movie_widgets.dart';

class ContinueWatchingScreen extends ConsumerWidget {
  const ContinueWatchingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(continueWatchingProvider);
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: CinematicPageHeader(
                title: 'Watch History',
                onClose: () => context.pop(),
              ),
            ),
            Expanded(
              child: progress.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => const Center(
                  child: Text('Playback history could not be loaded.'),
                ),
                data: (items) => items.isEmpty
                    ? const Center(
                        child: Text('Your unfinished titles will appear here.'),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.md,
                          0,
                          AppSpacing.md,
                          AppSpacing.xl,
                        ),
                        children: [
                          Text(
                            'Continue Watching',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ...items.indexed.map(
                            (entry) => Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.sm,
                              ),
                              child: _HistoryCard(
                                item: entry.$2,
                                fallbackAsset: cinematicLandscapeFor(entry.$1),
                                onRemove: () async {
                                  await ref
                                      .read(movieRepositoryProvider)
                                      .removeProgress(entry.$2.id);
                                  ref.invalidate(continueWatchingProvider);
                                },
                              ),
                            ),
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
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.item,
    required this.fallbackAsset,
    required this.onRemove,
  });

  final WatchProgress item;
  final String fallbackAsset;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final movie = item.movie;
    final title = movie?.title ?? item.episode?.title ?? 'Episode';
    final remaining = (item.durationSeconds - item.positionSeconds).clamp(
      0,
      item.durationSeconds,
    );
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;
    return Container(
      height: 128 + (textScale - 1).clamp(0, 1) * 56,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadii.md),
        border: Border.all(color: context.appColors.border),
      ),
      child: InkWell(
        onTap: movie == null
            ? null
            : () => context.push('/movies/${movie.id}/play'),
        onLongPress: onRemove,
        child: Row(
          children: [
            Flexible(
              flex: 4,
              child: SizedBox.expand(
                child: MovieArtwork(
                  url:
                      movie?.backdropUrl ??
                      movie?.posterUrl ??
                      item.episode?.thumbnailUrl,
                  fallbackAsset: fallbackAsset,
                ),
              ),
            ),
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    LinearProgressIndicator(value: item.fraction.clamp(0, 1)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _remainingLabel(remaining),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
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

  String _remainingLabel(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    return hours > 0 ? '${hours}h ${minutes}m left' : '$minutes min left';
  }
}
