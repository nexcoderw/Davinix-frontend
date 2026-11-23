import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

/// An icon that lifts and bounces as its destination becomes active, while
/// the label slides in underneath. Includes a tactile press-down effect.
class NavigationDockItem extends StatefulWidget {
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
  State<NavigationDockItem> createState() => _NavigationDockItemState();
}

class _NavigationDockItemState extends State<NavigationDockItem> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final destination = widget.destination;
    final selected = widget.selected;
    final pressDuration = widget.duration == Duration.zero
        ? Duration.zero
        : const Duration(milliseconds: 140);

    return Semantics(
      selected: selected,
      button: true,
      label: destination.label,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: destination.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          child: AnimatedScale(
            scale: _pressed ? .9 : 1,
            duration: pressDuration,
            curve: Curves.easeOut,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: selected ? 1 : 0),
              duration: widget.duration,
              curve: Curves.easeOutBack,
              builder: (context, value, _) {
                final clamped = value.clamp(0.0, 1.0);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Transform.translate(
                      offset: Offset(0, -AppNavigation.iconLift * value),
                      child: Transform.scale(
                        scale: 1 + .08 * value,
                        child: IconTheme(
                          data: IconThemeData(
                            size: 24,
                            color: Color.lerp(
                              colors.onSurfaceVariant,
                              colors.onPrimary,
                              clamped,
                            ),
                          ),
                          child: selected
                              ? destination.selectedIcon ?? destination.icon
                              : destination.icon,
                        ),
                      ),
                    ),
                    Positioned(
                      left: AppSpacing.xxs,
                      right: AppSpacing.xxs,
                      bottom: AppSpacing.sm,
                      child: Opacity(
                        opacity: clamped,
                        child: Transform.translate(
                          offset: Offset(0, 6 * (1 - value)),
                          child: Text(
                            destination.label,
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontSize: AppNavigation.labelSize,
                              letterSpacing: .2,
                              color: colors.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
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
    );
  }
}
