import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_theme.dart';
import 'navigation_dock_item.dart';

/// The shared floating navigation capsule used by compact reader layouts.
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

  void _select(int index) {
    if (index == selectedIndex) return;
    HapticFeedback.selectionClick();
    onDestinationSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboardVisible = media.viewInsets.bottom > 0;
    final reduceMotion = media.disableAnimations;
    final duration = reduceMotion ? Duration.zero : AppNavigation.transition;

    if (keyboardVisible) return const SizedBox.shrink();

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AppNavigation.verticalMargin),
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppNavigation.horizontalMargin,
          right: AppNavigation.horizontalMargin,
          top: AppNavigation.verticalMargin,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppNavigation.maxWidth),
            child: SizedBox(
              key: const ValueKey('bottom-navigation-capsule'),
              width: double.infinity,
              child: _NavigationCapsule(
                selectedIndex: selectedIndex,
                destinations: destinations,
                duration: duration,
                onSelect: _select,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavigationCapsule extends StatelessWidget {
  const _NavigationCapsule({
    required this.selectedIndex,
    required this.destinations,
    required this.duration,
    required this.onSelect,
  });

  final int selectedIndex;
  final List<NavigationDestination> destinations;
  final Duration duration;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final selected = selectedIndex.clamp(0, destinations.length - 1);

    return Material(
      color: theme.colorScheme.surface,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: .14),
      shape: StadiumBorder(side: BorderSide(color: appColors.border)),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: AppNavigation.capsuleHeight,
        child: Padding(
          padding: const EdgeInsets.all(AppNavigation.padding),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final count = destinations.length;
              final gaps = count > 1
                  ? AppNavigation.itemGap * (count - 1)
                  : 0.0;
              final unit = (constraints.maxWidth - gaps) / (count + 1);

              return Row(
                children: [
                  for (var index = 0; index < count; index++) ...[
                    AnimatedContainer(
                      key: ValueKey('dock-hit-$index'),
                      width: unit * (index == selected ? 2 : 1),
                      duration: duration,
                      curve: Curves.easeOutCubic,
                      child: NavigationDockItem(
                        destination: destinations[index],
                        selected: index == selected,
                        onTap: () => onSelect(index),
                        duration: duration,
                        iconColor: appColors.secondaryText,
                        selectedIconColor: appColors.onPrimaryButton,
                        selectedBackground: appColors.primaryButton,
                        visibleLabel: _visibleLabel(destinations[index].label),
                      ),
                    ),
                    if (index != count - 1)
                      const SizedBox(width: AppNavigation.itemGap),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

String _visibleLabel(String label) =>
    label == 'Communities' ? 'Community' : label;
