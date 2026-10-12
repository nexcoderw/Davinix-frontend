import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_components.dart';
import '../providers/movie_providers.dart';

class ContinueWatchingScreen extends ConsumerWidget {
  const ContinueWatchingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(continueWatchingProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Continue Watching')),
      body: progress.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('Playback history could not be loaded.')),
        data: (items) => items.isEmpty
            ? const Center(
                child: Text('Your unfinished titles will appear here.'),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final item = items[index];
                  final movie = item.movie;
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(AppSpacing.sm),
                      leading: SizedBox(
                        width: 64,
                        child: MoviePosterCard(
                          title:
                              movie?.title ?? item.episode?.title ?? 'Episode',
                          imageUrl:
                              movie?.posterUrl ?? item.episode?.thumbnailUrl,
                        ),
                      ),
                      title: Text(
                        movie?.title ?? item.episode?.title ?? 'Episode',
                      ),
                      subtitle: LinearProgressIndicator(
                        value: item.fraction.clamp(0, 1),
                      ),
                      onTap: movie == null
                          ? null
                          : () => context.push('/movies/${movie.id}/play'),
                      trailing: IconButton(
                        tooltip: 'Remove from Continue Watching',
                        icon: const Icon(Icons.close),
                        onPressed: () async {
                          await ref
                              .read(movieRepositoryProvider)
                              .removeProgress(item.id);
                          ref.invalidate(continueWatchingProvider);
                        },
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
