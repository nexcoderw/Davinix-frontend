import 'package:danivix/app/theme/app_theme.dart';
import 'package:danivix/features/billing/presentation/billing_providers.dart';
import 'package:danivix/features/billing/presentation/billing_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Widget app(Widget child, List<Override> overrides) => ProviderScope(
  overrides: overrides,
  child: MaterialApp(theme: AppTheme.dark, home: child),
);

void main() {
  testWidgets('plan comparison uses backend benefits and prices', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const SubscriptionPlansScreen(), [
        plansProvider.overrideWith(
          (ref) async => [
            {
              'id': 'plan-1',
              'name': 'Premium',
              'price': '8.00',
              'currency': 'USD',
              'billing_interval': 'month',
              'benefits': ['Premium catalog'],
            },
          ],
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('Premium'), findsOneWidget);
    expect(find.text('8.00 USD / month'), findsOneWidget);
    expect(find.text('• Premium catalog'), findsOneWidget);
  });

  testWidgets('wallet distinguishes available and reserved credits', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const CreditWalletScreen(), [
        walletProvider.overrideWith(
          (ref) async => {
            'available_credits': 35,
            'reserved_credits': 5,
            'transactions': <dynamic>[],
          },
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(find.text('35 credits'), findsOneWidget);
    expect(find.text('5 credits'), findsOneWidget);
  });

  testWidgets('payout screen clearly labels manual review', (tester) async {
    await tester.pumpWidget(
      app(const CreatorPayoutsScreen(), [
        payoutsProvider.overrideWith((ref) async => []),
      ]),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Manual-review sandbox workflow'),
      findsOneWidget,
    );
    expect(find.text('No payout requests.'), findsOneWidget);
  });
}
