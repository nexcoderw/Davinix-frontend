import 'dart:async';
import 'package:flutter/material.dart';
import '../../../app/theme/app_theme.dart';
import '../icons/app_icon.dart';
import '../motion/app_reveal.dart';

OverlayEntry? _activeToast;

void showPrimaryToast(
  BuildContext context,
  String message, {
  AppIconData icon = AppIcons.errorOutline,
  String? actionLabel,
  AppIconData actionIcon = AppIcons.arrowForward,
  VoidCallback? onAction,
}) {
  _activeToast?.remove();
  _activeToast?.dispose();
  late final OverlayEntry entry;
  void close() {
    if (_activeToast != entry) return;
    _activeToast = null;
    entry.remove();
    entry.dispose();
  }

  entry = OverlayEntry(
    builder: (_) => Positioned(
      top: AppSpacing.md,
      left: AppSpacing.lg,
      right: AppSpacing.lg,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.contentMaxWidth,
            ),
            child: PrimaryToast(
              message: message,
              icon: icon,
              actionLabel: actionLabel,
              actionIcon: actionIcon,
              onAction: onAction == null
                  ? null
                  : () {
                      close();
                      onAction();
                    },
              onClose: close,
            ),
          ),
        ),
      ),
    ),
  );
  _activeToast = entry;
  Overlay.of(context, rootOverlay: true).insert(entry);
}

/// A root-overlay toast stays visible above comment and invitation sheets.
class PrimaryToast extends StatefulWidget {
  const PrimaryToast({
    required this.message,
    required this.icon,
    required this.onClose,
    this.actionLabel,
    this.actionIcon = AppIcons.arrowForward,
    this.onAction,
    super.key,
  });
  final String message;
  final AppIconData icon;
  final String? actionLabel;
  final AppIconData actionIcon;
  final VoidCallback? onAction;
  final VoidCallback onClose;
  @override
  State<PrimaryToast> createState() => _PrimaryToastState();
}

class _PrimaryToastState extends State<PrimaryToast> {
  late final Timer timer;
  @override
  void initState() {
    super.initState();
    timer = Timer(const Duration(seconds: 5), widget.onClose);
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Semantics(
      liveRegion: true,
      child: AppReveal(
        child: Material(
          color: colors.primaryButton,
          borderRadius: BorderRadius.circular(AppRadii.md),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                AppIcon(
                  widget.icon,
                  color: colors.onPrimaryButton,
                  size: AppSizes.inputIcon,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    widget.message,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onPrimaryButton,
                    ),
                  ),
                ),
                if (widget.actionLabel != null && widget.onAction != null)
                  TextButton.icon(
                    onPressed: widget.onAction,
                    icon: AppIcon(
                      widget.actionIcon,
                      color: colors.onPrimaryButton,
                      size: AppSizes.inputIcon,
                    ),
                    label: Text(widget.actionLabel!),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.onPrimaryButton,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
