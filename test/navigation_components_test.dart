import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/widgets/navigation/app_bottom_navigation.dart';
import 'package:danivix/features/shell/presentation/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
