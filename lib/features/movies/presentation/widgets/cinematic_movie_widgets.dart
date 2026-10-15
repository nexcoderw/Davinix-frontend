import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/entities/movie.dart';

const cinematicLandscapeAssets = <String>[
  'assets/images/home4.png',
  'assets/images/home1.png',
  'assets/images/home3.png',
  'assets/images/home2.png',
];

const cinematicPosterAssets = <String>[
  'assets/images/home5.png',
  'assets/images/home6.png',
  'assets/images/home7.png',
  'assets/images/home4.png',
];

String cinematicLandscapeFor(int index) =>
    cinematicLandscapeAssets[index % cinematicLandscapeAssets.length];

String cinematicPosterFor(int index) =>
    cinematicPosterAssets[index % cinematicPosterAssets.length];

class MovieArtwork extends StatelessWidget {
  const MovieArtwork({
    required this.fallbackAsset,
    this.url,
    this.fit = BoxFit.cover,
    super.key,
  });

  final String? url;
  final String fallbackAsset;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final fallback = Image.asset(fallbackAsset, fit: fit);
    if (url == null || url!.isEmpty) return fallback;
    return Image.network(
      url!,
      fit: fit,
      errorBuilder: (_, _, _) => fallback,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : fallback,
    );
  }
}

class CinematicPosterCard extends StatelessWidget {
  const CinematicPosterCard({
    required this.movie,
    required this.fallbackAsset,
    this.onTap,
    super.key,
  });

  final Movie movie;
  final String fallbackAsset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap ?? () => context.push('/movies/${movie.id}'),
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
          MovieArtwork(
            url: movie.posterUrl ?? movie.backdropUrl,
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
            alignment: Alignment.bottomLeft,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: Text(
                movie.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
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
  );
}

class CinematicPageHeader extends StatelessWidget {
  const CinematicPageHeader({
    required this.title,
    this.onClose,
    this.trailing,
    super.key,
  });

  final String title;
  final VoidCallback? onClose;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.displaySmall),
      ),
      ?trailing,
      if (onClose != null)
        IconButton(
          tooltip: 'Close',
          onPressed: onClose,
          iconSize: 32,
          icon: const Icon(Icons.close_rounded),
        ),
    ],
  );
}
