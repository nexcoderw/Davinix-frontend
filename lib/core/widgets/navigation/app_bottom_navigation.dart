import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../app/theme/app_theme.dart';
import 'navigation_dock_item.dart';

/// A floating frosted-glass dock with a liquid pill that stretches and
/// squashes as it travels between destinations.
class DanivixNavigationBar extends StatefulWidget {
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
  State<DanivixNavigationBar> createState() => _DanivixNavigationBarState();
}

class _DanivixNavigationBarState extends State<DanivixNavigationBar>
    with SingleTickerProviderStateMixin {
  // The leading edge travels fast, the trailing edge lags behind. The
  // difference in timing is what creates the liquid stretch.
  static const _fast = Curves.easeOutCubic;
  static const _slow = Interval(.18, 1, curve: Curves.easeOutCubic);

  late final AnimationController _controller;
  late double _leadFrom;
  late double _trailFrom;
  late double _leadTo;
  late double _trailTo;
  bool _forward = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppNavigation.travel,
      value: 1,
    );
    _leadFrom = _leadTo = widget.selectedIndex.toDouble();
    _trailFrom = _trailTo = widget.selectedIndex + 1.0;
  }

  @override
  void didUpdateWidget(covariant DanivixNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex == widget.selectedIndex) return;

    // Start from wherever the pill currently is, so rapid taps stay smooth.
    final t = _controller.value;
    final currentLead = _lead(t);
    final currentTrail = _trail(t);

    _leadFrom = currentLead;
    _trailFrom = currentTrail;
    _leadTo = widget.selectedIndex.toDouble();
    _trailTo = widget.selectedIndex + 1.0;
    _forward = widget.selectedIndex > oldWidget.selectedIndex;

    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward(from: 0);
    }
  }

  double _lerp(double a, double b, double t) => a + (b - a) * t;

  double _lead(double t) =>
      _lerp(_leadFrom, _leadTo, (_forward ? _slow : _fast).transform(t));

  double _trail(double t) =>
      _lerp(_trailFrom, _trailTo, (_forward ? _fast : _slow).transform(t));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index != widget.selectedIndex) {
      HapticFeedback.selectionClick();
    }
    widget.onDestinationSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final itemDuration = reduceMotion ? Duration.zero : AppMotion.standard;
    final count = widget.destinations.length;
    final height = math.max(
      AppNavigation.height,
      AppNavigation.iconSlot +
          MediaQuery.textScalerOf(context).scale(AppNavigation.labelSize) +
          AppSpacing.md,
    );
    final pillRadius = AppNavigation.dockRadius - AppNavigation.pillInset;
    final pillStart = Color.lerp(colors.primary, colors.secondary, .55)!;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.sm,
          bottom: AppSpacing.sm,
        ),
        child: LayoutBuilder(
          builder: (context, bounds) {
            final minWidth = count * AppSizes.minTouchTarget + AppSpacing.lg;
            final width = math.max(
              math.min(
                bounds.maxWidth - AppSpacing.lg * 2,
                AppNavigation.maxWidth,
              ),
              math.min(bounds.maxWidth, minWidth),
            );

            return Center(
              heightFactor: 1,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
                duration: reduceMotion ? Duration.zero : AppNavigation.entrance,
                curve: Curves.easeOutCubic,
                builder: (context, v, child) => Opacity(
                  opacity: v.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 28 * (1 - v)),
                    child: child,
                  ),
                ),
                child: SizedBox(
                  width: width,
                  height: height,
                  child: DecoratedBox(
                    key: const ValueKey('bottom-navigation-capsule'),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        AppNavigation.dockRadius,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colors.primary.withValues(alpha: .20),
                          blurRadius: 32,
                          offset: const Offset(0, 14),
                        ),
                        BoxShadow(
                          color: Colors.black.withValues(alpha: .08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                        AppNavigation.dockRadius,
                      ),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.surface.withValues(alpha: .84),
                            borderRadius: BorderRadius.circular(
                              AppNavigation.dockRadius,
                            ),
                            border: Border.all(
                              color: colors.primary.withValues(alpha: .14),
                            ),
                          ),
                          child: LayoutBuilder(
                            builder: (context, inner) {
                              final slot = inner.maxWidth / count;
                              return Stack(
                                children: [
                                  AnimatedBuilder(
                                    animation: _controller,
                                    builder: (context, _) {
                                      final t = _controller.value;
                                      final lead = _lead(t);
                                      final trail = _trail(t);
                                      // While stretching, the pill gets a
                                      // little thinner, like liquid.
                                      final stretch = ((trail - lead) - 1)
                                          .clamp(0.0, 2.0);
                                      final vInset =
                                          AppNavigation.pillInset +
                                          stretch * 3.0;
                                      return PositionedDirectional(
                                        start:
                                            lead * slot +
                                            AppNavigation.pillInset,
                                        top: vInset,
                                        width:
                                            (trail - lead) * slot -
                                            AppNavigation.pillInset * 2,
                                        height: height - vInset * 2 - 2,
                                        child: IgnorePointer(
                                          child: DecoratedBox(
                                            key: const ValueKey(
                                              'navigation-bookmark',
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    pillRadius,
                                                  ),
                                              gradient: LinearGradient(
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                                colors: [
                                                  pillStart,
                                                  colors.primary,
                                                ],
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: colors.primary
                                                      .withValues(alpha: .38),
                                                  blurRadius: 14,
                                                  spreadRadius: -2,
                                                  offset: const Offset(0, 5),
                                                ),
                                              ],
                                            ),
                                            // Soft glossy highlight on top.
                                            child: DecoratedBox(
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      pillRadius,
                                                    ),
                                                gradient: LinearGradient(
                                                  begin: Alignment.topCenter,
                                                  end: const Alignment(0, .15),
                                                  colors: [
                                                    Colors.white.withValues(
                                                      alpha: .24,
                                                    ),
                                                    Colors.white.withValues(
                                                      alpha: 0,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: List.generate(
                                      count,
                                      (index) => Expanded(
                                        child: NavigationDockItem(
                                          destination:
                                              widget.destinations[index],
                                          selected:
                                              index == widget.selectedIndex,
                                          onTap: () => _select(index),
                                          duration: itemDuration,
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
              ),
            );
          },
        ),
      ),
    );
  }
}
