import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/controls/app_button.dart';
import '../../../../core/widgets/icons/app_icon.dart';
import '../../domain/reading_preferences.dart';

class ReadingPreferencesSheet extends StatefulWidget {
  const ReadingPreferencesSheet({
    required this.initialPreferences,
    required this.onChanged,
    required this.onReset,
    super.key,
  });

  final ReadingPreferences initialPreferences;
  final ValueChanged<ReadingPreferences> onChanged;
  final VoidCallback onReset;

  @override
  State<ReadingPreferencesSheet> createState() =>
      _ReadingPreferencesSheetState();
}

class _ReadingPreferencesSheetState extends State<ReadingPreferencesSheet> {
  late ReadingPreferences preferences = widget.initialPreferences;

  AppReadingPalette get palette => switch (preferences.appearance) {
    ReadingAppearance.light => AppReadingPalette.light,
    ReadingAppearance.sepia => AppReadingPalette.sepia,
    ReadingAppearance.dark => AppReadingPalette.dark,
  };

  void update(ReadingPreferences value) {
    setState(() => preferences = value);
    widget.onChanged(value);
  }

  void reset() {
    widget.onReset();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = palette;
    final baseTheme = Theme.of(context);
    final localTheme = baseTheme.copyWith(
      colorScheme: baseTheme.colorScheme.copyWith(
        surface: colors.background,
        onSurface: colors.text,
        primary: colors.accent,
        outline: colors.border,
      ),
      scaffoldBackgroundColor: colors.background,
      textTheme: baseTheme.textTheme.apply(
        bodyColor: colors.text,
        displayColor: colors.text,
      ),
      sliderTheme: baseTheme.sliderTheme.copyWith(
        activeTrackColor: colors.accent,
        thumbColor: colors.accent,
        inactiveTrackColor: colors.border,
      ),
    );
    return Theme(
      data: localTheme,
      child: Material(
        color: colors.background,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.xs,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Reading preferences',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close reading preferences',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const AppIcon(AppIcons.closeRounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                _SectionLabel(label: 'Reading theme', color: colors.text),
                const SizedBox(height: AppSpacing.xs),
                SegmentedButton<ReadingAppearance>(
                  segments: const [
                    ButtonSegment(
                      value: ReadingAppearance.light,
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ReadingAppearance.sepia,
                      label: Text('Sepia'),
                    ),
                    ButtonSegment(
                      value: ReadingAppearance.dark,
                      label: Text('Dark'),
                    ),
                  ],
                  selected: {preferences.appearance},
                  onSelectionChanged: (values) =>
                      update(preferences.copyWith(appearance: values.single)),
                ),
                const SizedBox(height: AppSpacing.lg),
                _SliderPreference(
                  label: 'Text size',
                  valueLabel: '${preferences.fontSize.round()} px',
                  value: preferences.fontSize,
                  min: ReadingPreferences.minimumFontSize,
                  max: ReadingPreferences.maximumFontSize,
                  divisions: 14,
                  onChanged: (value) =>
                      update(preferences.copyWith(fontSize: value)),
                ),
                const SizedBox(height: AppSpacing.md),
                _SliderPreference(
                  label: 'Line spacing',
                  valueLabel: preferences.lineHeight.toStringAsFixed(1),
                  value: preferences.lineHeight,
                  min: ReadingPreferences.minimumLineHeight,
                  max: ReadingPreferences.maximumLineHeight,
                  divisions: 8,
                  onChanged: (value) =>
                      update(preferences.copyWith(lineHeight: value)),
                ),
                const SizedBox(height: AppSpacing.md),
                _SectionLabel(label: 'Story font', color: colors.text),
                const SizedBox(height: AppSpacing.xs),
                SegmentedButton<ReadingFont>(
                  segments: const [
                    ButtonSegment(
                      value: ReadingFont.serif,
                      label: Text('Serif'),
                    ),
                    ButtonSegment(
                      value: ReadingFont.sansSerif,
                      label: Text('Sans serif'),
                    ),
                  ],
                  selected: {preferences.font},
                  onSelectionChanged: (values) =>
                      update(preferences.copyWith(font: values.single)),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton(
                  label: 'Reset reading defaults',
                  leadingIcon: AppIcons.refreshRounded,
                  variant: AppButtonVariant.secondary,
                  onPressed: reset,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w500),
  );
}

class _SliderPreference extends StatelessWidget {
  const _SliderPreference({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    value: valueLabel,
    child: Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(label)),
            Text(valueLabel),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          divisions: divisions,
          label: valueLabel,
          onChanged: onChanged,
        ),
      ],
    ),
  );
}
