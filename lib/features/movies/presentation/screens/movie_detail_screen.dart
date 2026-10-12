import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../domain/entities/movie.dart';
import '../providers/movie_providers.dart';

class MovieDetailScreen extends ConsumerWidget {
  const MovieDetailScreen({required this.movieId, super.key});
  final String movieId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movie = ref.watch(movieProvider(movieId));
    return Scaffold(
      body: movie.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('This title could not be loaded.')),
        data: (value) => _MovieDetail(movie: value),
      ),
    );
  }
}

class _MovieDetail extends ConsumerWidget {
  const _MovieDetail({required this.movie});
  final Movie movie;

  @override
  Widget build(BuildContext context, WidgetRef ref) => CustomScrollView(
    slivers: [
      SliverAppBar(
        expandedHeight: 340,
        pinned: true,
        flexibleSpace: FlexibleSpaceBar(
          title: Text(movie.title),
          background: Stack(
            fit: StackFit.expand,
            children: [
              if (movie.backdropUrl != null)
                Image.network(movie.backdropUrl!, fit: BoxFit.cover)
              else
                const DecoratedBox(
                  decoration: BoxDecoration(gradient: AppGradients.cinematic),
                ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, AppColors.background],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.all(AppSpacing.md),
        sliver: SliverList.list(
          children: [
            Text(movie.metadata, style: Theme.of(context).textTheme.bodyMedium),
            if (movie.accessType == 'premium')
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xs),
                child: Text(
                  'Premium access required',
                  style: TextStyle(color: AppColors.lavender),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(
              label: 'Play',
              icon: Icons.play_arrow,
              onPressed: () => context.push('/movies/${movie.id}/play'),
            ),
            if (movie.isInteractive) ...[
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                label: 'Enter Movie',
                icon: Icons.alt_route,
                onPressed: () => context.push('/movies/${movie.id}/enter'),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            SecondaryButton(
              label: 'Add to My List',
              onPressed: () async {
                try {
                  await ref
                      .read(movieRepositoryProvider)
                      .addToWatchlist(movie.id);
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
            const SizedBox(height: AppSpacing.lg),
            Text(movie.synopsis, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              children: movie.genres
                  .map((genre) => Chip(label: Text(genre.name)))
                  .toList(),
            ),
            if (movie.creatorProfileId != null) ...[
              const SizedBox(height: AppSpacing.md),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  child: Icon(Icons.movie_creation_outlined),
                ),
                title: Text(movie.creatorName ?? 'DANIVIX creator'),
                subtitle: const Text('View creator profile'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    context.push('/creators/${movie.creatorProfileId}'),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: 'Comments',
                    onPressed: () =>
                        context.push('/movies/${movie.id}/comments'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: SecondaryButton(
                    label: 'Ratings',
                    onPressed: () =>
                        context.push('/movies/${movie.id}/reviews'),
                  ),
                ),
              ],
            ),
            if (movie.contentType == 'series') ...[
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Episodes',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              _SeasonList(movieId: movie.id),
            ],
          ],
        ),
      ),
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
                  title: Text('Season ${season.number} — ${season.title}'),
                  children: [
                    ref
                        .watch(episodesProvider(season.id))
                        .when(
                          loading: () => const LinearProgressIndicator(),
                          error: (_, _) => const ListTile(
                            title: Text('Episodes unavailable.'),
                          ),
                          data: (episodes) => Column(
                            children: episodes
                                .map(
                                  (episode) => ListTile(
                                    leading: Text('${episode.number}'),
                                    title: Text(episode.title),
                                    subtitle: Text(
                                      episode.description,
                                      maxLines: 2,
                                    ),
                                    trailing: Text(
                                      '${episode.durationSeconds ~/ 60}m',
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
