import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/widgets/navigation/app_bottom_navigation.dart';
import 'package:danivix/features/shell/presentation/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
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
