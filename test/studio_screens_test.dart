import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/features/ai_studio/presentation/studio_screens.dart';

void main() {
  Widget app(Widget child) => ProviderScope(
    child: MaterialApp(theme: AppTheme.dark, home: child),
  );

  testWidgets('generation reports the billing and provider gate', (
    tester,
  ) async {
    await tester.pumpWidget(app(const GenerationScreen(projectId: 'project')));
    expect(find.text('AI Video Generation'), findsOneWidget);
    expect(find.text('Generation is not configured'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.textContaining('credit reservation'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Generation unavailable'),
      240,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Generation unavailable'), findsOneWidget);
    final button = tester.widget<ElevatedButton>(
      find.ancestor(
        of: find.text('Generation unavailable'),
        matching: find.byWidgetPredicate((widget) => widget is ElevatedButton),
      ),
    );
    expect(button.onPressed, isNull);
  });

  testWidgets('publication requires rights and explains moderation', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const PublishMovieScreen(projectId: 'project')),
    );
    expect(
      find.text('I own or license all submitted material.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('does not publish automatically'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Submit for review'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Submit for review'), findsOneWidget);
  });
}
