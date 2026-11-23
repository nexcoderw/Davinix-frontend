import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';

/// Text style of the label pill. Shared so the dock can measure it.
TextStyle dockLabelStyle(BuildContext context) =>
    (Theme.of(context).textTheme.labelLarge ?? const TextStyle()).copyWith(
      color: Colors.white,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    );

/// One destination: an icon that bounces when selected and shrinks while
/// pressed. With [showLabel] the label slides in beside the icon.
class NavigationDockItem extends StatefulWidget {
  const NavigationDockItem({
    required this.destination,
    required this.selected,
    required this.onTap,
    required this.duration,
    this.iconColor = const Color(0xE6FFFFFF),
    this.selectedIconColor = Colors.white,
    this.showLabel = false,
    this.leadingExtent = AppNavigation.circle,
    this.labelEndInset = 0,
    super.key,
  });
  final NavigationDestination destination;
  final bool selected;
  final VoidCallback onTap;
  final Duration duration;
  final Color iconColor;
  final Color selectedIconColor;
  final bool showLabel;

  /// Width of the area holding the icon when [showLabel] is true.
  final double leadingExtent;

  /// Space kept free after the label (room for overlapping neighbours).
  final double labelEndInset;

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
    final destination = widget.destination;
    final pressDuration = widget.duration == Duration.zero
        ? Duration.zero
        : const Duration(milliseconds: 140);

    return Semantics(
      selected: widget.selected,
      button: true,
      label: destination.label,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: destination.label,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: _setPressed,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            child: SizedBox.expand(
              child: IgnorePointer(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: widget.selected ? 1.0 : 0.0),
                  duration: widget.duration,
                  curve: Curves.easeOutBack,
                  builder: (context, v, _) {
                    final t = v.clamp(0.0, 1.0);
                    final icon = AnimatedScale(
                      scale: _pressed ? .86 : 1,
                      duration: pressDuration,
                      curve: Curves.easeOut,
                      child: Transform.scale(
                        scale: 1 + .1 * v,
                        child: IconTheme(
                          data: IconThemeData(
                            size: 24,
                            color: Color.lerp(
                              widget.iconColor,
                              widget.selectedIconColor,
                              t,
                            ),
                          ),
                          child: destination.icon,
                        ),
                      ),
                    );

                    if (!widget.showLabel) return Center(child: icon);

                    return Stack(
                      children: [
                        Positioned(
                          left: 0,
                          top: 0,
                          bottom: 0,
                          width: widget.leadingExtent,
                          child: Center(child: icon),
                        ),
                        if (t > 0)
                          Positioned(
                            left: widget.leadingExtent,
                            right: widget.labelEndInset,
                            top: 0,
                            bottom: 0,
                            child: ClipRect(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Opacity(
                                  opacity: t,
                                  child: Transform.translate(
                                    offset: Offset(-10 * (1 - t), 0),
                                    child: Text(
                                      destination.label,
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
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
