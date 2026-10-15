import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../domain/entities/movie.dart';
import '../providers/movie_providers.dart';
import '../widgets/cinematic_movie_widgets.dart';

class MovieDetailScreen extends ConsumerWidget {
  const MovieDetailScreen({required this.movieId, super.key});
  final String movieId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: ref
        .watch(movieProvider(movieId))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('This title could not be loaded.'),
                TextButton(
                  onPressed: () => ref.invalidate(movieProvider(movieId)),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (movie) => _MovieDetail(movie: movie),
        ),
  );
}

class _MovieDetail extends ConsumerWidget {
  const _MovieDetail({required this.movie});
  final Movie movie;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CustomScrollView(
    slivers: [
      SliverAppBar(
        expandedHeight: 470,
        pinned: true,
        leading: IconButton(
          tooltip: 'Close',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close_rounded),
        ),
        actions: [
          IconButton(
            tooltip: 'Cast is unavailable',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Casting is not available yet.')),
            ),
            icon: const Icon(Icons.cast_rounded),
          ),
        ],
        flexibleSpace: FlexibleSpaceBar(
          background: Stack(
            fit: StackFit.expand,
            children: [
              MovieArtwork(
                url: movie.posterUrl ?? movie.backdropUrl,
                fallbackAsset: 'assets/images/home5.png',
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, AppColors.background],
                    stops: [0.52, 1],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        sliver: SliverList.list(
          children: [
            Text(movie.title, style: Theme.of(context).textTheme.displaySmall),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _detailMetadata(movie),
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(color: AppColors.lavender),
            ),
            if (movie.accessType == 'premium')
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  'Premium access required',
                  style: TextStyle(color: AppColors.lavender),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    label: movie.isPlayable ? 'Play' : 'Processing',
                    icon: Icons.play_arrow_rounded,
                    onPressed: movie.isPlayable
                        ? () => context.push('/movies/${movie.id}/play')
                        : null,
                  ),
                ),
                if (movie.isInteractive) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: PrimaryButton(
                      label: 'Enter Movie',
                      onPressed: () =>
                          context.push('/movies/${movie.id}/enter'),
                    ),
                  ),
                ],
              ],
            ),
            if (!movie.isPlayable) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                'This title is listed, but its development stream is not ready yet.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            _MovieActions(movie: movie),
            const SizedBox(height: AppSpacing.lg),
            Text(movie.synopsis, style: Theme.of(context).textTheme.bodyLarge),
            if (movie.genres.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.xs,
                children: movie.genres
                    .map((genre) => Chip(label: Text(genre.name)))
                    .toList(),
              ),
            ],
            if (movie.creatorProfileId != null) ...[
              const SizedBox(height: AppSpacing.md),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  child: Icon(Icons.movie_creation_outlined),
                ),
                title: Text(movie.creatorName ?? 'DANIVIX creator'),
                subtitle: const Text('View creator profile'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    context.push('/creators/${movie.creatorProfileId}'),
              ),
            ],
            if (movie.contentType == 'series') ...[
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Episode List',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                  const Icon(Icons.format_list_bulleted_rounded),
                ],
              ),
              Text(
                movie.title,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: AppColors.lavender),
              ),
              const SizedBox(height: AppSpacing.md),
              _SeasonList(movieId: movie.id),
            ],
          ],
        ),
      ),
    ],
  );

  String _detailMetadata(Movie movie) {
    final year = movie.releaseDate?.split('-').first;
    final genre = movie.genres.isEmpty ? null : movie.genres.first.name;
    final duration = movie.durationSeconds == null
        ? null
        : '${movie.durationSeconds! ~/ 3600}h ${(movie.durationSeconds! % 3600) ~/ 60}m';
    return [
      year,
      genre,
      duration,
      movie.ageRating,
    ].whereType<String>().where((value) => value.isNotEmpty).join('  •  ');
  }
}

class _MovieActions extends ConsumerWidget {
  const _MovieActions({required this.movie});
  final Movie movie;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    children: [
      _ActionItem(
        icon: Icons.add_circle_outline_rounded,
        label: 'My List',
        onPressed: () async {
          try {
            await ref.read(movieRepositoryProvider).addToWatchlist(movie.id);
            ref.invalidate(watchlistProvider);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Added to My List.')),
              );
            }
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Already in My List or unavailable.'),
                ),
              );
            }
          }
        },
      ),
      _ActionItem(
        icon: Icons.thumb_up_alt_outlined,
        label: 'Rate',
        onPressed: () => context.push('/movies/${movie.id}/reviews'),
      ),
      _ActionItem(
        icon: Icons.forum_outlined,
        label: 'Comments',
        onPressed: () => context.push('/movies/${movie.id}/comments'),
      ),
      _ActionItem(
        icon: Icons.download_outlined,
        label: 'Download',
        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Offline downloads are not available.')),
        ),
      ),
    ],
  );
}

class _ActionItem extends StatelessWidget {
  const _ActionItem({
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      IconButton(iconSize: 32, onPressed: onPressed, icon: Icon(icon)),
      Text(label, style: const TextStyle(color: AppColors.lavender)),
    ],
  );
}

class _SeasonList extends ConsumerWidget {
  const _SeasonList({required this.movieId});
  final String movieId;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(seasonsProvider(movieId))
      .when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Text('Episodes could not be loaded.'),
        data: (seasons) => Column(
          children: seasons
              .map(
                (season) => ExpansionTile(
                  initiallyExpanded: seasons.first.id == season.id,
                  tilePadding: EdgeInsets.zero,
                  title: Text('Season ${season.number}'),
                  subtitle: Text(season.title),
                  children: [
                    ref
                        .watch(episodesProvider(season.id))
                        .when(
                          loading: () => const LinearProgressIndicator(),
                          error: (_, _) => const ListTile(
                            title: Text('Episodes unavailable.'),
                          ),
                          data: (episodes) => Column(
                            children: episodes.indexed
                                .map(
                                  (entry) => _EpisodeRow(
                                    episode: entry.$2,
                                    fallbackAsset: cinematicLandscapeFor(
                                      entry.$1,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                  ],
                ),
              )
              .toList(),
        ),
      );
}

class _EpisodeRow extends StatelessWidget {
  const _EpisodeRow({required this.episode, required this.fallbackAsset});
  final Episode episode;
  final String fallbackAsset;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      children: [
        SizedBox(
          width: 150,
          height: 88,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadii.md),
            child: MovieArtwork(
              url: episode.thumbnailUrl,
              fallbackAsset: fallbackAsset,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${episode.number}. ${episode.title}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                '${episode.durationSeconds ~/ 60} min',
                style: const TextStyle(color: AppColors.lavender),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'Downloads unavailable',
          onPressed: null,
          icon: const Icon(Icons.download_outlined),
        ),
      ],
    ),
  );
}
