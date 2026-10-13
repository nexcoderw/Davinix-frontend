import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';

class FinancialPage extends StatelessWidget {
  const FinancialPage({required this.title, required this.child, super.key});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [child],
      ),
    ),
  );
}

class MoneyStatusCard extends StatelessWidget {
  const MoneyStatusCard({
    required this.title,
    required this.value,
    this.subtitle,
    super.key,
  });
  final String title;
  final String value;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(subtitle!),
          ],
        ],
      ),
    ),
  );
}

class FinancialListTile extends StatelessWidget {
  const FinancialListTile({
    required this.title,
    required this.subtitle,
    required this.trailing,
    super.key,
  });
  final String title;
  final String subtitle;
  final String trailing;
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: Text(
        trailing,
        style: const TextStyle(
          color: AppColors.lavender,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
