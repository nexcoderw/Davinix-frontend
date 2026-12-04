import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/icons/app_icon.dart';

/// Theme-aware story artwork that keeps its parent-provided dimensions stable.
class StoryCover extends StatelessWidget {
  const StoryCover({required this.url, required this.label, super.key});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) {
      return _StoryCoverPlaceholder(label: label, state: 'missing');
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final pixelRatio = MediaQuery.devicePixelRatioOf(context);
        final logicalWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final cacheWidth = (logicalWidth * pixelRatio).ceil().clamp(1, 1600);

        return Image.network(
          url,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          cacheWidth: cacheWidth,
          gaplessPlayback: true,
          semanticLabel: label,
          errorBuilder: (_, _, _) =>
              _StoryCoverPlaceholder(label: label, state: 'failed'),
          frameBuilder: (_, child, frame, synchronouslyLoaded) =>
              synchronouslyLoaded || frame != null
              ? child
              : _StoryCoverPlaceholder(label: label, state: 'loading'),
        );
      },
    );
  }
}

class _StoryCoverPlaceholder extends StatelessWidget {
  const _StoryCoverPlaceholder({required this.label, required this.state});

  final String label;
  final String state;

  @override
  Widget build(BuildContext context) {
    final loading = state == 'loading';
    return Semantics(
      image: true,
      label: loading ? 'Loading $label' : '$label unavailable',
      child: ExcludeSemantics(
        child: DecoratedBox(
          key: ValueKey('story-cover-$state'),
          decoration: BoxDecoration(
            color: context.appColors.secondarySurface,
            border: Border.all(color: context.appColors.border),
          ),
          child: Center(
            child: loading
                ? const SizedBox.square(
                    dimension: 28,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : AppIcon(
                    AppIcons.menuBookRounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 36,
                  ),
          ),
        ),
      ),
    );
  }
}
