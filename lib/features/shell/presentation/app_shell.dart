import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../authentication/presentation/providers/auth_providers.dart';

import '../../../../core/widgets/app_components.dart';

class AppShell extends ConsumerWidget {
  const AppShell({
    required this.index,
    required this.onSelect,
    required this.child,
    super.key,
  });
  final int index;
  final ValueChanged<int> onSelect;
  final Widget child;
  static const destinations = [
    NavigationDestination(
      icon: AppIcon(AppIcons.homeOutlined),
      selectedIcon: AppIcon(AppIcons.home),
      label: 'Home',
    ),
    NavigationDestination(
      icon: AppIcon(AppIcons.autoStoriesOutlined),
      selectedIcon: AppIcon(AppIcons.autoStories),
      label: 'Stories',
    ),
    NavigationDestination(
      icon: AppIcon(AppIcons.peopleOutline),
      selectedIcon: AppIcon(AppIcons.people),
      label: 'Communities',
    ),
    NavigationDestination(
      icon: AppIcon(AppIcons.personOutline),
      selectedIcon: AppIcon(AppIcons.person),
      label: 'Profile',
    ),
  ];
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visibleDestinations = ref.watch(authControllerProvider).user == null
        ? destinations.take(3).toList()
        : destinations;
    final visibleIndex = index < visibleDestinations.length ? index : 0;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: visibleIndex,
                  onDestinationSelected: onSelect,
                  labelType: NavigationRailLabelType.all,
                  destinations: visibleDestinations
                      .map(
                        (d) => NavigationRailDestination(
                          icon: d.icon,
                          selectedIcon: d.selectedIcon,
                          label: Text(d.label),
                        ),
                      )
                      .toList(),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: child),
              ],
            ),
          );
        }
        return Scaffold(
          body: child,
          bottomNavigationBar: DanivixNavigationBar(
            selectedIndex: visibleIndex,
            onDestinationSelected: onSelect,
            destinations: visibleDestinations,
          ),
        );
      },
    );
  }
}
