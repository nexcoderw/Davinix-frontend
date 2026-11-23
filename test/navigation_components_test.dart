import 'package:danivix/app/theme/app_theme.dart';
import 'dart:ui' show PointerDeviceKind;
import 'package:danivix/app/router/app_router.dart';
import 'package:danivix/core/widgets/navigation/app_bottom_navigation.dart';
import 'package:danivix/features/shell/presentation/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:danivix/core/widgets/icons/app_icon.dart';

void main() {
  testWidgets(
    'active pill grows with its label and hit regions do not overlap',
    (tester) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      int selected = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              bottomNavigationBar: DanivixNavigationBar(
                selectedIndex: selected,
                onDestinationSelected: (index) =>
                    setState(() => selected = index),
                destinations: AppShell.destinations,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      Rect region(int index) =>
          tester.getRect(find.byKey(ValueKey('dock-hit-$index')));
      final homeWidth = region(0).width;
      // Visual children ignore pointers; the full tab handles this coordinate.
      await tester.tapAt(
        tester.getCenter(
          find.descendant(
            of: find.byTooltip('Communities'),
            matching: find.byType(AppIcon),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(selected, 2);
      expect(region(2).width, greaterThan(homeWidth));
      for (var index = 0; index < 3; index++) {
        expect(
          region(index + 1).left - region(index).right,
          closeTo(AppNavigation.gap, .01),
        );
        expect(region(index).width, greaterThanOrEqualTo(48));
      }
      // A tap at a tab's trailing edge must not be stolen by its neighbour.
      await tester.tapAt(Offset(region(1).right - 2, region(1).center.dy));
      await tester.pumpAndSettle();
      expect(selected, 1);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('tapping dock icons navigates through shell branches', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final router = GoRouter(
      redirect: (context, state) => resolveAuthRedirect(
        path: state.uri.path,
        readSession: () async => throw Exception('Storage unavailable'),
      ),
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => AppShell(
            index: shell.currentIndex,
            onSelect: shell.goBranch,
            child: shell,
          ),
          branches: [
            for (final path in ['/', '/stories', '/community'])
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: path,
                    builder: (_, _) => Center(child: Text('Page $path')),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
      for (final entry in {
        'Stories': '/stories',
        'Communities': '/community',
        'Home': '/',
      }.entries) {
        final icon = find.descendant(
          of: find.byTooltip(entry.key),
          matching: find.byType(AppIcon),
        );
        await tester.tapAt(tester.getCenter(icon), kind: kind);
        await tester.pumpAndSettle();
        expect(router.routeInformationProvider.value.uri.path, entry.value);
        expect(find.text('Page ${entry.value}'), findsOneWidget);
      }
    }
  });
  testWidgets('bookmark travels to the selected destination', (tester) async {
    int selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            bottomNavigationBar: DanivixNavigationBar(
              selectedIndex: selected,
              onDestinationSelected: (index) =>
                  setState(() => selected = index),
              destinations: AppShell.destinations,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bookmark = find.byKey(const ValueKey('navigation-bookmark'));
    final initial = tester.getTopLeft(bookmark).dx;
    await tester.tap(find.byTooltip('Stories'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final halfway = tester.getTopLeft(bookmark).dx;
    await tester.pumpAndSettle();
    expect(selected, 1);
    expect(halfway, greaterThan(initial));
    expect(tester.getTopLeft(bookmark).dx, greaterThan(halfway));
    expect(tester.takeException(), isNull);
  });
  testWidgets('guest navigation hides profile and centers a compact capsule', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: AppShell(index: 0, onSelect: (_) {}, child: const SizedBox()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byTooltip('Profile'), findsNothing);
    expect(find.byTooltip('Communities'), findsOneWidget);
    final capsule = find.byKey(const ValueKey('bottom-navigation-capsule'));
    // The dock can expand beyond 70% to accommodate its current tab layout.
    expect(tester.getSize(capsule).width, inInclusiveRange(224, 320));
    expect(tester.getSize(capsule).height, closeTo(80, .1));
    expect(tester.getCenter(capsule).dx, closeTo(160, .1));
  });
  testWidgets('capsule navigation works at narrow widths with reduced motion', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    int selected = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: const MediaQueryData(
            disableAnimations: true,
            textScaler: TextScaler.linear(1.5),
          ),
          child: Scaffold(
            bottomNavigationBar: DanivixNavigationBar(
              selectedIndex: 0,
              onDestinationSelected: (index) => selected = index,
              destinations: AppShell.destinations,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Communities'));
    expect(selected, 2);
    expect(tester.takeException(), isNull);
  });
}
