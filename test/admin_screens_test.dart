import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/features/admin/presentation/admin_providers.dart';
import 'package:danivix/features/admin/presentation/admin_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget adminApp(Widget child, List<Override> overrides) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(theme: AppTheme.dark, home: child),
);

void main() {
  testWidgets('overview renders authoritative platform metrics', (
    tester,
  ) async {
    await tester.pumpWidget(
      adminApp(const AdminOverviewScreen(), [
        adminOverviewProvider(30).overrideWith(
          (ref) async => {
            'total_users': 12,
            'creators': 3,
            'published_movies': 4,
            'pending_submissions': 2,
            'open_moderation_cases': 1,
            'failed_generation_jobs': 0,
            'active_subscriptions': 5,
            'pending_payouts': 1,
          },
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Platform overview'), findsOneWidget);
    expect(find.text('Total users'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('system screen distinguishes unverified services', (
    tester,
  ) async {
    await tester.pumpWidget(
      adminApp(const AdminSystemScreen(), [
        adminHealthProvider.overrideWith(
          (ref) async => {
            'api': 'available',
            'database': 'available',
            'redis': 'unverified',
            'celery': 'unverified',
          },
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('unverified'), findsNWidgets(2));
  });
}
