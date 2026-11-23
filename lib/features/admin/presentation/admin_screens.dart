import 'package:danivix/core/widgets/icons/app_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/widgets/app_components.dart';
import 'admin_providers.dart';

class AdminShell extends StatelessWidget {
  const AdminShell({required this.title, required this.child, super.key});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    drawer: MediaQuery.sizeOf(context).width < 800
        ? Drawer(child: _navigation(context))
        : null,
    body: Row(
      children: [
        if (MediaQuery.sizeOf(context).width >= 800)
          SizedBox(width: 240, child: _navigation(context)),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: child,
          ),
        ),
      ],
    ),
  );

  Widget _navigation(BuildContext context) => ColoredBox(
    color: AppColors.surface,
    child: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const DanivixWordmark(compact: true),
          const SizedBox(height: AppSpacing.lg),
          ListTile(
            leading: const AppIcon(AppIcons.dashboardOutlined),
            title: const Text('Overview'),
            onTap: () => context.go('/admin'),
          ),
          ListTile(
            leading: const AppIcon(AppIcons.gavelOutlined),
            title: const Text('Moderation'),
            onTap: () => context.go('/admin/moderation'),
          ),
          ListTile(
            leading: const AppIcon(AppIcons.receiptLongOutlined),
            title: const Text('Audit logs'),
            onTap: () => context.go('/admin/audit'),
          ),
          ListTile(
            leading: const AppIcon(AppIcons.monitorHeartOutlined),
            title: const Text('System health'),
            onTap: () => context.go('/admin/system'),
          ),
          const Divider(),
          ListTile(
            leading: const AppIcon(AppIcons.arrowBack),
            title: const Text('Return to DANIVIX'),
            onTap: () => context.go('/'),
          ),
        ],
      ),
    ),
  );
}

class MetricCard extends StatelessWidget {
  const MetricCard(this.label, this.value, {super.key});
  final String label;
  final Object? value;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xs),
          Text('$value', style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    ),
  );
}

class AdminOverviewScreen extends ConsumerStatefulWidget {
  const AdminOverviewScreen({super.key});
  @override
  ConsumerState<AdminOverviewScreen> createState() =>
      _AdminOverviewScreenState();
}

class _AdminOverviewScreenState extends ConsumerState<AdminOverviewScreen> {
  int days = 30;
  @override
  Widget build(BuildContext context) => AdminShell(
    title: 'Platform overview',
    child: ref
        .watch(adminOverviewProvider(days))
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const StatusPanel(
            message:
                'Administrative access is required or dashboard data is unavailable.',
            error: true,
          ),
          data: (data) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButton<int>(
                value: days,
                items: const [
                  DropdownMenuItem(value: 7, child: Text('Last 7 days')),
                  DropdownMenuItem(value: 30, child: Text('Last 30 days')),
                  DropdownMenuItem(value: 90, child: Text('Last 90 days')),
                ],
                onChanged: (value) => setState(() => days = value ?? 30),
              ),
              const SizedBox(height: AppSpacing.md),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: MediaQuery.sizeOf(context).width >= 1000
                    ? 4
                    : 2,
                childAspectRatio: 1.7,
                crossAxisSpacing: AppSpacing.md,
                mainAxisSpacing: AppSpacing.md,
                children: [
                  MetricCard('Total users', data['total_users']),
                  MetricCard('Creators', data['creators']),
                  MetricCard('Published movies', data['published_movies']),
                  MetricCard(
                    'Pending submissions',
                    data['pending_submissions'],
                  ),
                  MetricCard('Open reports', data['open_moderation_cases']),
                  MetricCard('Failed AI jobs', data['failed_generation_jobs']),
                  MetricCard(
                    'Active subscriptions',
                    data['active_subscriptions'],
                  ),
                  MetricCard('Pending payouts', data['pending_payouts']),
                ],
              ),
            ],
          ),
        ),
  );
}

class AdminModerationScreen extends ConsumerWidget {
  const AdminModerationScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AdminShell(
    title: 'Moderation queue',
    child: ref
        .watch(adminModerationProvider)
        .when(
          loading: () => const CircularProgressIndicator(),
          error: (_, _) => const StatusPanel(
            message: 'Moderation queue unavailable.',
            error: true,
          ),
          data: (items) => items.isEmpty
              ? const StatusPanel(
                  message: 'No moderation cases require review.',
                )
              : Column(
                  children: items
                      .map(
                        (item) => Card(
                          child: ListTile(
                            title: Text(
                              '${item['content_type']} • ${item['reason']}',
                            ),
                            subtitle: Text(item['details'].toString()),
                            trailing: Text(item['status'].toString()),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
  );
}

class AdminAuditScreen extends ConsumerWidget {
  const AdminAuditScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AdminShell(
    title: 'Audit logs',
    child: ref
        .watch(adminAuditProvider)
        .when(
          loading: () => const CircularProgressIndicator(),
          error: (_, _) => const StatusPanel(
            message: 'Audit logs unavailable.',
            error: true,
          ),
          data: (items) => items.isEmpty
              ? const StatusPanel(message: 'No administrative events recorded.')
              : Column(
                  children: items
                      .map(
                        (item) => Card(
                          child: ListTile(
                            title: Text(item['action'].toString()),
                            subtitle: Text(
                              '${item['actor_email']} • ${item['reason']}',
                            ),
                            trailing: Text(item['outcome'].toString()),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
  );
}

class AdminSystemScreen extends ConsumerWidget {
  const AdminSystemScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => AdminShell(
    title: 'System health',
    child: ref
        .watch(adminHealthProvider)
        .when(
          loading: () => const CircularProgressIndicator(),
          error: (_, _) => const StatusPanel(
            message: 'Health details unavailable.',
            error: true,
          ),
          data: (health) => Column(
            children: health.entries
                .map(
                  (item) => Card(
                    child: ListTile(
                      title: Text(item.key.replaceAll('_', ' ')),
                      trailing: Text(item.value.toString()),
                    ),
                  ),
                )
                .toList(),
          ),
        ),
  );
}
