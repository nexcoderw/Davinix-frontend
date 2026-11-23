import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import 'navigation_dock_item.dart';

/// A floating reading dock with a travelling bookmark selection.
class DanivixNavigationBar extends StatelessWidget {
  const DanivixNavigationBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    super.key,
  });
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationDestination> destinations;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppMotion.standard;
    final height = math.max(
      AppNavigation.height,
      AppNavigation.iconSlot +
          MediaQuery.textScalerOf(context).scale(14) +
          AppSpacing.md,
    );
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.sm,
          bottom: AppSpacing.sm,
        ),
        child: LayoutBuilder(
          builder: (context, bounds) => Center(
            heightFactor: 1,
            child: SizedBox(
              width: math.max(
                bounds.maxWidth * AppNavigation.widthFraction,
                math.min(
                  bounds.maxWidth,
                  destinations.length * AppSizes.minTouchTarget + AppSpacing.lg,
                ),
              ),
              height: height,
              child: DecoratedBox(
                key: const ValueKey('bottom-navigation-capsule'),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(
                    color: colors.primary.withValues(alpha: .12),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colors.primary.withValues(alpha: .08),
                      blurRadius: AppSpacing.lg,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: LayoutBuilder(
                    builder: (context, inner) {
                      final slot = inner.maxWidth / destinations.length;
                      return Stack(
                        children: [
                          AnimatedPositionedDirectional(
                            key: const ValueKey('navigation-bookmark'),
                            duration: duration,
                            curve: Curves.easeOutCubic,
                            start:
                                slot * selectedIndex +
                                (slot - AppNavigation.bookmarkWidth) / 2,
                            top:
                                (height -
                                        AppNavigation.iconSlot -
                                        MediaQuery.textScalerOf(
                                          context,
                                        ).scale(14)) /
                                    2 -
                                AppSpacing.xxs,
                            width: AppNavigation.bookmarkWidth,
                            height: AppNavigation.bookmarkHeight,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: colors.primary,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(AppRadii.md),
                                  topRight: Radius.circular(AppRadii.md),
                                  bottomLeft: Radius.circular(AppRadii.xs),
                                  bottomRight: Radius.circular(AppRadii.md),
                                ),
                              ),
                            ),
                          ),
                          Row(
                            children: List.generate(
                              destinations.length,
                              (index) => Expanded(
                                child: NavigationDockItem(
                                  destination: destinations[index],
                                  selected: index == selectedIndex,
                                  onTap: () => onDestinationSelected(index),
                                  duration: duration,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
