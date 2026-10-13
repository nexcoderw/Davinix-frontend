import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_components.dart';
import 'billing_providers.dart';
import 'billing_widgets.dart';

String _error(Object value) {
  if (value is DioException && value.response?.data is Map) {
    return ((value.response!.data as Map)['detail'] ??
            'The request could not be completed.')
        .toString();
  }
  return 'The request could not be completed. Please try again.';
}

class SubscriptionPlansScreen extends ConsumerWidget {
  const SubscriptionPlansScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => FinancialPage(
    title: 'Choose your plan',
    child: ref
        .watch(plansProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => StatusPanel(message: _error(e), error: true),
          data: (plans) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Watch. Enter. Create.',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'Prices and benefits are supplied by DANIVIX billing configuration.',
              ),
              const SizedBox(height: AppSpacing.lg),
              if (plans.isEmpty)
                const StatusPanel(
                  message: 'No subscription plans are currently available.',
                ),
              ...plans.map(
                (plan) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            plan['name'].toString(),
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text(
                            '${plan['price']} ${plan['currency']} / ${plan['billing_interval']}',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ...(plan['benefits'] as List<dynamic>? ?? []).map(
                            (item) => Text('• $item'),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          PrimaryButton(
                            label: 'Continue',
                            onPressed: () => context.push(
                              '/billing/checkout/subscription/${plan['id']}',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.push('/billing/subscription'),
                child: const Text('Manage current subscription'),
              ),
            ],
          ),
        ),
  );
}

class SubscriptionManagementScreen extends ConsumerWidget {
  const SubscriptionManagementScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => FinancialPage(
    title: 'Subscription',
    child: ref
        .watch(subscriptionProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => StatusPanel(message: _error(e), error: true),
          data: (subscription) => subscription == null
              ? const StatusPanel(message: 'No subscription is active.')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    MoneyStatusCard(
                      title: subscription['plan']['name'].toString(),
                      value: subscription['status'].toString().replaceAll(
                        '_',
                        ' ',
                      ),
                      subtitle: subscription['current_period_end'] == null
                          ? 'No renewal date'
                          : 'Current period ends ${subscription['current_period_end']}',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Cancellation stops renewal at the end of the current paid period.',
                    ),
                  ],
                ),
        ),
  );
}

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({
    required this.purpose,
    required this.productId,
    super.key,
  });
  final String purpose;
  final String productId;
  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  bool loading = false;
  String? result;
  Future<void> submit() async {
    setState(() => loading = true);
    try {
      final response = await ref
          .read(billingRepositoryProvider)
          .checkout(purpose: widget.purpose, productId: widget.productId);
      setState(
        () => result = response['sandbox'] == true
            ? 'Sandbox checkout created. Access remains locked until a signed sandbox event is verified.'
            : response['message'].toString(),
      );
      ref.invalidate(billingHistoryProvider);
    } catch (e) {
      setState(() => result = _error(e));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => FinancialPage(
    title: 'Secure checkout',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const StatusPanel(
          message: 'Sandbox mode — no real money will be charged.',
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'DANIVIX validates the product and price on the server. A checkout response is not proof of payment.',
        ),
        if (result != null) ...[
          const SizedBox(height: AppSpacing.md),
          StatusPanel(message: result!),
        ],
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: 'Create sandbox checkout',
          loading: loading,
          onPressed: submit,
        ),
      ],
    ),
  );
}

class CreditWalletScreen extends ConsumerWidget {
  const CreditWalletScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => FinancialPage(
    title: 'AI Credit Wallet',
    child: ref
        .watch(walletProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => StatusPanel(message: _error(e), error: true),
          data: (wallet) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: MoneyStatusCard(
                      title: 'Available',
                      value: '${wallet['available_credits']} credits',
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: MoneyStatusCard(
                      title: 'Reserved',
                      value: '${wallet['reserved_credits']} credits',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: 'Purchase credits',
                onPressed: () => context.push('/credits/packages'),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Ledger', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.sm),
              ...(wallet['transactions'] as List<dynamic>? ?? []).map(
                (item) => FinancialListTile(
                  title: item['entry_type'].toString(),
                  subtitle: item['created_at'].toString(),
                  trailing: '${item['amount']}',
                ),
              ),
            ],
          ),
        ),
  );
}

class CreditPackagesScreen extends ConsumerWidget {
  const CreditPackagesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => FinancialPage(
    title: 'Credit packages',
    child: ref
        .watch(packagesProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => StatusPanel(message: _error(e), error: true),
          data: (items) => items.isEmpty
              ? const StatusPanel(
                  message: 'No credit packages are currently available.',
                )
              : Column(
                  children: items
                      .map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: Card(
                            child: ListTile(
                              title: Text(item['name'].toString()),
                              subtitle: Text(
                                '${item['credit_amount']} credits • ${item['expiration_terms']}',
                              ),
                              trailing: TextButton(
                                onPressed: () => context.push(
                                  '/billing/checkout/credits/${item['id']}',
                                ),
                                child: Text(
                                  '${item['price']} ${item['currency']}',
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
  );
}

class BillingHistoryScreen extends ConsumerWidget {
  const BillingHistoryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => FinancialPage(
    title: 'Billing history',
    child: ref
        .watch(billingHistoryProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => StatusPanel(message: _error(e), error: true),
          data: (items) => items.isEmpty
              ? const StatusPanel(message: 'No billing transactions yet.')
              : Column(
                  children: items
                      .map(
                        (item) => FinancialListTile(
                          title: item['purpose'].toString(),
                          subtitle: '${item['status']} • ${item['created_at']}',
                          trailing: '${item['amount']} ${item['currency']}',
                        ),
                      )
                      .toList(),
                ),
        ),
  );
}

class CreatorEarningsScreen extends ConsumerWidget {
  const CreatorEarningsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => FinancialPage(
    title: 'Creator earnings',
    child: ref
        .watch(earningsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => StatusPanel(message: _error(e), error: true),
          data: (data) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StatusPanel(
                message:
                    'Earnings appear only after verified, approved revenue events. No view-based revenue share is currently promised.',
              ),
              const SizedBox(height: AppSpacing.md),
              ...(data['balances'] as List<dynamic>? ?? []).map(
                (item) => MoneyStatusCard(
                  title: item['status'].toString(),
                  value: '${item['total']} ${item['currency']}',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: 'Payouts',
                onPressed: () => context.push('/creator/payouts'),
              ),
            ],
          ),
        ),
  );
}

class CreatorPayoutsScreen extends ConsumerWidget {
  const CreatorPayoutsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => FinancialPage(
    title: 'Creator payouts',
    child: ref
        .watch(payoutsProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => StatusPanel(message: _error(e), error: true),
          data: (items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StatusPanel(
                message:
                    'Manual-review sandbox workflow. A request does not mean funds were transferred.',
              ),
              const SizedBox(height: AppSpacing.md),
              if (items.isEmpty) const Text('No payout requests.'),
              ...items.map(
                (item) => FinancialListTile(
                  title: item['status'].toString().replaceAll('_', ' '),
                  subtitle: item['created_at'].toString(),
                  trailing: '${item['amount']} ${item['currency']}',
                ),
              ),
            ],
          ),
        ),
  );
}
