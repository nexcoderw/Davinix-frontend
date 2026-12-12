import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/icons/app_icon.dart';

class AccountSection extends StatelessWidget {
  const AccountSection({
    required this.title,
    required this.children,
    this.description,
    super.key,
  });

  final String title;
  final String? description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (description != null) ...[
          const SizedBox(height: AppSpacing.xxs),
          Text(
            description!,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.secondaryText),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        Material(
          color: Theme.of(context).colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadii.card),
            side: BorderSide(color: colors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (index, child) in children.indexed) ...[
                if (index > 0) Divider(height: 1, color: colors.border),
                child,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class AccountMenuTile extends StatelessWidget {
  const AccountMenuTile({
    required this.icon,
    required this.title,
    this.description,
    this.onTap,
    this.trailing,
    this.destructive = false,
    super.key,
  });

  final AppIconData icon;
  final String title;
  final String? description;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final foreground = destructive ? colors.error : colors.primaryText;
    return Semantics(
      button: onTap != null,
      enabled: onTap != null,
      child: ListTile(
        minTileHeight: 68,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        leading: SizedBox.square(
          dimension: AppSizes.minTouchTarget,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: destructive
                  ? colors.errorContainer
                  : colors.informationContainer,
              borderRadius: BorderRadius.circular(AppRadii.small),
            ),
            child: Center(
              child: AppIcon(
                icon,
                color: destructive ? colors.error : colors.information,
                size: 22,
              ),
            ),
          ),
        ),
        title: Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: foreground),
        ),
        subtitle: description == null
            ? null
            : Text(
                description!,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: colors.secondaryText),
              ),
        trailing:
            trailing ??
            (onTap == null
                ? null
                : AppIcon(
                    AppIcons.chevronRight,
                    color: colors.mutedText,
                    size: 18,
                  )),
        onTap: onTap,
      ),
    );
  }
}

class AccountProfileAvatar extends StatelessWidget {
  const AccountProfileAvatar({
    required this.name,
    required this.avatarUrl,
    this.bytes,
    this.size = 92,
    super.key,
  });

  final String name;
  final String avatarUrl;
  final List<int>? bytes;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final label = name.trim().isEmpty ? 'Danivix reader' : name.trim();
    final fallback = ColoredBox(
      color: colors.secondarySurface,
      child: Center(
        child: AppIcon(
          AppIcons.personOutlineRounded,
          color: colors.information,
          size: size * .34,
        ),
      ),
    );
    return Semantics(
      image: true,
      label: '$label profile photo',
      child: SizedBox.square(
        dimension: size,
        child: ClipOval(
          child: bytes != null
              ? Image.memory(
                  Uint8List.fromList(bytes!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => fallback,
                )
              : avatarUrl.isEmpty
              ? fallback
              : Image.network(
                  avatarUrl,
                  fit: BoxFit.cover,
                  cacheWidth: (size * MediaQuery.devicePixelRatioOf(context))
                      .round(),
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

class AccountStat extends StatelessWidget {
  const AccountStat({
    required this.value,
    required this.label,
    this.onTap,
    super.key,
  });

  final int value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      label: '$value $label',
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.small),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.minTouchTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _compactNumber(value),
                  maxLines: 1,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

String _compactNumber(int value) {
  if (value < 1000) return '$value';
  if (value < 1000000) {
    return '${(value / 1000).toStringAsFixed(value < 10000 ? 1 : 0)}K';
  }
  return '${(value / 1000000).toStringAsFixed(value < 10000000 ? 1 : 0)}M';
}

Future<bool> showAccountConfirmationDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: destructive
                ? TextButton.styleFrom(foregroundColor: context.appColors.error)
                : null,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(confirmLabel),
          ),
        ],
      ),
    ) ??
    false;
