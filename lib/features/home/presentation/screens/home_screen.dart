import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../movies/domain/entities/movie.dart';
import '../../../movies/presentation/providers/movie_providers.dart';

const _landscapeFallbacks = <String>[
  'assets/images/home1.png',
  'assets/images/home2.png',
  'assets/images/home3.png',
];

const _posterFallbacks = <String>[
  'assets/images/home5.png',
  'assets/images/home7.png',
  'assets/images/home6.png',
];

enum _HomeCategory { all, movies, series, originals }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  _HomeCategory category = _HomeCategory.all;

  List<Movie> _filtered(List<Movie> movies) => switch (category) {
    _HomeCategory.all => movies,
    _HomeCategory.movies =>
      movies.where((movie) => movie.contentType == 'movie').toList(),
    _HomeCategory.series =>
      movies.where((movie) => movie.contentType == 'series').toList(),
    _HomeCategory.originals =>
      movies.where((movie) => movie.sourceType == 'original').toList(),
  };

  @override
  Widget build(BuildContext context) {
    final featured = ref.watch(featuredMoviesProvider);
    final trending = ref.watch(trendingMoviesProvider);
    final recent = ref.watch(recentMoviesProvider);
    final continueWatching = ref.watch(continueWatchingProvider);

    return ColoredBox(
      color: AppColors.background,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(child: DanivixWordmark()),
                        IconButton(
                          tooltip: 'Search',
                          onPressed: () => context.go('/explore'),
                          iconSize: 32,
                          icon: const Icon(Icons.search_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _CategoryBar(
                      selected: category,
                      onSelected: (value) => setState(() => category = value),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            sliver: SliverList.list(
              children: [
                featured.when(
                  data: (movies) {
                    final filtered = _filtered(movies);
                    return _FeaturedStory(
                      movie: filtered.isEmpty ? null : filtered.first,
                    );
                  },
                  loading: () => const _HomeLoading(height: 270),
                  error: (_, _) => _HomeError(
                    message: 'Featured stories could not be loaded.',
                    onRetry: () => ref.invalidate(featuredMoviesProvider),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                continueWatching.when(
                  data: (items) {
                    final visible = items
                        .where((item) => item.movie != null)
                        .where((item) => _filtered([item.movie!]).isNotEmpty)
                        .toList();
                    if (visible.isEmpty) return const SizedBox.shrink();
                    return _ContinueWatchingSection(items: visible);
                  },
                  loading: () => const _HomeLoading(height: 170),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                trending.when(
                  data: (movies) => _PosterSection(
                    title: 'Trending Today',
                    movies: _filtered(movies),
                    emptyMessage: 'No trending stories in this category.',
                  ),
                  loading: () => const _HomeLoading(height: 260),
                  error: (_, _) => _HomeError(
                    message: 'Trending stories could not be loaded.',
                    onRetry: () => ref.invalidate(trendingMoviesProvider),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                recent.when(
                  data: (movies) {
                    final visible = _filtered(movies);
                    if (visible.isEmpty) return const SizedBox.shrink();
                    return _PosterSection(
                      title: 'Recently Added',
                      movies: visible,
                      emptyMessage: 'No recently added stories.',
                      fallbackOffset: 1,
                    );
                  },
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.selected, required this.onSelected});

  final _HomeCategory selected;
  final ValueChanged<_HomeCategory> onSelected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: _HomeCategory.values
        .map(
          (value) => _CategoryButton(
            label: switch (value) {
              _HomeCategory.all => 'All',
              _HomeCategory.movies => 'Movies',
              _HomeCategory.series => 'Series',
              _HomeCategory.originals => 'Originals',
            },
            selected: selected == value,
            onPressed: () => onSelected(value),
          ),
        )
        .toList(),
  );
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: AppMotion.quick,
    decoration: BoxDecoration(
      color: selected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.lg),
      boxShadow: selected
          ? const [
              BoxShadow(
                color: AppColors.primaryGlow,
                blurRadius: 18,
                offset: Offset(0, 5),
              ),
            ]
          : null,
    ),
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: selected ? AppColors.text : AppColors.textSecondary,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
      child: Text(label),
    ),
  );
}

class _FeaturedStory extends StatelessWidget {
  const _FeaturedStory({this.movie});

  final Movie? movie;

  @override
  Widget build(BuildContext context) => Semantics(
    button: movie != null,
    label: movie == null ? 'No featured story available' : movie!.title,
    child: InkWell(
      onTap: movie == null ? null : () => context.push('/movies/${movie!.id}'),
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: Container(
        height: 270,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: AppColors.disabled),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _StoryImage(
              networkUrl: movie?.backdropUrl,
              fallbackAsset: 'assets/images/home4.png',
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.cinematicScrim],
                  stops: [0.35, 1],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    movie?.title ?? 'Stories Beyond Limits',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontSize: 28,
                      shadows: const [Shadow(blurRadius: 12)],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    movie == null
                        ? 'Discover DANIVIX Originals'
                        : _heroMeta(movie!),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  FilledButton.icon(
                    onPressed: movie == null
                        ? () => context.go('/explore')
                        : () => context.push(
                            movie!.isPlayable
                                ? '/movies/${movie!.id}/play'
                                : '/movies/${movie!.id}',
                          ),
                    icon: const Icon(Icons.play_arrow_rounded, size: 28),
                    label: Text(
                      movie?.isPlayable == true ? 'Watch Now' : 'Explore',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  String _heroMeta(Movie movie) {
    final year = movie.releaseDate?.split('-').first;
    final genre = movie.genres.isEmpty ? null : movie.genres.first.name;
    final duration = movie.durationSeconds == null
        ? null
        : '${movie.durationSeconds! ~/ 3600}h ${(movie.durationSeconds! % 3600) ~/ 60}m';
    return [year, genre, duration].whereType<String>().join('  •  ');
  }
}

class _ContinueWatchingSection extends StatelessWidget {
  const _ContinueWatchingSection({required this.items});

  final List<WatchProgress> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _SectionHeading(
        title: 'Continue Watching',
        onPressed: () => context.push('/continue-watching'),
      ),
      const SizedBox(height: AppSpacing.sm),
      SizedBox(
        height: 142,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
          itemBuilder: (context, index) {
            final item = items[index];
            final movie = item.movie!;
            return _ContinueCard(
              movie: movie,
              progress: item.fraction.clamp(0, 1),
              fallbackAsset:
                  _landscapeFallbacks[index % _landscapeFallbacks.length],
            );
          },
        ),
      ),
      const SizedBox(height: AppSpacing.lg),
    ],
  );
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.movie,
    required this.progress,
    required this.fallbackAsset,
  });

  final Movie movie;
  final double progress;
  final String fallbackAsset;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 170,
    child: InkWell(
      onTap: () => context.push('/movies/${movie.id}/play'),
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 100,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadii.md),
              border: Border.all(color: AppColors.disabled),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _StoryImage(
                  networkUrl: movie.backdropUrl ?? movie.posterUrl,
                  fallbackAsset: fallbackAsset,
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: AppSpacing.xs,
                    backgroundColor: AppColors.surfaceElevated,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            movie.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.text),
          ),
        ],
      ),
    ),
  );
}

class _PosterSection extends StatelessWidget {
  const _PosterSection({
    required this.title,
    required this.movies,
    required this.emptyMessage,
    this.fallbackOffset = 0,
  });

  final String title;
  final List<Movie> movies;
  final String emptyMessage;
  final int fallbackOffset;

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) return StatusPanel(message: emptyMessage);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(title: title, onPressed: () => context.go('/explore')),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 230,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: movies.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final movie = movies[index];
              return _PosterCard(
                movie: movie,
                fallbackAsset:
                    _posterFallbacks[(index + fallbackOffset) %
                        _posterFallbacks.length],
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PosterCard extends StatelessWidget {
  const _PosterCard({required this.movie, required this.fallbackAsset});

  final Movie movie;
  final String fallbackAsset;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 148,
    child: InkWell(
      onTap: () => context.push('/movies/${movie.id}'),
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(color: AppColors.disabled),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _StoryImage(
              networkUrl: movie.posterUrl ?? movie.backdropUrl,
              fallbackAsset: fallbackAsset,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, AppColors.posterScrim],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Text(
                  movie.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    shadows: const [Shadow(blurRadius: 8)],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.onPressed});

  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ),
      IconButton(
        tooltip: 'View all $title',
        onPressed: onPressed,
        icon: const Icon(Icons.chevron_right_rounded),
      ),
    ],
  );
}

class _StoryImage extends StatelessWidget {
  const _StoryImage({required this.fallbackAsset, this.networkUrl});

  final String? networkUrl;
  final String fallbackAsset;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(fallbackAsset, fit: BoxFit.cover);
    final url = networkUrl;
    if (url == null || url.isEmpty) return fallback;
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : fallback,
    );
  }
}

class _HomeLoading extends StatelessWidget {
  const _HomeLoading({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: const Center(child: CircularProgressIndicator()),
  );
}

class _HomeError extends StatelessWidget {
  const _HomeError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      StatusPanel(message: message, error: true),
      const SizedBox(height: AppSpacing.xs),
      SecondaryButton(label: 'Retry', onPressed: onRetry),
    ],
  );
}
