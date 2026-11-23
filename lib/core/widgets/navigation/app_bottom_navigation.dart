import 'dart:math' as math;
import 'dart:ui' show ImageFilter;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../app/theme/app_theme.dart';
import 'navigation_dock_item.dart';

/// The four dock designs from the reference.
enum DockStyle { blob, expanded, bubbles, ring }

class DanivixNavigationBar extends StatefulWidget {
  const DanivixNavigationBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
    required this.destinations,
    this.style = DockStyle.expanded,
    super.key,
  });
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final List<NavigationDestination> destinations;
  final DockStyle style;

  @override
  State<DanivixNavigationBar> createState() => _DanivixNavigationBarState();
}

class _DanivixNavigationBarState extends State<DanivixNavigationBar>
    with SingleTickerProviderStateMixin {
  /// Drives the white arc in the ring style.
  late final AnimationController _arc = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );

  @override
  void initState() {
    super.initState();
    _arc.forward();
  }

  @override
  void didUpdateWidget(covariant DanivixNavigationBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _arc.value = 1;
      } else {
        _arc.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _arc.dispose();
    super.dispose();
  }

  void _select(int index) {
    if (index != widget.selectedIndex) HapticFeedback.selectionClick();
    widget.onDestinationSelected(index);
  }

  double _activeLabelWidth(BuildContext context) {
    final d = widget.destinations[widget.selectedIndex];
    final painter = TextPainter(
      text: TextSpan(text: d.label, style: dockLabelStyle(context)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    final travel = reduce ? Duration.zero : AppNavigation.travel;
    final fast = reduce ? Duration.zero : AppMotion.standard;
    final count = widget.destinations.length;
    final labelWidth = widget.style == DockStyle.expanded
        ? _activeLabelWidth(context)
        : 0.0;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.only(
          top: AppSpacing.sm,
          bottom: AppSpacing.sm,
        ),
        child: LayoutBuilder(
          builder: (context, bounds) {
            final available = math.max(
              0.0,
              bounds.maxWidth - AppSpacing.xs * 2,
            );
            final m = _measure(widget.style, count, available, labelWidth);
            final path = _dockPath(widget.style, m.width, m.height, count);

            return Center(
              heightFactor: 1,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: reduce ? 1 : 0, end: 1),
                duration: reduce ? Duration.zero : AppNavigation.entrance,
                curve: Curves.easeOutCubic,
                builder: (context, v, child) => Opacity(
                  opacity: v.clamp(0.0, 1.0),
                  child: Transform.translate(
                    offset: Offset(0, 28 * (1 - v)),
                    child: child,
                  ),
                ),
                child: SizedBox(
                  key: const ValueKey('bottom-navigation-capsule'),
                  width: m.width,
                  height: m.height,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(painter: _ShadowPainter(path)),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ClipPath(
                            clipper: _PathClipper(path),
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                              child: CustomPaint(painter: _GlassPainter(path)),
                            ),
                          ),
                        ),
                      ),
                      ..._layers(m, travel, fast),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _layers(_Metrics m, Duration travel, Duration fast) {
    final count = widget.destinations.length;
    final sel = widget.selectedIndex;
    const pad = AppNavigation.pad;
    const curve = Curves.easeOutCubic;

    Widget item(
      int i, {
      Color selectedColor = Colors.white,
      bool label = false,
    }) {
      return NavigationDockItem(
        destination: widget.destinations[i],
        selected: i == sel,
        onTap: () => _select(i),
        duration: fast,
        selectedIconColor: selectedColor,
        showLabel: label,
        leadingExtent: m.circle,
        labelEndInset: AppSpacing.xs,
      );
    }

    switch (widget.style) {
      // Row 1: connected bubbles, a frosted disc slides inside.
      case DockStyle.blob:
        final r = m.height / 2;
        final s = AppNavigation.neckRatio * r;
        final disc = m.height * .8;
        double cx(int i) => r + s * i;
        return [
          AnimatedPositioned(
            key: const ValueKey('navigation-bookmark'),
            duration: travel,
            curve: curve,
            left: cx(sel) - disc / 2,
            top: (m.height - disc) / 2,
            width: disc,
            height: disc,
            child: const IgnorePointer(child: _GlassDisc()),
          ),
          for (var i = 0; i < count; i++)
            Positioned(
              left: math.max(0.0, cx(i) - s / 2),
              width: math.min(s, m.width - math.max(0.0, cx(i) - s / 2)),
              top: 0,
              bottom: 0,
              child: item(i),
            ),
        ];

      // Row 3 (white disc) and row 4 (violet disc with arc).
      case DockStyle.bubbles:
      case DockStyle.ring:
        final ring = widget.style == DockStyle.ring;
        double left(int i) => pad + i * (m.circle + AppNavigation.gap);
        return [
          for (var i = 0; i < count; i++)
            Positioned(
              left: left(i),
              top: pad,
              width: m.circle,
              height: m.circle,
              child: const IgnorePointer(child: _Bubble()),
            ),
          AnimatedPositioned(
            key: const ValueKey('navigation-bookmark'),
            duration: travel,
            curve: curve,
            left: left(sel),
            top: pad,
            width: m.circle,
            height: m.circle,
            child: IgnorePointer(
              child: ring
                  ? _RingIndicator(size: m.circle, progress: _arc)
                  : Center(child: _WhiteDisc(size: m.circle * .8)),
            ),
          ),
          for (var i = 0; i < count; i++)
            Positioned(
              left: left(i) - AppNavigation.gap / 2,
              width: m.circle + AppNavigation.gap,
              top: 0,
              bottom: 0,
              child: item(
                i,
                selectedColor: ring ? Colors.white : AppNavigation.accent,
              ),
            ),
        ];

      // Row 2: the selected item grows into a label pill, others overlap.
      case DockStyle.expanded:
        final lefts = <double>[];
        final widths = <double>[];
        var x = pad;
        for (var i = 0; i < count; i++) {
          final w = i == sel ? m.circle + m.room : m.circle;
          lefts.add(x);
          widths.add(w);
          x += w - AppNavigation.overlap;
        }
        Widget animated(int i, Widget child, {bool hitRegion = false}) =>
            AnimatedPositioned(
              key: hitRegion
                  ? ValueKey('dock-hit-$i')
                  : ValueKey('dock-surface-$i'),
              duration: travel,
              curve: curve,
              left: lefts[i],
              top: pad,
              width:
                  widths[i] -
                  (hitRegion && i < count - 1 ? AppNavigation.overlap : 0),
              height: m.circle,
              child: child,
            );
        return [
          for (var i = 0; i < count; i++)
            animated(
              i,
              IgnorePointer(
                child: _PillBackground(selected: i == sel, duration: fast),
              ),
            ),
          AnimatedPositioned(
            key: const ValueKey('navigation-bookmark'),
            duration: travel,
            curve: curve,
            left: lefts[sel],
            top: pad,
            width: m.circle,
            height: m.circle,
            child: IgnorePointer(child: _VioletDisc(size: m.circle)),
          ),
          for (var i = 0; i < count; i++)
            animated(i, item(i, label: true), hitRegion: true),
        ];
    }
  }
}

// ---------------------------------------------------------------------------
// Layout
// ---------------------------------------------------------------------------

class _Metrics {
  const _Metrics({
    required this.width,
    required this.height,
    required this.circle,
    required this.room,
  });
  final double width;
  final double height;
  final double circle;

  /// Extra width the selected item gets for its label (expanded only).
  final double room;
}

_Metrics _measure(
  DockStyle style,
  int count,
  double available,
  double labelWidth,
) {
  const pad = AppNavigation.pad;
  const circle = AppNavigation.circle;
  final n = math.max(1, count);

  if (style == DockStyle.blob) {
    final units = 2 + AppNavigation.neckRatio * (n - 1);
    final r = math.min(circle / 2 + pad, available / units);
    return _Metrics(width: r * units, height: 2 * r, circle: 2 * r, room: 0);
  }

  if (style == DockStyle.expanded) {
    double base(double c) => pad * 2 + c * n - AppNavigation.overlap * (n - 1);
    var c = circle;
    final minimumCircle = AppSizes.minTouchTarget + AppNavigation.overlap;
    final wanted = labelWidth + AppNavigation.overlap + AppSpacing.md;
    while (base(c) + wanted > available && c > minimumCircle) {
      c -= 2;
    }
    final room = math.max(0.0, math.min(wanted, available - base(c)));
    return _Metrics(
      width: base(c) + room,
      height: c + pad * 2,
      circle: c,
      room: room,
    );
  }

  double widthFor(double c) => pad * 2 + c * n + AppNavigation.gap * (n - 1);
  var c = circle;
  while (widthFor(c) > available && c > 40) {
    c -= 2;
  }
  return _Metrics(
    width: math.min(widthFor(c), available),
    height: c + pad * 2,
    circle: c,
    room: 0,
  );
}

Path _dockPath(DockStyle style, double width, double height, int count) {
  if (style != DockStyle.blob || count < 2) {
    return Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, width, height),
        Radius.circular(height / 2),
      ),
    );
  }
  return _blobPath(width, height, count);
}

/// Circles joined by smooth, concave necks (row 1). Each neck is a large arc
/// that touches both neighbouring circles tangentially.
Path _blobPath(double width, double height, int n) {
  final r = height / 2;
  final s = (width - 2 * r) / (n - 1); // distance between circle centres
  final cy = r;
  final half = s / 2;
  final neck = r * .72; // half-height at the narrowest point
  final bigR = (neck * neck + half * half - r * r) / (2 * (r - neck));
  final h = neck + bigR; // neck arc centre sits h above / below the axis
  final phi = math.atan2(h, half);

  double cx(int i) => r + s * i;
  Rect circle(int i) => Rect.fromCircle(center: Offset(cx(i), cy), radius: r);
  Rect topNeck(int i) =>
      Rect.fromCircle(center: Offset(cx(i) + half, cy - h), radius: bigR);
  Rect bottomNeck(int i) =>
      Rect.fromCircle(center: Offset(cx(i) + half, cy + h), radius: bigR);

  final path = Path();

  // Top edge, left to right.
  path.arcTo(circle(0), math.pi, math.pi - phi, true);
  for (var i = 0; i < n - 1; i++) {
    path.arcTo(topNeck(i), math.pi - phi, 2 * phi - math.pi, false);
    final last = i + 1 == n - 1;
    path.arcTo(
      circle(i + 1),
      phi - math.pi,
      last ? 2 * math.pi - 2 * phi : math.pi - 2 * phi,
      false,
    );
  }

  // Bottom edge, right to left.
  for (var i = n - 2; i >= 0; i--) {
    path.arcTo(bottomNeck(i), -phi, 2 * phi - math.pi, false);
    path.arcTo(
      circle(i),
      phi,
      i == 0 ? math.pi - phi : math.pi - 2 * phi,
      false,
    );
  }
  return path..close();
}

// ---------------------------------------------------------------------------
// Painters
// ---------------------------------------------------------------------------

class _PathClipper extends CustomClipper<Path> {
  const _PathClipper(this.path);
  final Path path;
  @override
  Path getClip(Size size) => path;
  @override
  bool shouldReclip(covariant _PathClipper oldClipper) => true;
}

/// Soft shadow drawn only outside the dock so it never muddies the glass.
class _ShadowPainter extends CustomPainter {
  _ShadowPainter(this.path);
  final Path path;

  @override
  void paint(Canvas canvas, Size size) {
    final outside = Path.combine(
      PathOperation.difference,
      Path()
        ..addRect(Rect.fromLTWH(-80, -80, size.width + 160, size.height + 200)),
      path,
    );
    canvas.save();
    canvas.clipPath(outside);
    canvas.drawPath(
      path.shift(const Offset(0, 12)),
      Paint()
        ..color = const Color(0x59000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18),
    );
    canvas.drawPath(
      path.shift(const Offset(0, 6)),
      Paint()
        ..color = AppNavigation.accent.withValues(alpha: .16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 26),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ShadowPainter oldDelegate) => true;
}

/// Dark tint, a diagonal sheen and a thin light border.
class _GlassPainter extends CustomPainter {
  _GlassPainter(this.path);
  final Path path;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawPath(path, Paint()..color = const Color(0x701C1932));
    canvas.drawPath(
      path,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x1AFFFFFF), Color(0x08FFFFFF)],
        ).createShader(rect),
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x4DFFFFFF), Color(0x12FFFFFF), Color(0x33FFFFFF)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _GlassPainter oldDelegate) => true;
}

/// White arc that draws itself over the top of the selected disc (ring).
class _ArcPainter extends CustomPainter {
  _ArcPainter(this.progress) : super(repaint: progress);
  final Animation<double> progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = const Interval(
      .3,
      1,
      curve: Curves.easeOutCubic,
    ).transform(progress.value);
    if (t <= 0) return;
    const span = 2.1; // radians, roughly 120 degrees
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.width / 2 - 2.5,
    );
    canvas.drawArc(
      rect,
      -math.pi / 2 - span / 2,
      span * t,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _ArcPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

// ---------------------------------------------------------------------------
// Small pieces
// ---------------------------------------------------------------------------

/// Frosted circle behind every destination (bubbles / ring).
class _Bubble extends StatelessWidget {
  const _Bubble();
  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Color(0x14FFFFFF),
      border: Border.fromBorderSide(BorderSide(color: Color(0x1FFFFFFF))),
    ),
  );
}

/// Frosted stadium behind an item (a circle while narrow, a pill when selected).
class _PillBackground extends StatelessWidget {
  const _PillBackground({required this.selected, required this.duration});
  final bool selected;
  final Duration duration;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: duration,
    curve: Curves.easeOutCubic,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadii.pill),
      color: Colors.white.withValues(alpha: selected ? .10 : .08),
      border: Border.all(
        color: Colors.white.withValues(alpha: selected ? .20 : .14),
      ),
    ),
  );
}

class _WhiteDisc extends StatelessWidget {
  const _WhiteDisc({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .28),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    ),
  );
}

class _VioletDisc extends StatelessWidget {
  const _VioletDisc({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-.35, -.45),
          radius: 1.0,
          colors: [Color(0xFF7A4DFF), AppNavigation.accent],
        ),
        boxShadow: [
          BoxShadow(
            color: AppNavigation.accent.withValues(alpha: .6),
            blurRadius: 20,
            spreadRadius: -2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
    ),
  );
}

class _RingIndicator extends StatelessWidget {
  const _RingIndicator({required this.size, required this.progress});
  final double size;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Center(child: _VioletDisc(size: size * .92)),
      Positioned.fill(child: CustomPaint(painter: _ArcPainter(progress))),
    ],
  );
}

/// Light frosted disc used in the blob style.
class _GlassDisc extends StatelessWidget {
  const _GlassDisc();
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0x4DFFFFFF), Color(0x26FFFFFF)],
      ),
      border: Border.all(color: const Color(0x4DFFFFFF)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .18),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ],
    ),
  );
}
