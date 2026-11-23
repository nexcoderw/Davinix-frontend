import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

/// An icon lifts into the shared bookmark as its destination becomes active.
class NavigationDockItem extends StatelessWidget {
  const NavigationDockItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    required this.duration,
    super.key,
  });
  final NavigationDestination destination;
  final bool selected;
  final VoidCallback onTap;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      selected: selected,
      button: true,
      label: destination.label,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: destination.label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadii.lg),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: selected ? 1 : 0),
              duration: duration,
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: AppNavigation.iconSlot,
                    child: Center(
                      child: Transform.translate(
                        offset: Offset(0, -AppSpacing.xxs * value),
                        child: IconTheme(
                          data: IconThemeData(
                            size: 22,
                            color: Color.lerp(
                              colors.onSurfaceVariant,
                              colors.onPrimary,
                              value,
                            ),
                          ),
                          child: selected
                              ? destination.selectedIcon ?? destination.icon
                              : destination.icon,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxs,
                    ),
                    child: AnimatedOpacity(
                      opacity: selected ? 1 : 0,
                      duration: duration,
                      child: Text(
                        destination.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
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
    );
  }
}
