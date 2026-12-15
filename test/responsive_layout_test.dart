import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/widgets/layouts/responsive_layout.dart';
import 'package:danivix/features/shell/presentation/app_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('central breakpoints classify every supported viewport', () {
    expect(AppBreakpoints.viewportFor(320), AppViewport.compact);
    expect(AppBreakpoints.viewportFor(375), AppViewport.mobile);
    expect(AppBreakpoints.viewportFor(599), AppViewport.mobile);
    expect(AppBreakpoints.viewportFor(600), AppViewport.largeMobile);
    expect(AppBreakpoints.viewportFor(768), AppViewport.tablet);
    expect(AppBreakpoints.viewportFor(1024), AppViewport.desktop);
    expect(AppBreakpoints.viewportFor(1440), AppViewport.largeDesktop);
    expect(AppResponsive.useNavigationRail(1024), isTrue);
    expect(AppResponsive.useNavigationRail(1023), isFalse);
  });

  test(
    'responsive page padding grows without exceeding the content rhythm',
    () {
      expect(AppResponsive.horizontalPadding(320), AppSpacing.md);
      expect(AppResponsive.horizontalPadding(390), AppSpacing.ml);
      expect(AppResponsive.horizontalPadding(768), AppSpacing.xl);
      expect(AppResponsive.horizontalPadding(1440), 48);
    },
  );

  testWidgets('desktop shell uses one navigation rail and no bottom dock', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: AppShell(index: 0, onSelect: _ignore, child: const SizedBox()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('desktop-navigation-rail')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('bottom-navigation-capsule')),
      findsNothing,
    );
    expect(find.byTooltip('Home'), findsOneWidget);
    expect(find.byTooltip('Stories'), findsOneWidget);
    expect(find.byTooltip('Communities'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('constrained content remains bounded on a wide window', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark,
        home: const AppConstrainedContent(
          maxWidth: AppResponsive.accountMaxWidth,
          child: ColoredBox(
            key: ValueKey('bounded-content'),
            color: AppColors.darkSurface,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.getSize(find.byKey(const ValueKey('bounded-content'))).width,
      AppResponsive.accountMaxWidth,
    );
    expect(tester.takeException(), isNull);
  });
}

void _ignore(int _) {}
