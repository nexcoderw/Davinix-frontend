import 'package:flutter/material.dart';

abstract final class AppColors {
  static const lightPrimary = Color(0xFF542078);
  static const lightPrimaryHover = Color(0xFF693092);
  static const lightPrimaryPressed = Color(0xFF451961);
  static const lightSecondary = Color(0xFF8051AD);
  static const lightBackground = Color(0xFFFAF9FC);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSecondarySurface = Color(0xFFF5F0FA);
  static const lightText = Color(0xFF211B2E);
  static const lightTextSecondary = Color(0xFF625B70);
  static const lightTextMuted = Color(0xFF756E80);
  static const lightBorder = Color(0xFFE5DFEB);
  static const lightReadingBackground = Color(0xFFF8F3E9);
  static const lightReadingText = Color(0xFF302A35);

  static const darkPrimary = Color(0xFFC49AE8);
  static const darkPrimaryButton = Color(0xFF542078);
  static const darkPrimaryButtonForeground = Color(0xFFFFFFFF);
  static const darkBackground = Color(0xFF15111C);
  static const darkSurface = Color(0xFF211B2B);
  static const darkSecondarySurface = Color(0xFF2B2335);
  static const darkText = Color(0xFFF5F0FA);
  static const darkTextSecondary = Color(0xFFC4BACF);
  static const darkTextMuted = Color(0xFFA79BB5);
  static const darkBorder = Color(0xFF403549);
  static const darkReadingBackground = Color(0xFF1C1822);
  static const darkReadingText = Color(0xFFEDE7F0);

  static const success = Color(0xFF166534);
  static const error = Color(0xFFB91C1C);
  static const warning = Color(0xFF92400E);
  static const information = lightPrimary;
  static const successContainer = Color(0xFFF0FDF4);
  static const successBorder = Color(0xFFBBF7D0);
  static const errorContainer = Color(0xFFFEF2F2);
  static const errorBorder = Color(0xFFFECACA);
  static const warningContainer = Color(0xFFFFFBEB);
  static const warningBorder = Color(0xFFFDE68A);
  static const informationContainer = lightSecondarySurface;
  static const informationBorder = lightBorder;
  static const darkSuccess = Color(0xFF86EFAC);
  static const darkError = Color(0xFFFCA5A5);
  static const darkWarning = Color(0xFFFCD34D);
  static const darkInformation = darkPrimary;
  static const darkSuccessContainer = Color(0xFF163D27);
  static const darkSuccessBorder = Color(0xFF287A48);
  static const darkErrorContainer = Color(0xFF4C1D22);
  static const darkErrorBorder = Color(0xFF8F343B);
  static const darkWarningContainer = Color(0xFF4A3217);
  static const darkWarningBorder = Color(0xFF8A6322);
  static const darkInformationContainer = Color(0xFF352440);
  static const darkInformationBorder = Color(0xFF684C78);

  static const onArtwork = Color(0xFFFFFFFF);
  static const disabled = Color(0xFF756E80);
  static const scrim = Color(0xB315111C);
  static const cinematicScrim = Color(0xEE020B18);
  static const posterScrim = Color(0xE615111C);
  static const primaryGlow = Color(0x33542078);

  // Compatibility aliases for feature widgets awaiting phased migration.
  static const background = lightBackground;
  static const surface = lightSurface;
  static const surfaceElevated = lightSecondarySurface;
  static const primary = lightPrimary;
  static const primaryDark = lightPrimaryPressed;
  static const lavender = lightSecondary;
  static const text = lightText;
  static const textSecondary = lightTextSecondary;
  static const readerPaper = lightReadingBackground;
  static const readerPaperAlt = Color(0xFFF1E9D9);
  static const readerInk = lightReadingText;
  static const readerMuted = Color(0xFF6D6572);
  static const lightSurfaceElevated = lightSurface;
  static const lightAccent = lightSecondary;
}

abstract final class AppSpacing {
  static const space4 = 4.0;
  static const space8 = 8.0;
  static const space12 = 12.0;
  static const space16 = 16.0;
  static const space20 = 20.0;
  static const space24 = 24.0;
  static const space32 = 32.0;
  static const space40 = 40.0;
  static const xxs = space4;
  static const xs = space8;
  static const sm = space12;
  static const md = space16;
  static const ml = space20;
  static const lg = space24;
  static const xl = space32;
  static const xxl = space40;
}

abstract final class AppRadii {
  static const small = 8.0;
  static const input = 12.0;
  static const card = 16.0;
  static const large = 20.0;
  static const pill = 999.0;
  static const xs = small;
  static const sm = small;
  static const md = input;
  static const lg = card;
  static const xl = large;
}

abstract final class AppSizes {
  static const inputHeight = 56.0;
  static const inputIcon = 16.0;
  static const minTouchTarget = 48.0;
  static const buttonHeight = 60.0;
  static const contentMaxWidth = 440.0;
  static const splashMark = 88.0;
  static const splashIcon = 56.0;
}

abstract final class AppMotion {
  static const quick = Duration(milliseconds: 200);
  static const standard = Duration(milliseconds: 300);
  static const ambient = Duration(milliseconds: 1600);
}

abstract final class AppHome {
  static const heroHeight = 296.0;
  static const glassBlur = 18.0;
  static const writerAvatar = 56.0;
  static const writerWidth = 76.0;
}

abstract final class AppStoryLayout {
  static const pageInset = AppSpacing.lg;
  static const readerInset = pageInset;
  static const coverAspectRatio = 3 / 4;
  static const gridMaxWidth = 1200.0;
  static const gridSpacing = AppSpacing.md;
  static const readerCoverHeight = 144.0;
  static const readingColumnMaxWidth = 680.0;
  static const readerChromeMaxWidth = 780.0;

  static int columnsFor(double width) {
    if (width < 260) return 1;
    if (width < 600) return 2;
    if (width < 840) return 3;
    if (width < 1100) return 4;
    if (width < 1160) return 5;
    return 6;
  }
}

@immutable
class AppReadingPalette {
  const AppReadingPalette({
    required this.background,
    required this.text,
    required this.secondaryText,
    required this.border,
    required this.accent,
  });

  final Color background;
  final Color text;
  final Color secondaryText;
  final Color border;
  final Color accent;

  static const light = AppReadingPalette(
    background: Color(0xFFFFFFFF),
    text: AppColors.lightText,
    secondaryText: AppColors.lightTextSecondary,
    border: AppColors.lightBorder,
    accent: AppColors.lightPrimary,
  );

  static const sepia = AppReadingPalette(
    background: AppColors.lightReadingBackground,
    text: Color(0xFF382F27),
    secondaryText: Color(0xFF766658),
    border: Color(0xFFDDD4C5),
    accent: AppColors.lightPrimary,
  );

  static const dark = AppReadingPalette(
    background: AppColors.darkReadingBackground,
    text: AppColors.darkReadingText,
    secondaryText: AppColors.darkTextSecondary,
    border: AppColors.darkBorder,
    accent: AppColors.darkPrimary,
  );
}

abstract final class AppPresence {
  static const dotSize = 8.0;
  static const online = Color(0xFF16804A);
  static const alone = AppColors.lightTextMuted;
}

abstract final class AppNavigation {
  static const height = 80.0;
  static const capsuleHeight = 64.0;
  static const maxWidth = 440.0;
  static const horizontalMargin = AppSpacing.md;
  static const verticalMargin = AppSpacing.xs;
  static const padding = 6.0;
  static const itemGap = AppSpacing.xxs;
  static const iconSize = 24.0;
  static const transition = Duration(milliseconds: 250);
  static const toastClearance = height + AppSpacing.md;
}

@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.primaryHover,
    required this.primaryPressed,
    required this.primaryButton,
    required this.onPrimaryButton,
    required this.secondarySurface,
    required this.primaryText,
    required this.secondaryText,
    required this.mutedText,
    required this.border,
    required this.readingBackground,
    required this.readingText,
    required this.success,
    required this.successContainer,
    required this.successBorder,
    required this.error,
    required this.errorContainer,
    required this.errorBorder,
    required this.warning,
    required this.warningContainer,
    required this.warningBorder,
    required this.information,
    required this.informationContainer,
    required this.informationBorder,
  });

  final Color primaryHover;
  final Color primaryPressed;
  final Color primaryButton;
  final Color onPrimaryButton;
  final Color secondarySurface;
  final Color primaryText;
  final Color secondaryText;
  final Color mutedText;
  final Color border;
  final Color readingBackground;
  final Color readingText;
  final Color success;
  final Color successContainer;
  final Color successBorder;
  final Color error;
  final Color errorContainer;
  final Color errorBorder;
  final Color warning;
  final Color warningContainer;
  final Color warningBorder;
  final Color information;
  final Color informationContainer;
  final Color informationBorder;

  static const light = AppThemeColors(
    primaryHover: AppColors.lightPrimaryHover,
    primaryPressed: AppColors.lightPrimaryPressed,
    primaryButton: AppColors.lightPrimary,
    onPrimaryButton: Colors.white,
    secondarySurface: AppColors.lightSecondarySurface,
    primaryText: AppColors.lightText,
    secondaryText: AppColors.lightTextSecondary,
    mutedText: AppColors.lightTextMuted,
    border: AppColors.lightBorder,
    readingBackground: AppColors.lightReadingBackground,
    readingText: AppColors.lightReadingText,
    success: AppColors.success,
    successContainer: AppColors.successContainer,
    successBorder: AppColors.successBorder,
    error: AppColors.error,
    errorContainer: AppColors.errorContainer,
    errorBorder: AppColors.errorBorder,
    warning: AppColors.warning,
    warningContainer: AppColors.warningContainer,
    warningBorder: AppColors.warningBorder,
    information: AppColors.information,
    informationContainer: AppColors.informationContainer,
    informationBorder: AppColors.informationBorder,
  );

  static const dark = AppThemeColors(
    primaryHover: Color(0xFF73439A),
    primaryPressed: Color(0xFF451961),
    primaryButton: AppColors.darkPrimaryButton,
    onPrimaryButton: AppColors.darkPrimaryButtonForeground,
    secondarySurface: AppColors.darkSecondarySurface,
    primaryText: AppColors.darkText,
    secondaryText: AppColors.darkTextSecondary,
    mutedText: AppColors.darkTextMuted,
    border: AppColors.darkBorder,
    readingBackground: AppColors.darkReadingBackground,
    readingText: AppColors.darkReadingText,
    success: AppColors.darkSuccess,
    successContainer: AppColors.darkSuccessContainer,
    successBorder: AppColors.darkSuccessBorder,
    error: AppColors.darkError,
    errorContainer: AppColors.darkErrorContainer,
    errorBorder: AppColors.darkErrorBorder,
    warning: AppColors.darkWarning,
    warningContainer: AppColors.darkWarningContainer,
    warningBorder: AppColors.darkWarningBorder,
    information: AppColors.darkInformation,
    informationContainer: AppColors.darkInformationContainer,
    informationBorder: AppColors.darkInformationBorder,
  );

  @override
  AppThemeColors copyWith({
    Color? primaryHover,
    Color? primaryPressed,
    Color? primaryButton,
    Color? onPrimaryButton,
    Color? secondarySurface,
    Color? primaryText,
    Color? secondaryText,
    Color? mutedText,
    Color? border,
    Color? readingBackground,
    Color? readingText,
    Color? success,
    Color? successContainer,
    Color? successBorder,
    Color? error,
    Color? errorContainer,
    Color? errorBorder,
    Color? warning,
    Color? warningContainer,
    Color? warningBorder,
    Color? information,
    Color? informationContainer,
    Color? informationBorder,
  }) => AppThemeColors(
    primaryHover: primaryHover ?? this.primaryHover,
    primaryPressed: primaryPressed ?? this.primaryPressed,
    primaryButton: primaryButton ?? this.primaryButton,
    onPrimaryButton: onPrimaryButton ?? this.onPrimaryButton,
    secondarySurface: secondarySurface ?? this.secondarySurface,
    primaryText: primaryText ?? this.primaryText,
    secondaryText: secondaryText ?? this.secondaryText,
    mutedText: mutedText ?? this.mutedText,
    border: border ?? this.border,
    readingBackground: readingBackground ?? this.readingBackground,
    readingText: readingText ?? this.readingText,
    success: success ?? this.success,
    successContainer: successContainer ?? this.successContainer,
    successBorder: successBorder ?? this.successBorder,
    error: error ?? this.error,
    errorContainer: errorContainer ?? this.errorContainer,
    errorBorder: errorBorder ?? this.errorBorder,
    warning: warning ?? this.warning,
    warningContainer: warningContainer ?? this.warningContainer,
    warningBorder: warningBorder ?? this.warningBorder,
    information: information ?? this.information,
    informationContainer: informationContainer ?? this.informationContainer,
    informationBorder: informationBorder ?? this.informationBorder,
  );

  @override
  AppThemeColors lerp(AppThemeColors? other, double t) {
    if (other == null) return this;
    return AppThemeColors(
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      primaryPressed: Color.lerp(primaryPressed, other.primaryPressed, t)!,
      primaryButton: Color.lerp(primaryButton, other.primaryButton, t)!,
      onPrimaryButton: Color.lerp(onPrimaryButton, other.onPrimaryButton, t)!,
      secondarySurface: Color.lerp(
        secondarySurface,
        other.secondarySurface,
        t,
      )!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      secondaryText: Color.lerp(secondaryText, other.secondaryText, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      border: Color.lerp(border, other.border, t)!,
      readingBackground: Color.lerp(
        readingBackground,
        other.readingBackground,
        t,
      )!,
      readingText: Color.lerp(readingText, other.readingText, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      successBorder: Color.lerp(successBorder, other.successBorder, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorContainer: Color.lerp(errorContainer, other.errorContainer, t)!,
      errorBorder: Color.lerp(errorBorder, other.errorBorder, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      warningBorder: Color.lerp(warningBorder, other.warningBorder, t)!,
      information: Color.lerp(information, other.information, t)!,
      informationContainer: Color.lerp(
        informationContainer,
        other.informationContainer,
        t,
      )!,
      informationBorder: Color.lerp(
        informationBorder,
        other.informationBorder,
        t,
      )!,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppThemeColors get appColors {
    final theme = Theme.of(this);
    return theme.extension<AppThemeColors>() ??
        (theme.brightness == Brightness.dark
            ? AppThemeColors.dark
            : AppThemeColors.light);
  }
}

abstract final class AppTheme {
  static final light = _build(Brightness.light, AppThemeColors.light);
  static final dark = _build(Brightness.dark, AppThemeColors.dark);

  static ThemeData _build(Brightness brightness, AppThemeColors colors) {
    final isDark = brightness == Brightness.dark;
    final background = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;
    final secondary = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightSecondary;
    final scheme =
        ColorScheme.fromSeed(
          seedColor: primary,
          brightness: brightness,
        ).copyWith(
          primary: primary,
          onPrimary: isDark ? AppColors.darkBackground : Colors.white,
          primaryContainer: colors.informationContainer,
          onPrimaryContainer: colors.information,
          secondary: secondary,
          onSecondary: isDark ? AppColors.darkBackground : Colors.white,
          secondaryContainer: colors.secondarySurface,
          onSecondaryContainer: colors.primaryText,
          surface: surface,
          onSurface: colors.primaryText,
          surfaceContainerHighest: colors.secondarySurface,
          onSurfaceVariant: colors.secondaryText,
          error: colors.error,
          onError: isDark ? AppColors.darkBackground : Colors.white,
          errorContainer: colors.errorContainer,
          onErrorContainer: colors.error,
          outline: colors.border,
          outlineVariant: colors.border,
          shadow: Colors.black,
          scrim: AppColors.scrim,
        );
    final textTheme = _textTheme(colors);
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.input),
      borderSide: BorderSide(color: colors.border),
    );
    final disabledBackground = colors.secondarySurface;
    final disabledForeground = colors.mutedText;

    ButtonStyle filledButtonStyle() => ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(
        Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return disabledBackground;
        if (states.contains(WidgetState.pressed)) return colors.primaryPressed;
        if (states.contains(WidgetState.hovered)) return colors.primaryHover;
        return colors.primaryButton;
      }),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? disabledForeground
            : colors.onPrimaryButton,
      ),
      textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      elevation: const WidgetStatePropertyAll(0),
    );

    return ThemeData(
      fontFamily: 'Outfit',
      brightness: brightness,
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      extensions: [colors],
      dividerColor: colors.border,
      disabledColor: disabledForeground,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        foregroundColor: colors.primaryText,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: textTheme.titleMedium,
      ),
      cardTheme: CardThemeData(
        color: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shadowColor: Colors.black.withValues(alpha: isDark ? .28 : .08),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: colors.border),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.large),
          side: BorderSide(color: colors.border),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.large),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        labelStyle: textTheme.bodyMedium,
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.mutedText),
        floatingLabelStyle: textTheme.bodyMedium?.copyWith(color: primary),
        errorStyle: textTheme.bodySmall?.copyWith(color: colors.error),
        helperStyle: textTheme.bodySmall,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: primary, width: 2),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.error),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
        disabledBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: colors.border),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(style: filledButtonStyle()),
      elevatedButtonTheme: ElevatedButtonThemeData(style: filledButtonStyle()),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? disabledForeground
                : primary,
          ),
          side: WidgetStateProperty.resolveWith(
            (states) => BorderSide(
              color: states.contains(WidgetState.disabled)
                  ? colors.border
                  : primary,
            ),
          ),
          overlayColor: WidgetStatePropertyAll(
            primary.withValues(alpha: isDark ? .18 : .08),
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size(AppSizes.minTouchTarget, AppSizes.minTouchTarget),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? disabledForeground
                : primary,
          ),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.secondarySurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colors.primaryText,
        ),
        actionTextColor: primary,
        disabledActionTextColor: colors.mutedText,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
          side: BorderSide(color: colors.border),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colors.informationContainer,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => textTheme.labelMedium?.copyWith(
            color: states.contains(WidgetState.selected)
                ? primary
                : colors.secondaryText,
          ),
        ),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: colors.informationContainer,
        selectedIconTheme: IconThemeData(color: primary),
        unselectedIconTheme: IconThemeData(color: colors.secondaryText),
        selectedLabelTextStyle: textTheme.labelMedium?.copyWith(color: primary),
        unselectedLabelTextStyle: textTheme.labelMedium,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        minTileHeight: AppSizes.minTouchTarget,
        iconColor: colors.secondaryText,
        textColor: colors.primaryText,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.input),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.secondarySurface,
        selectedColor: colors.informationContainer,
        disabledColor: colors.secondarySurface,
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(color: primary),
        side: BorderSide(color: colors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.pill),
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(
            Size.square(AppSizes.minTouchTarget),
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.disabled)
                ? colors.mutedText
                : colors.secondaryText,
          ),
          overlayColor: WidgetStatePropertyAll(
            primary.withValues(alpha: isDark ? .18 : .08),
          ),
          shape: const WidgetStatePropertyAll(CircleBorder()),
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: colors.error,
        textColor: isDark ? AppColors.darkBackground : Colors.white,
        textStyle: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      ),
      iconTheme: IconThemeData(color: colors.primaryText, size: 24),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: primary),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected) ? primary : null,
        ),
        side: BorderSide(color: colors.border, width: 1.5),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? primary
              : colors.secondaryText,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onPrimaryButton
              : colors.mutedText,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primaryButton
              : colors.secondarySurface,
        ),
        trackOutlineColor: WidgetStatePropertyAll(colors.border),
      ),
    );
  }

  static TextTheme _textTheme(AppThemeColors colors) => TextTheme(
    displayLarge: _style(32, FontWeight.w600, colors.primaryText, 1.2),
    displayMedium: _style(32, FontWeight.w600, colors.primaryText, 1.2),
    displaySmall: _style(32, FontWeight.w600, colors.primaryText, 1.2),
    headlineLarge: _style(26, FontWeight.w600, colors.primaryText, 1.25),
    headlineMedium: _style(20, FontWeight.w500, colors.primaryText, 1.3),
    headlineSmall: _style(20, FontWeight.w500, colors.primaryText, 1.3),
    titleLarge: _style(20, FontWeight.w500, colors.primaryText, 1.3),
    titleMedium: _style(16, FontWeight.w500, colors.primaryText, 1.35),
    titleSmall: _style(16, FontWeight.w500, colors.primaryText, 1.35),
    bodyLarge: _style(16, FontWeight.w400, colors.primaryText, 1.5),
    bodyMedium: _style(14, FontWeight.w400, colors.secondaryText, 1.5),
    bodySmall: _style(12, FontWeight.w400, colors.mutedText, 1.45),
    labelLarge: _style(14, FontWeight.w500, colors.primaryText, 1.3),
    labelMedium: _style(12, FontWeight.w400, colors.secondaryText, 1.3),
    labelSmall: _style(12, FontWeight.w400, colors.mutedText, 1.3),
  );

  static TextStyle _style(
    double size,
    FontWeight weight,
    Color color,
    double height,
  ) => TextStyle(
    fontSize: size,
    height: height,
    fontWeight: weight,
    color: color,
  );
}
