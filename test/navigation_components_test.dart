import 'dart:ui' show PointerDeviceKind;

import 'package:danivix/app/router/app_router.dart';
import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/widgets/feedback/primary_toast.dart';
import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:danivix/core/widgets/navigation/app_bottom_navigation.dart';
import 'package:danivix/core/widgets/navigation/navigation_dock_item.dart';
import 'package:danivix/features/shell/presentation/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('all destinations expand smoothly during rapid selection', (
    tester,
  ) async {
    await _setViewport(tester, const Size(390, 800));
    var selected = 0;
    await tester.pumpWidget(
      _NavigationHarness(onSelected: (index) => selected = index),
    );
    await tester.pumpAndSettle();

    Rect region(int index) =>
        tester.getRect(find.byKey(ValueKey('dock-hit-$index')));
    final inactiveWidth = region(2).width;
    expect(region(0).width, greaterThan(inactiveWidth));

    await tester.tap(find.byTooltip('Communities'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 125));
    expect(region(2).width, greaterThan(inactiveWidth));

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(selected, 3);
    expect(region(3).width, greaterThan(region(2).width));
    expect(find.text('Profile'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping dock icons navigates through shell branches', (
    tester,
  ) async {
    await _setViewport(tester, const Size(390, 800));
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

  testWidgets('all four route paths synchronize from a deep link', (
    tester,
  ) async {
    await _setViewport(tester, const Size(390, 800));
    final router = GoRouter(
      initialLocation: '/profile',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, shell) => Scaffold(
            body: shell,
            bottomNavigationBar: DanivixNavigationBar(
              selectedIndex: shell.currentIndex,
              onDestinationSelected: shell.goBranch,
              destinations: AppShell.destinations,
            ),
          ),
          branches: [
            for (final path in ['/', '/stories', '/community', '/profile'])
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: path,
                    builder: (_, _) => Center(child: Text('Route $path')),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    );
    await tester.pumpAndSettle();

    expect(router.routeInformationProvider.value.uri.path, '/profile');
    expect(find.text('Profile'), findsOneWidget);

    for (final entry in {
      'Home': '/',
      'Stories': '/stories',
      'Communities': '/community',
      'Profile': '/profile',
    }.entries) {
      await tester.tap(find.byTooltip(entry.key));
      await tester.pumpAndSettle();
      expect(router.routeInformationProvider.value.uri.path, entry.value);
      expect(find.text('Route ${entry.value}'), findsOneWidget);
    }
  });

  testWidgets('guest shell retains public destinations and hides Profile', (
    tester,
  ) async {
    await _setViewport(tester, const Size(320, 700));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: AppShell(index: 0, onSelect: (_) {}, child: const SizedBox()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byTooltip('Home'), findsOneWidget);
    expect(find.byTooltip('Stories'), findsOneWidget);
    expect(find.byTooltip('Communities'), findsOneWidget);
    expect(find.byTooltip('Profile'), findsNothing);
  });

  testWidgets('narrow scaled layout keeps four accessible targets', (
    tester,
  ) async {
    await _setViewport(tester, const Size(320, 700));
    await tester.pumpWidget(
      _NavigationHarness(
        textScaler: const TextScaler.linear(1.8),
        disableAnimations: true,
      ),
    );
    await tester.pumpAndSettle();

    final capsule = find.byKey(const ValueKey('bottom-navigation-capsule'));
    expect(tester.getSize(capsule).width, lessThanOrEqualTo(288));
    for (var index = 0; index < 4; index++) {
      final size = tester.getSize(find.byKey(ValueKey('dock-hit-$index')));
      expect(size.width, greaterThanOrEqualTo(AppSizes.minTouchTarget));
      expect(size.height, greaterThanOrEqualTo(AppSizes.minTouchTarget));
    }
    await tester.tap(find.byTooltip('Communities'));
    await tester.pump();
    expect(find.text('Community'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('large layouts center the capsule at its maximum width', (
    tester,
  ) async {
    await _setViewport(tester, const Size(900, 800));
    await tester.pumpWidget(const _NavigationHarness());
    await tester.pumpAndSettle();

    final capsule = find.byKey(const ValueKey('bottom-navigation-capsule'));
    expect(tester.getSize(capsule).width, AppNavigation.maxWidth);
    expect(tester.getCenter(capsule).dx, closeTo(450, .01));
  });

  for (final theme in [AppTheme.light, AppTheme.dark]) {
    testWidgets('capsule uses ${theme.brightness.name} theme colors', (
      tester,
    ) async {
      await tester.pumpWidget(_NavigationHarness(theme: theme));
      await tester.pumpAndSettle();

      final material = tester.widget<Material>(
        find.byWidgetPredicate(
          (widget) => widget is Material && widget.shape is StadiumBorder,
        ),
      );
      expect(material.color, theme.colorScheme.surface);
      final active = tester.widget<NavigationDockItem>(
        find.byType(NavigationDockItem).first,
      );
      final colors = theme.extension<AppThemeColors>()!;
      expect(active.selectedBackground, colors.primaryButton);
      expect(active.selectedIconColor, colors.onPrimaryButton);
      expect(active.iconColor, colors.secondaryText);
    });
  }

  testWidgets('safe area clears content and keyboard hides the dock', (
    tester,
  ) async {
    await _setViewport(tester, const Size(390, 800));
    Future<void> pumpWithInsets(EdgeInsets viewInsets) => tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MediaQuery(
          data: MediaQueryData(
            padding: const EdgeInsets.only(bottom: 24),
            viewInsets: viewInsets,
          ),
          child: Scaffold(
            body: const ColoredBox(
              key: ValueKey('page-content'),
              color: Colors.transparent,
            ),
            bottomNavigationBar: DanivixNavigationBar(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              destinations: AppShell.destinations,
            ),
          ),
        ),
      ),
    );

    await pumpWithInsets(EdgeInsets.zero);
    await tester.pumpAndSettle();
    final content = tester.getRect(find.byKey(const ValueKey('page-content')));
    final capsule = tester.getRect(
      find.byKey(const ValueKey('bottom-navigation-capsule')),
    );
    expect(content.bottom, lessThanOrEqualTo(capsule.top));

    await pumpWithInsets(const EdgeInsets.only(bottom: 300));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('bottom-navigation-capsule')),
      findsNothing,
    );
  });

  testWidgets('toast remains above the compact navigation', (tester) async {
    await _setViewport(tester, const Size(390, 800));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    showAppToast(context, message: 'Navigation feedback'),
                child: const Text('Show toast'),
              ),
            ),
            bottomNavigationBar: DanivixNavigationBar(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              destinations: AppShell.destinations,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Show toast'));
    await tester.pumpAndSettle();

    final toast = tester.getRect(
      find.byKey(const ValueKey('app-toast-information')),
    );
    final capsule = tester.getRect(
      find.byKey(const ValueKey('bottom-navigation-capsule')),
    );
    expect(toast.bottom, lessThanOrEqualTo(capsule.top));
  });

  testWidgets('destination semantics expose labels and selected state', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const _NavigationHarness());
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.bySemanticsLabel('Home')),
      matchesSemantics(
        label: 'Home',
        isButton: true,
        hasSelectedState: true,
        isSelected: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Communities')),
      matchesSemantics(
        label: 'Communities',
        isButton: true,
        hasSelectedState: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });
}

Future<void> _setViewport(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

class _NavigationHarness extends StatefulWidget {
  const _NavigationHarness({
    this.theme,
    this.textScaler = TextScaler.noScaling,
    this.disableAnimations = false,
    this.onSelected,
  });

  final ThemeData? theme;
  final TextScaler textScaler;
  final bool disableAnimations;
  final ValueChanged<int>? onSelected;

  @override
  State<_NavigationHarness> createState() => _NavigationHarnessState();
}

class _NavigationHarnessState extends State<_NavigationHarness> {
  var selected = 0;

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: widget.theme ?? AppTheme.light,
    builder: (context, child) {
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: media.copyWith(
          textScaler: widget.textScaler,
          disableAnimations: widget.disableAnimations,
        ),
        child: child!,
      );
    },
    home: Scaffold(
      body: const SizedBox.expand(),
      bottomNavigationBar: DanivixNavigationBar(
        selectedIndex: selected,
        onDestinationSelected: (index) {
          setState(() => selected = index);
          widget.onSelected?.call(index);
        },
        destinations: AppShell.destinations,
      ),
    ),
  );
}
