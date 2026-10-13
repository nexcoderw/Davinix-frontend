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
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Explore'),
    NavigationDestination(
      icon: Icon(Icons.add_circle_outline),
      label: 'Create',
    ),
    NavigationDestination(icon: Icon(Icons.bookmark_outline), label: 'My List'),
    NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profile'),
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
