import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/entities/movie.dart';
import '../providers/movie_providers.dart';
import '../widgets/cinematic_movie_widgets.dart';

class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();
  Timer? _debounce;
  String _query = '';
  String? _genre;

  bool get _searching => _focus.hasFocus || _controller.text.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refreshFocus);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focus
      ..removeListener(_refreshFocus)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  void _refreshFocus() => setState(() {});

  void _search(String value) {
    setState(() {});
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _query = value.trim());
    });
  }

  void _clearSearch() {
    _controller.clear();
    setState(() => _query = '');
    _focus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final filter = DiscoveryQuery(query: _query, genre: _genre);
    final results = ref.watch(discoveryMoviesProvider(filter));
    final genres = ref.watch(genresProvider);

    return ColoredBox(
      color: AppColors.background,
      child: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CinematicPageHeader(
                      title: _query.isNotEmpty
                          ? 'Search Results'
                          : _searching
                          ? 'Search'
                          : 'Explore',
                      trailing: IconButton(
                        tooltip: 'Filters',
                        iconSize: 32,
                        onPressed: () => _showFilters(context, genres),
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _controller,
                      focusNode: _focus,
                      onChanged: _search,
                      onSubmitted: (value) =>
                          setState(() => _query = value.trim()),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Search for movies, series, creators...',
                        prefixIcon: const Icon(Icons.search_rounded, size: 32),
                        suffixIcon: _controller.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                onPressed: _clearSearch,
                                icon: const Icon(Icons.close_rounded),
                              ),
                      ),
                    ),
                    if (_query.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      _ResultTabs(
                        selectedGenre: _genre,
                        onAll: () => setState(() => _genre = null),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (_query.isEmpty && _genre == null && !_searching)
              genres.when(
                data: (items) => _GenreGrid(
                  genres: items,
                  onSelected: (genre) {
                    setState(() => _genre = genre.slug);
                    _focus.requestFocus();
                  },
                ),
                loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => SliverFillRemaining(
                  child: _RetryState(
                    message: 'Genres could not be loaded.',
                    onRetry: () => ref.invalidate(genresProvider),
                  ),
                ),
              )
            else if (_query.isEmpty && _genre == null)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.lg),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Text(
                      'Search DANIVIX stories by title.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                ),
              )
            else
              results.when(
                data: (movies) => _SearchResults(movies: movies),
                loading: () => const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => SliverFillRemaining(
                  child: _RetryState(
                    message: 'Search is temporarily unavailable.',
                    onRetry: () =>
                        ref.invalidate(discoveryMoviesProvider(filter)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFilters(
    BuildContext context,
    AsyncValue<List<Genre>> genres,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filter by genre',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          genres.when(
            data: (items) => Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _genre == null,
                  onSelected: (_) {
                    setState(() => _genre = null);
                    context.pop();
                  },
                ),
                ...items.map(
                  (genre) => ChoiceChip(
                    label: Text(genre.name),
                    selected: _genre == genre.slug,
                    onSelected: (_) {
                      setState(() => _genre = genre.slug);
                      context.pop();
                    },
                  ),
                ),
              ],
            ),
            loading: () => const LinearProgressIndicator(),
            error: (_, _) => const Text('Genres are unavailable.'),
          ),
        ],
      ),
    ),
  );
}

class _ResultTabs extends StatelessWidget {
  const _ResultTabs({required this.selectedGenre, required this.onAll});

  final String? selectedGenre;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      ChoiceChip(
        label: const Text('All'),
        selected: selectedGenre == null,
        onSelected: (_) => onAll(),
      ),
      const Text('Movies', style: TextStyle(color: AppColors.textSecondary)),
      const Text('Series', style: TextStyle(color: AppColors.textSecondary)),
      const Text('Creators', style: TextStyle(color: AppColors.textSecondary)),
    ],
  );
}

class _GenreGrid extends StatelessWidget {
  const _GenreGrid({required this.genres, required this.onSelected});

  final List<Genre> genres;
  final ValueChanged<Genre> onSelected;

  @override
  Widget build(BuildContext context) {
    if (genres.isEmpty) {
      return const SliverFillRemaining(
        child: Center(child: Text('No genres available.')),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      sliver: SliverGrid.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.9,
          crossAxisSpacing: AppSpacing.xs,
          mainAxisSpacing: AppSpacing.xs,
        ),
        itemCount: genres.length,
        itemBuilder: (context, index) {
          final genre = genres[index];
          return InkWell(
            onTap: () => onSelected(genre),
            borderRadius: BorderRadius.circular(AppRadii.md),
            child: Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadii.md),
                border: Border.all(color: AppColors.disabled),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MovieArtwork(fallbackAsset: cinematicPosterFor(index)),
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
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.sm),
                      child: Text(
                        genre.name,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({required this.movies});

  final List<Movie> movies;

  @override
  Widget build(BuildContext context) {
    if (movies.isEmpty) {
      return const SliverFillRemaining(
        child: Center(child: Text('No titles found.')),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      sliver: SliverList.separated(
        itemCount: movies.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (context, index) {
          final movie = movies[index];
          return InkWell(
            onTap: () => context.push('/movies/${movie.id}'),
            borderRadius: BorderRadius.circular(AppRadii.md),
            child: SizedBox(
              height: 144,
              child: Row(
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      child: MovieArtwork(
                        url: movie.posterUrl ?? movie.backdropUrl,
                        fallbackAsset: cinematicPosterFor(index),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          movie.title,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          movie.metadata,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: AppColors.lavender),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RetryState extends StatelessWidget {
  const _RetryState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(message),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}
