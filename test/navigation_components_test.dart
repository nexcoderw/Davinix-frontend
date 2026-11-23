import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/widgets/navigation/app_bottom_navigation.dart';
import 'package:danivix/features/shell/presentation/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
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
    expect(tester.getSize(capsule).width, closeTo(224, .1));
    expect(tester.getSize(capsule).height, closeTo(56, .1));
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
