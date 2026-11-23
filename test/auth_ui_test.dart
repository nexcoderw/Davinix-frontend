import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/core/widgets/controls/app_text_field.dart';
import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('pill input preserves validation and password accessibility', (
    tester,
  ) async {
    final controller = TextEditingController();
    final form = GlobalKey<FormState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Form(
            key: form,
            child: AppTextField(
              controller: controller,
              label: 'Password',
              obscureText: true,
              validator: (value) => (value?.length ?? 0) < 8
                  ? 'Use at least 8 characters.'
                  : null,
            ),
          ),
        ),
      ),
    );
    expect(
      tester.getSize(find.byType(TextFormField)).height,
      greaterThanOrEqualTo(64),
    );
    expect(tester.widget<AppIcon>(find.byType(AppIcon).first).size, 16);
    expect(tester.getSize(find.byType(AppIcon).first), const Size(16, 16));
    expect(tester.getSize(find.byType(AppIcon).last), const Size(16, 16));
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).obscureText,
      isFalse,
    );
    form.currentState!.validate();
    await tester.pump();
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
    controller.dispose();
  });
}
