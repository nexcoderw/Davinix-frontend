import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/widgets/controls/app_button.dart';
import 'package:danivix/core/widgets/controls/app_search_field.dart';
import 'package:danivix/core/widgets/controls/app_text_field.dart';
import 'package:danivix/core/widgets/feedback/primary_toast.dart';
import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('shared buttons', () {
    testWidgets('render every variant with accessible states', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Column(
              children: [
                AppButton(label: 'Primary', onPressed: () {}),
                AppButton(
                  label: 'Secondary',
                  variant: AppButtonVariant.secondary,
                  selected: true,
                  onPressed: () {},
                ),
                AppButton(
                  label: 'Tertiary',
                  variant: AppButtonVariant.tertiary,
                  onPressed: () {},
                ),
                AppButton(
                  label: 'Delete',
                  variant: AppButtonVariant.destructive,
                  onPressed: () {},
                ),
                const AppButton(label: 'Disabled', onPressed: null),
                AppIconButton(
                  icon: AppIcons.favoriteBorder,
                  tooltip: 'Like story',
                  selected: true,
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.byType(ElevatedButton), findsNWidgets(3));
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
      expect(tester.getSize(find.byTooltip('Like story')).height, 48);
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Disabled'),
            )
            .onPressed,
        isNull,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('loading preserves button dimensions and prevents submission', (
      tester,
    ) async {
      Future<void> pump(bool loading) => tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: PrimaryButton(
                label: 'Continue reading',
                loading: loading,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      await pump(false);
      final normalSize = tester.getSize(find.byType(ElevatedButton));
      await pump(true);
      final loadingSize = tester.getSize(find.byType(ElevatedButton));

      expect(loadingSize, normalSize);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed,
        isNull,
      );
    });
  });

  group('shared fields', () {
    testWidgets('uses compact accessible sizing and clear validation', (
      tester,
    ) async {
      final controller = TextEditingController();
      final form = GlobalKey<FormState>();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Form(
              key: form,
              child: AppTextField(
                controller: controller,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                validator: (value) => value?.contains('@') == true
                    ? null
                    : 'Enter a valid email address.',
              ),
            ),
          ),
        ),
      );

      expect(tester.getSize(find.byType(TextFormField)).height, 56);
      form.currentState!.validate();
      await tester.pump();
      expect(find.text('Enter a valid email address.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('search field reports changes and clears predictably', (
      tester,
    ) async {
      final controller = TextEditingController(text: 'stories');
      final changes = <String>[];
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: Scaffold(
            body: AppSearchField(
              controller: controller,
              onChanged: changes.add,
            ),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(changes, ['']);
    });
  });

  group('central toast feedback', () {
    testWidgets('renders all semantic variants in light and dark themes', (
      tester,
    ) async {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        for (final variant in AppToastVariant.values) {
          await _pumpToastHost(tester, theme);
          final context = tester.element(find.text('Show toast'));
          showAppToast(
            context,
            title: variant.name,
            message: 'A readable ${variant.name} message.',
            variant: variant,
          );
          await tester.pumpAndSettle();

          expect(
            find.byKey(ValueKey('app-toast-${variant.name}')),
            findsOneWidget,
          );
          expect(find.text(variant.name), findsOneWidget);
          expect(find.byType(AppIcon), findsWidgets);
          expect(tester.takeException(), isNull);

          await tester.tap(find.byTooltip('Dismiss notification'));
          await tester.pumpAndSettle();
          expect(find.byType(PrimaryToast), findsNothing);
        }
      }
    });

    testWidgets('deduplicates repeats and replaces consecutive messages', (
      tester,
    ) async {
      await _pumpToastHost(tester, AppTheme.light);
      final context = tester.element(find.text('Show toast'));
      for (var index = 0; index < 2; index++) {
        showAppToast(
          context,
          message: 'Connection restored.',
          variant: AppToastVariant.success,
        );
      }
      await tester.pumpAndSettle();
      expect(find.byType(PrimaryToast), findsOneWidget);

      showAppToast(
        context,
        message: 'A newer message.',
        variant: AppToastVariant.information,
      );
      await tester.pumpAndSettle();
      expect(find.byType(PrimaryToast), findsOneWidget);
      expect(find.text('A newer message.'), findsOneWidget);
      expect(find.text('Connection restored.'), findsNothing);

      await tester.tap(find.byTooltip('Dismiss notification'));
      await tester.pumpAndSettle();
    });

    testWidgets('fits narrow screens and honors reduced motion', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: const TextScaler.linear(1.8),
            ),
            child: child!,
          ),
          home: const Scaffold(body: Center(child: Text('Show toast'))),
        ),
      );
      final context = tester.element(find.text('Show toast'));
      showAppToast(
        context,
        message:
            'This longer notification remains readable on a narrow screen.',
        variant: AppToastVariant.warning,
      );
      await tester.pump();

      expect(find.byType(PrimaryToast), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Dismiss notification'));
      await tester.pumpAndSettle();
    });
  });
}

Future<void> _pumpToastHost(WidgetTester tester, ThemeData theme) =>
    tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: const Scaffold(body: Center(child: Text('Show toast'))),
      ),
    );
