import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/app_components.dart';
import '../../../../core/widgets/layouts/responsive_layout.dart';
import '../../authentication/presentation/providers/auth_providers.dart';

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
        if (AppResponsive.useNavigationRail(constraints.maxWidth)) {
          return Scaffold(
            body: Row(
              children: [
                SafeArea(
                  right: false,
                  child: NavigationRail(
                    key: const ValueKey('desktop-navigation-rail'),
                    selectedIndex: visibleIndex,
                    onDestinationSelected: onSelect,
                    labelType: NavigationRailLabelType.all,
                    minWidth: 88,
                    groupAlignment: -.35,
                    destinations: visibleDestinations
                        .map(
                          (d) => NavigationRailDestination(
                            icon: Tooltip(message: d.label, child: d.icon),
                            selectedIcon: Tooltip(
                              message: d.label,
                              child: d.selectedIcon,
                            ),
                            label: Text(
                              d.label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                        .toList(),
                  ),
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
