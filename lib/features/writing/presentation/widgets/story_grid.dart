import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/layouts/responsive_layout.dart';
import '../../domain/text_story.dart';
import 'story_card.dart';

/// A bounded, non-scrolling story grid for short sections such as Home.
class StoryGrid extends StatelessWidget {
  const StoryGrid({required this.stories, super.key});

  final List<TextStory> stories;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppStoryLayout.gridMaxWidth),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final metrics = _StoryGridMetrics.from(context, constraints.maxWidth);
          return GridView.builder(
            shrinkWrap: true,
            primary: false,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: stories.length,
            gridDelegate: metrics.delegate,
            itemBuilder: (context, index) => StoryCard(story: stories[index]),
          );
        },
      ),
    ),
  );
}

/// A lazy story grid for the complete discovery catalog.
class StorySliverGrid extends StatelessWidget {
  const StorySliverGrid({required this.stories, super.key});

  final List<TextStory> stories;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      final pageInset = AppResponsive.horizontalPadding(
        constraints.crossAxisExtent,
      );
      final available = math.max(
        0.0,
        constraints.crossAxisExtent - pageInset * 2,
      );
      final width = math.min(available, AppStoryLayout.gridMaxWidth);
      final sidePadding = pageInset + math.max(0, available - width) / 2;
      final metrics = _StoryGridMetrics.from(context, width);

      return SliverPadding(
        padding: EdgeInsets.fromLTRB(
          sidePadding,
          0,
          sidePadding,
          AppSpacing.xxl,
        ),
        sliver: SliverGrid(
          gridDelegate: metrics.delegate,
          delegate: SliverChildBuilderDelegate(
            (context, index) => StoryCard(story: stories[index]),
            childCount: stories.length,
            addRepaintBoundaries: true,
            addSemanticIndexes: true,
          ),
        ),
      );
    },
  );
}

/// Stable card-shaped placeholders used while the public feed loads.
class StoryGridSkeleton extends StatelessWidget {
  const StoryGridSkeleton({this.itemCount = 6, super.key});

  final int itemCount;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading stories',
    liveRegion: true,
    child: ExcludeSemantics(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppStoryLayout.gridMaxWidth,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final metrics = _StoryGridMetrics.from(
                context,
                constraints.maxWidth,
              );
              return GridView.builder(
                shrinkWrap: true,
                primary: false,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: itemCount,
                gridDelegate: metrics.delegate,
                itemBuilder: (_, index) => const _StorySkeletonCard(),
              );
            },
          ),
        ),
      ),
    ),
  );
}

class _StoryGridMetrics {
  const _StoryGridMetrics({required this.delegate});

  final SliverGridDelegate delegate;

  factory _StoryGridMetrics.from(BuildContext context, double width) {
    final columns = AppStoryLayout.columnsFor(width);
    final gaps = AppStoryLayout.gridSpacing * math.max(0, columns - 1);
    final cardWidth = math.max(1.0, (width - gaps) / columns);
    final coverHeight = cardWidth / AppStoryLayout.coverAspectRatio;
    final theme = Theme.of(context).textTheme;
    final scaler = MediaQuery.textScalerOf(context);
    final titleHeight = _lineHeight(
      scaler,
      theme.titleMedium,
      fallbackSize: 16,
      fallbackHeight: 1.25,
    );
    final authorHeight = _lineHeight(
      scaler,
      theme.bodySmall,
      fallbackSize: 14,
      fallbackHeight: 1.4,
    );
    final metadataHeight = math.max(
      AppSizes.inputIcon,
      _lineHeight(
        scaler,
        theme.labelSmall,
        fallbackSize: 12,
        fallbackHeight: 1.3,
      ),
    );
    final detailsHeight =
        AppSpacing.sm * 2 +
        titleHeight * 2 +
        AppSpacing.xxs +
        authorHeight +
        AppSpacing.xs +
        metadataHeight;

    return _StoryGridMetrics(
      delegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: AppStoryLayout.gridSpacing,
        mainAxisSpacing: AppStoryLayout.gridSpacing,
        mainAxisExtent: coverHeight + detailsHeight,
      ),
    );
  }
}

double _lineHeight(
  TextScaler scaler,
  TextStyle? style, {
  required double fallbackSize,
  required double fallbackHeight,
}) {
  final size = style?.fontSize ?? fallbackSize;
  final height = style?.height ?? fallbackHeight;
  return scaler.scale(size) * height;
}

class _StorySkeletonCard extends StatelessWidget {
  const _StorySkeletonCard();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadii.card),
      border: Border.all(color: context.appColors.border),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppRadii.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: AppStoryLayout.coverAspectRatio,
            child: ColoredBox(color: context.appColors.secondarySurface),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SkeletonLine(
                  width: double.infinity,
                  color: context.appColors.secondarySurface,
                ),
                const SizedBox(height: AppSpacing.xs),
                _SkeletonLine(
                  width: 88,
                  color: context.appColors.secondarySurface,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _SkeletonLine extends StatelessWidget {
  const _SkeletonLine({required this.width, required this.color});

  final double width;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: AppSpacing.sm,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppRadii.small),
    ),
  );
}
