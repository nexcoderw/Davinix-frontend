import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/widgets/controls/app_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Danivix themes', () {
    test('use the specified light and dark palettes', () {
      final light = AppTheme.light;
      final dark = AppTheme.dark;
      final lightColors = light.extension<AppThemeColors>()!;
      final darkColors = dark.extension<AppThemeColors>()!;

      expect(light.brightness, Brightness.light);
      expect(light.scaffoldBackgroundColor, const Color(0xFFFAF9FC));
      expect(light.colorScheme.primary, const Color(0xFF542078));
      expect(light.colorScheme.secondary, const Color(0xFF8051AD));
      expect(light.colorScheme.surface, const Color(0xFFFFFFFF));
      expect(light.colorScheme.onSurface, const Color(0xFF211B2E));
      expect(lightColors.secondarySurface, const Color(0xFFF5F0FA));
      expect(lightColors.readingBackground, const Color(0xFFF8F3E9));
      expect(lightColors.readingText, const Color(0xFF302A35));

      expect(dark.brightness, Brightness.dark);
      expect(dark.scaffoldBackgroundColor, const Color(0xFF15111C));
      expect(dark.colorScheme.primary, const Color(0xFFC49AE8));
      expect(dark.colorScheme.surface, const Color(0xFF211B2B));
      expect(dark.colorScheme.onSurface, const Color(0xFFF5F0FA));
      expect(darkColors.primaryButton, const Color(0xFF542078));
      expect(darkColors.onPrimaryButton, Colors.white);
      expect(darkColors.secondarySurface, const Color(0xFF2B2335));
      expect(darkColors.readingBackground, const Color(0xFF1C1822));
      expect(darkColors.readingText, const Color(0xFFEDE7F0));
    });

    test('provides the required Outfit typography hierarchy', () {
      final text = AppTheme.light.textTheme;

      _expectStyle(text.displayLarge, 32, FontWeight.w600);
      _expectStyle(text.headlineLarge, 26, FontWeight.w600);
      _expectStyle(text.headlineMedium, 20, FontWeight.w500);
      _expectStyle(text.titleMedium, 16, FontWeight.w500);
      _expectStyle(text.bodyLarge, 16, FontWeight.w400);
      _expectStyle(text.bodyMedium, 14, FontWeight.w400);
      _expectStyle(text.labelLarge, 14, FontWeight.w500);
      _expectStyle(text.bodySmall, 12, FontWeight.w400);

      for (final style in [
        text.displayLarge,
        text.headlineLarge,
        text.headlineMedium,
        text.titleMedium,
        text.bodyLarge,
        text.bodyMedium,
        text.labelLarge,
        text.bodySmall,
      ]) {
        expect(style?.fontFamily, 'Outfit');
      }
    });

    test('meets WCAG AA contrast for global text and semantic pairs', () {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        final colors = theme.extension<AppThemeColors>()!;
        final background = theme.scaffoldBackgroundColor;
        final surface = theme.colorScheme.surface;

        expect(
          _contrast(colors.primaryText, background),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.secondaryText, background),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.mutedText, background),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.primaryText, surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.readingText, colors.readingBackground),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.onPrimaryButton, colors.primaryButton),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.success, colors.successContainer),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.error, colors.errorContainer),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.warning, colors.warningContainer),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrast(colors.information, colors.informationContainer),
          greaterThanOrEqualTo(4.5),
        );
      }
    });

    test('uses standardized spacing and radii', () {
      expect(
        [
          AppSpacing.space4,
          AppSpacing.space8,
          AppSpacing.space12,
          AppSpacing.space16,
          AppSpacing.space20,
          AppSpacing.space24,
          AppSpacing.space32,
          AppSpacing.space40,
        ],
        [4, 8, 12, 16, 20, 24, 32, 40],
      );
      expect(AppRadii.small, 8);
      expect(AppRadii.input, 12);
      expect(AppRadii.card, 16);
      expect(AppRadii.large, 20);
      expect(AppRadii.pill, 999);
    });

    testWidgets('shared controls resolve theme colors in both appearances', (
      tester,
    ) async {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Center(
                child: PrimaryButton(label: 'Read story', onPressed: () {}),
              ),
            ),
          ),
        );

        final context = tester.element(find.byType(PrimaryButton));
        final colors = context.appColors;
        final style = Theme.of(context).elevatedButtonTheme.style;
        expect(
          style?.backgroundColor?.resolve(<WidgetState>{}),
          colors.primaryButton,
        );
        expect(
          style?.foregroundColor?.resolve(<WidgetState>{}),
          colors.onPrimaryButton,
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('typography renders on small and large scaled screens', (
      tester,
    ) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      for (final viewport in [
        (size: const Size(320, 568), scale: 2.0),
        (size: const Size(1024, 768), scale: 1.3),
      ]) {
        tester.view.physicalSize = viewport.size;
        tester.view.devicePixelRatio = 1;

        for (final theme in [AppTheme.light, AppTheme.dark]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: theme,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(viewport.scale)),
                child: child!,
              ),
              home: Scaffold(
                body: ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: const [
                    Text('A premium home for remarkable stories'),
                    SizedBox(height: AppSpacing.md),
                    Text('Readable supporting text remains available.'),
                    SizedBox(height: AppSpacing.md),
                    PrimaryButton(label: 'Continue reading', onPressed: null),
                  ],
                ),
              ),
            ),
          );

          expect(
            find.text('A premium home for remarkable stories'),
            findsOneWidget,
          );
          expect(find.text('Continue reading'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      }
    });
  });
}

void _expectStyle(TextStyle? style, double size, FontWeight weight) {
  expect(style?.fontSize, size);
  expect(style?.fontWeight, weight);
}

double _contrast(Color foreground, Color background) {
  final lighter = foreground.computeLuminance() > background.computeLuminance()
      ? foreground
      : background;
  final darker = lighter == foreground ? background : foreground;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}
