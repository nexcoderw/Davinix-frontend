import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/app_components.dart';

class AppShell extends StatelessWidget {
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
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= 600) {
        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                selectedIndex: index,
                onDestinationSelected: onSelect,
                labelType: NavigationRailLabelType.all,
                destinations: destinations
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
          selectedIndex: index,
          onDestinationSelected: onSelect,
          destinations: destinations,
        ),
      );
    },
  );
}
