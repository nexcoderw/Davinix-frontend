import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../../domain/entities/movie.dart';

class MovieRail extends StatelessWidget {
  const MovieRail({required this.title, required this.movies, super.key});
  final String title;
  final List<Movie> movies;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
      ),
      const SizedBox(height: AppSpacing.sm),
      SizedBox(
        height: 245,
        child: ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          scrollDirection: Axis.horizontal,
          itemCount: movies.length,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
          itemBuilder: (context, index) {
            final movie = movies[index];
            return SizedBox(
              width: 150,
              child: MoviePosterCard(
                title: movie.title,
                subtitle: movie.metadata,
                imageUrl: movie.posterUrl,
                onTap: () => context.push('/movies/${movie.id}'),
              ),
            );
          },
        ),
      ),
    ],
  );
}

class MovieLoadingRail extends StatelessWidget {
  const MovieLoadingRail({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 245,
    child: Center(child: CircularProgressIndicator()),
  );
}
