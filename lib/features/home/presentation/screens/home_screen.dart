import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../community/presentation/community_providers.dart';
import '../../../community/presentation/community_widgets.dart';
import '../../../movies/presentation/providers/movie_providers.dart';
import '../../../movies/presentation/widgets/movie_sections.dart';
import '../../../movies/domain/entities/movie.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final featured = ref.watch(featuredMoviesProvider);
    final trending = ref.watch(trendingMoviesProvider);
    final continueWatching = ref.watch(continueWatchingProvider);
    final name = user?.displayName.trim();
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          floating: true,
          title: const DanivixWordmark(compact: true),
          actions: [
            IconButton(
              onPressed: () => context.push('/notifications'),
              tooltip: 'Notifications',
              icon: ref
                  .watch(unreadNotificationsProvider)
                  .when(
                    data: (count) => NotificationBadge(
                      count: count,
                      child: const Icon(Icons.notifications_outlined),
                    ),
                    loading: () => const Icon(Icons.notifications_outlined),
                    error: (_, _) => const Icon(Icons.notifications_outlined),
                  ),
            ),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.md),
          sliver: SliverList.list(
            children: [
              Text(
                name == null || name.isEmpty
                    ? 'Welcome to DANIVIX'
                    : 'Welcome, $name',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.md),
              featured.when(
                data: (movies) => _FeaturedBanner(
                  movie: movies.isEmpty ? null : movies.first,
                ),
                loading: () => const SizedBox(
                  height: 310,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => const _FeaturedBanner(),
              ),
              const SizedBox(height: AppSpacing.xl),
              trending.when(
                data: (movies) => movies.isEmpty
                    ? const StatusPanel(
                        message: 'No published titles are available yet.',
                      )
                    : MovieRail(title: 'Trending Now', movies: movies),
                loading: () => const MovieLoadingRail(),
                error: (_, _) => const StatusPanel(
                  message: 'The catalog is temporarily unavailable.',
                  error: true,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              continueWatching.when(
                data: (items) => items.isEmpty
                    ? const SizedBox.shrink()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Continue Watching',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.headlineSmall,
                                ),
                              ),
                              TextButton(
                                onPressed: () =>
                                    context.push('/continue-watching'),
                                child: const Text('See all'),
                              ),
                            ],
                          ),
                          MovieRail(
                            title: '',
                            movies: items
                                .map((item) => item.movie)
                                .whereType<Movie>()
                                .toList(),
                          ),
                        ],
                      ),
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FeaturedBanner extends StatelessWidget {
  const _FeaturedBanner({this.movie});
  final Movie? movie;

  @override
  Widget build(BuildContext context) => Container(
    height: 310,
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadii.xl),
      gradient: AppGradients.cinematic,
      image: movie?.backdropUrl == null
          ? null
          : DecorationImage(
              image: NetworkImage(movie!.backdropUrl!),
              fit: BoxFit.cover,
              colorFilter: const ColorFilter.mode(
                AppColors.scrim,
                BlendMode.darken,
              ),
            ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          movie?.sourceType == 'original'
              ? 'DANIVIX ORIGINAL'
              : 'BEYOND WATCHING',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: AppColors.lavender),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          movie?.title ?? 'Watch. Enter. Create.',
          style: Theme.of(context).textTheme.displaySmall,
        ),
      ],
    ),
  );
}
