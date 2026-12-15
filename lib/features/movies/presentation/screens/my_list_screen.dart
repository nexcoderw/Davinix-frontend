import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/layouts/responsive_layout.dart';
import '../providers/movie_providers.dart';
import '../widgets/cinematic_movie_widgets.dart';

class MyListScreen extends ConsumerWidget {
  const MyListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(watchlistProvider);
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: CinematicPageHeader(
                title: 'My List',
                onClose: () => context.go('/'),
              ),
            ),
            Expanded(
              child: list.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) =>
                    const Center(child: Text('My List could not be loaded.')),
                data: (movies) => movies.isEmpty
                    ? const Center(
                        child: Text('Save a title to watch it later.'),
                      )
                    : LayoutBuilder(
                        builder: (context, constraints) => Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AppResponsive.pageMaxWidth,
                            ),
                            child: GridView.builder(
                              padding: AppResponsive.pagePadding(
                                constraints.maxWidth,
                                top: 0,
                              ),
                              gridDelegate:
                                  const SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: 220,
                                    childAspectRatio: 0.58,
                                    crossAxisSpacing: AppSpacing.sm,
                                    mainAxisSpacing: AppSpacing.sm,
                                  ),
                              itemCount: movies.length,
                              itemBuilder: (context, index) =>
                                  CinematicPosterCard(
                                    movie: movies[index],
                                    fallbackAsset: cinematicPosterFor(index),
                                  ),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
