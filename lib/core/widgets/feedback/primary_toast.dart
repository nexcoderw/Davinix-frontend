import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';
import '../icons/app_icon.dart';
import '../layouts/responsive_layout.dart';

enum AppToastVariant { success, error, warning, information }

OverlayEntry? _activeToast;
String? _activeToastSignature;

void showAppToast(
  BuildContext context, {
  required String message,
  AppToastVariant variant = AppToastVariant.information,
  String? title,
  String? actionLabel,
  AppIconData actionIcon = AppIcons.arrowForward,
  VoidCallback? onAction,
  bool dismissible = true,
  bool avoidBottomNavigation = true,
  Duration? duration,
}) {
  final signature = '${variant.name}|${title ?? ''}|$message|$actionLabel';
  if (_activeToast != null && _activeToastSignature == signature) return;

  _removeActiveToast();
  late final OverlayEntry entry;
  void close() {
    if (_activeToast != entry) return;
    _removeActiveToast();
  }

  entry = OverlayEntry(
    builder: (overlayContext) {
      final media = MediaQuery.of(overlayContext);
      final bottom = media.viewInsets.bottom > 0
          ? media.viewInsets.bottom + AppSpacing.md
          : avoidBottomNavigation && media.size.width < AppBreakpoints.desktop
          ? AppNavigation.toastClearance
          : AppSpacing.lg;
      final horizontal = AppResponsive.horizontalPadding(media.size.width);
      return Positioned(
        bottom: bottom,
        left: horizontal,
        right: horizontal,
        child: SafeArea(
          minimum: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppResponsive.toastMaxWidth,
              ),
              child: PrimaryToast(
                title: title ?? _defaultTitle(variant),
                message: message,
                variant: variant,
                actionLabel: actionLabel,
                actionIcon: actionIcon,
                onAction: onAction == null
                    ? null
                    : () {
                        close();
                        onAction();
                      },
                dismissible: dismissible,
                duration: duration,
                onClose: close,
                onDisposed: () {
                  if (_activeToast == entry) {
                    _activeToast = null;
                    _activeToastSignature = null;
                  }
                },
              ),
            ),
          ),
        ),
      );
    },
  );
  _activeToast = entry;
  _activeToastSignature = signature;
  Overlay.of(context, rootOverlay: true).insert(entry);
}

/// Compatibility entry point while existing features migrate to variants.
void showPrimaryToast(
  BuildContext context,
  String message, {
  AppToastVariant variant = AppToastVariant.error,
  AppIconData? icon,
  String? actionLabel,
  AppIconData actionIcon = AppIcons.arrowForward,
  VoidCallback? onAction,
  bool avoidBottomNavigation = true,
}) {
  showAppToast(
    context,
    message: message,
    variant: variant,
    actionLabel: actionLabel,
    actionIcon: actionIcon,
    onAction: onAction,
    avoidBottomNavigation: avoidBottomNavigation,
  );
}

void _removeActiveToast() {
  final toast = _activeToast;
  _activeToast = null;
  _activeToastSignature = null;
  toast?.remove();
  toast?.dispose();
}

String _defaultTitle(AppToastVariant variant) => switch (variant) {
  AppToastVariant.success => 'Success',
  AppToastVariant.error => 'Something went wrong',
  AppToastVariant.warning => 'Please note',
  AppToastVariant.information => 'Information',
};

class PrimaryToast extends StatefulWidget {
  const PrimaryToast({
    required this.message,
    required this.onClose,
    this.title = 'Information',
    this.variant = AppToastVariant.information,
    this.actionLabel,
    this.actionIcon = AppIcons.arrowForward,
    this.onAction,
    this.dismissible = true,
    this.duration,
    this.onDisposed,
    super.key,
  });

  final String title;
  final String message;
  final AppToastVariant variant;
  final String? actionLabel;
  final AppIconData actionIcon;
  final VoidCallback? onAction;
  final bool dismissible;
  final Duration? duration;
  final VoidCallback? onDisposed;
  final VoidCallback onClose;

  @override
  State<PrimaryToast> createState() => _PrimaryToastState();
}

class _PrimaryToastState extends State<PrimaryToast> {
  Timer? _timer;
  bool _visible = false;
  bool _dismissing = false;

  Duration get _motionDuration =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : AppMotion.quick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _visible = true);
      _timer = Timer(
        widget.duration ??
            (widget.message.length > 100
                ? const Duration(seconds: 8)
                : const Duration(seconds: 5)),
        _dismiss,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    widget.onDisposed?.call();
    super.dispose();
  }

  Future<void> _dismiss() async {
    if (_dismissing) return;
    _dismissing = true;
    _timer?.cancel();
    if (mounted) setState(() => _visible = false);
    await Future<void>.delayed(_motionDuration);
    widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final style = _ToastStyle.from(context, widget.variant);
    final duration = _motionDuration;
    return Semantics(
      container: true,
      liveRegion: true,
      label: '${widget.title}. ${widget.message}',
      child: AnimatedSlide(
        duration: duration,
        curve: Curves.easeOutCubic,
        offset: _visible ? Offset.zero : const Offset(0, .16),
        child: AnimatedOpacity(
          duration: duration,
          curve: Curves.easeOut,
          opacity: _visible ? 1 : 0,
          child: Material(
            key: ValueKey('app-toast-${widget.variant.name}'),
            color: style.background,
            elevation: 2,
            shadowColor: Colors.black.withValues(alpha: .16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.card),
              side: BorderSide(color: style.border),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: AppIcon(
                      style.icon,
                      color: style.foreground,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: style.foreground),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Text(
                          widget.message,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: style.foreground),
                        ),
                        if (widget.actionLabel != null &&
                            widget.onAction != null) ...[
                          const SizedBox(height: AppSpacing.xs),
                          TextButton.icon(
                            onPressed: widget.onAction,
                            icon: AppIcon(
                              widget.actionIcon,
                              color: style.foreground,
                              size: AppSizes.inputIcon,
                            ),
                            label: Text(widget.actionLabel!),
                            style: TextButton.styleFrom(
                              foregroundColor: style.foreground,
                              minimumSize: const Size(
                                AppSizes.minTouchTarget,
                                AppSizes.minTouchTarget,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xs,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (widget.dismissible)
                    IconButton(
                      tooltip: 'Dismiss notification',
                      onPressed: _dismiss,
                      color: style.foreground,
                      icon: const AppIcon(AppIcons.closeRounded, size: 20),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToastStyle {
  const _ToastStyle({
    required this.foreground,
    required this.background,
    required this.border,
    required this.icon,
  });

  factory _ToastStyle.from(BuildContext context, AppToastVariant variant) {
    final colors = context.appColors;
    return switch (variant) {
      AppToastVariant.success => _ToastStyle(
        foreground: colors.success,
        background: colors.successContainer,
        border: colors.successBorder,
        icon: AppIcons.checkCircleOutline,
      ),
      AppToastVariant.error => _ToastStyle(
        foreground: colors.error,
        background: colors.errorContainer,
        border: colors.errorBorder,
        icon: AppIcons.errorOutline,
      ),
      AppToastVariant.warning => _ToastStyle(
        foreground: colors.warning,
        background: colors.warningContainer,
        border: colors.warningBorder,
        icon: AppIcons.warningTriangle,
      ),
      AppToastVariant.information => _ToastStyle(
        foreground: colors.information,
        background: colors.informationContainer,
        border: colors.informationBorder,
        icon: AppIcons.information,
      ),
    };
  }

  final Color foreground;
  final Color background;
  final Color border;
  final AppIconData icon;
}
