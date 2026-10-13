import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../authentication/presentation/providers/auth_providers.dart';
import '../data/billing_repository.dart';

final billingRepositoryProvider = Provider<BillingRepository>(
  (ref) => BillingRepository(ref.watch(apiClientProvider)),
);
final plansProvider = FutureProvider(
  (ref) => ref.watch(billingRepositoryProvider).plans(),
);
final subscriptionProvider = FutureProvider(
  (ref) => ref.watch(billingRepositoryProvider).subscription(),
);
final billingHistoryProvider = FutureProvider(
  (ref) => ref.watch(billingRepositoryProvider).transactions(),
);
final walletProvider = FutureProvider(
  (ref) => ref.watch(billingRepositoryProvider).wallet(),
);
final packagesProvider = FutureProvider(
  (ref) => ref.watch(billingRepositoryProvider).packages(),
);
final earningsProvider = FutureProvider(
  (ref) => ref.watch(billingRepositoryProvider).earnings(),
);
final payoutsProvider = FutureProvider(
  (ref) => ref.watch(billingRepositoryProvider).payouts(),
);
