import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';

TextStyle dockLabelStyle(BuildContext context) =>
    (Theme.of(context).textTheme.labelLarge ?? const TextStyle()).copyWith(
      color: context.appColors.onPrimaryButton,
      fontFamily: 'Outfit',
      fontSize: 14,
      fontWeight: FontWeight.w500,
    );

/// One accessible destination in the floating reading dock.
class NavigationDockItem extends StatelessWidget {
  const NavigationDockItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    required this.duration,
    required this.iconColor,
    required this.selectedIconColor,
    required this.selectedBackground,
    required this.visibleLabel,
    super.key,
  });

  final NavigationDestination destination;
  final bool selected;
  final VoidCallback onTap;
  final Duration duration;
  final Color iconColor;
  final Color selectedIconColor;
  final Color selectedBackground;
  final String visibleLabel;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? selectedIconColor : iconColor;

    return Semantics(
      selected: selected,
      button: true,
      label: destination.label,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: destination.label,
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(
            minWidth: AppSizes.minTouchTarget,
            minHeight: AppSizes.minTouchTarget,
          ),
          decoration: BoxDecoration(
            color: selected ? selectedBackground : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadii.pill),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(AppRadii.pill),
              focusColor: selectedBackground.withValues(alpha: .18),
              hoverColor: selectedBackground.withValues(alpha: .10),
              splashColor: selectedBackground.withValues(alpha: .16),
              child: ClipRect(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconTheme(
                        data: IconThemeData(
                          size: AppNavigation.iconSize,
                          color: foreground,
                        ),
                        child: selected
                            ? destination.selectedIcon ?? destination.icon
                            : destination.icon,
                      ),
                      Expanded(
                        child: ClipRect(
                          child: AnimatedAlign(
                            alignment: Alignment.centerLeft,
                            widthFactor: selected ? 1 : 0,
                            duration: duration,
                            curve: Curves.easeOutCubic,
                            child: AnimatedOpacity(
                              opacity: selected ? 1 : 0,
                              duration: duration,
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  left: AppSpacing.xs,
                                ),
                                child: Text(
                                  visibleLabel,
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.ellipsis,
                                  style: dockLabelStyle(context),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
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
