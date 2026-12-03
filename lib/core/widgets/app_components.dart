import 'package:danivix/core/widgets/icons/app_icon.dart';
export 'controls/app_button.dart';
export 'controls/app_text_field.dart';
export 'controls/app_search_field.dart';
export 'controls/app_select_field.dart';
export 'navigation/app_bottom_navigation.dart';
export 'navigation/app_top_bar.dart';
export 'cards/app_card.dart';

import 'dart:ui';
export 'layouts/auth_page_layout.dart';

import 'package:flutter/material.dart';
import 'controls/app_button.dart';

import '../../app/theme/app_theme.dart';

class DanivixWordmark extends StatelessWidget {
  const DanivixWordmark({this.compact = false, super.key});
  final bool compact;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    label: 'DANIVIX',
    child: Text(
      'DANIVIX',
      style:
          (compact
                  ? Theme.of(context).textTheme.headlineSmall
                  : Theme.of(context).textTheme.displaySmall)
              ?.copyWith(
                color: Theme.of(context).colorScheme.secondary,
                fontWeight: FontWeight.w800,
                letterSpacing: compact ? 2 : 4,
              ),
    ),
  );
}

class CinematicBackground extends StatelessWidget {
  const CinematicBackground({required this.child, super.key});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).scaffoldBackgroundColor,
    child: child,
  );
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    this.borderRadius = AppRadii.lg,
    this.blur = 18,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blur;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface.withValues(alpha: .9),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: colors.border),
          ),
          child: child,
        ),
      ),
    );
  }
}

class StatusPanel extends StatelessWidget {
  const StatusPanel({required this.message, this.error = false, super.key});
  final String message;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final foreground = error ? colors.error : colors.information;
    final background = error
        ? colors.errorContainer
        : colors.informationContainer;
    final border = error ? colors.errorBorder : colors.informationBorder;
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppRadii.input),
          border: Border.all(color: border),
        ),
        child: Text(message, style: TextStyle(color: foreground)),
      ),
    );
  }
}

class CinematicArtwork extends StatelessWidget {
  const CinematicArtwork({
    required this.icon,
    required this.semanticLabel,
    super.key,
  });
  final AppIconData icon;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    image: true,
    child: ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 1.18,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppRadii.xl),
            border: Border.all(color: context.appColors.border),
          ),
          child: AppIcon(
            icon,
            color: Theme.of(context).colorScheme.primary,
            size: 88,
          ),
        ),
      ),
    ),
  );
}

class MoviePosterCard extends StatelessWidget {
  const MoviePosterCard({
    required this.title,
    this.imageUrl,
    this.subtitle,
    this.onTap,
    super.key,
  });

  final String title;
  final String? imageUrl;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    label: subtitle == null ? title : '$title, $subtitle',
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 2 / 3,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (imageUrl != null)
                Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const _PosterPlaceholder(),
                )
              else
                const _PosterPlaceholder(),
              const DecoratedBox(
                decoration: BoxDecoration(color: Color(0x33000000)),
              ),
              Positioned(
                left: AppSpacing.sm,
                right: AppSpacing.sm,
                bottom: AppSpacing.sm,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.labelLarge),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _PosterPlaceholder extends StatelessWidget {
  const _PosterPlaceholder();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: context.appColors.secondarySurface),
    child: Center(
      child: AppIcon(
        AppIcons.movieOutlined,
        size: 32,
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}

class MovieCategoryChip extends StatelessWidget {
  const MovieCategoryChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(label),
    selected: selected,
    onSelected: onSelected,
    selectedColor: Theme.of(context).colorScheme.primaryContainer,
    backgroundColor: Theme.of(context).colorScheme.surface,
    side: BorderSide(
      color: selected
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).dividerColor,
    ),
  );
}

class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({this.label = 'Loading', super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    liveRegion: true,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox.square(
            dimension: 32,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    ),
  );
}

class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    super.key,
  });
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _MessageState(
    icon: AppIcons.movieFilterOutlined,
    title: title,
    message: message,
    action: actionLabel == null || onAction == null
        ? null
        : SecondaryButton(label: actionLabel!, onPressed: onAction),
  );
}

class AppErrorState extends StatelessWidget {
  const AppErrorState({required this.message, this.onRetry, super.key});
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => _MessageState(
    icon: AppIcons.errorOutline,
    title: 'Something went wrong',
    message: message,
    action: onRetry == null
        ? null
        : SecondaryButton(label: 'Try again', onPressed: onRetry),
  );
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final AppIconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            icon,
            size: 48,
            color: Theme.of(context).colorScheme.secondary,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          if (action != null) ...[
            const SizedBox(height: AppSpacing.lg),
            action!,
          ],
        ],
      ),
    ),
  );
}
