import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../../app/theme/app_theme.dart';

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
        : AppMotion.quick;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(0, AppSpacing.xxs, 0, AppSpacing.xs),
        child: LayoutBuilder(
          builder: (context, constraints) => Center(
            heightFactor: 1,
            child: SizedBox(
              width: math.max(
                constraints.maxWidth * .7,
                math.min(
                  constraints.maxWidth,
                  (destinations.length + 1) * AppSizes.minTouchTarget +
                      AppSpacing.xs,
                ),
              ),
              child: DecoratedBox(
                key: const ValueKey('bottom-navigation-capsule'),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.xxl),
                  border: Border.all(color: colors.outlineVariant),
                  boxShadow: [
                    BoxShadow(
                      color: colors.shadow.withValues(alpha: .08),
                      blurRadius: AppSpacing.md,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xxs),
                  child: Row(
                    children: List.generate(destinations.length, (index) {
                      final selected = index == selectedIndex;
                      final destination = destinations[index];
                      return Expanded(
                        flex: selected ? 2 : 1,
                        child: Semantics(
                          onTap: () => onDestinationSelected(index),
                          selected: selected,
                          button: true,
                          label: destination.label,
                          excludeSemantics: true,
                          child: Tooltip(
                            message: destination.label,
                            child: AnimatedContainer(
                              duration: duration,
                              curve: Curves.easeOutCubic,
                              decoration: BoxDecoration(
                                color: selected
                                    ? colors.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.xxl,
                                ),
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.xxl,
                                  ),
                                  onTap: () => onDestinationSelected(index),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: AppSizes.minTouchTarget,
                                      minWidth: AppSizes.minTouchTarget,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.xxs,
                                        vertical: AppSpacing.xs,
                                      ),
                                      child: IconTheme(
                                        data: IconThemeData(
                                          color: selected
                                              ? colors.onPrimary
                                              : colors.onSurfaceVariant,
                                          size: 24,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            selected
                                                ? destination.selectedIcon ??
                                                      destination.icon
                                                : destination.icon,
                                            if (selected) ...[
                                              const SizedBox(
                                                width: AppSpacing.xs,
                                              ),
                                              Flexible(
                                                child: Text(
                                                  destination.label,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(
                                                        color: colors.onPrimary,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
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
