import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFF11101E);
  static const surface = Color(0xFF1C1930);
  static const surfaceElevated = Color(0xFF28233F);
  static const primary = Color(0xFF500071);
  static const primaryDark = Color(0xFF390051);
  static const lavender = Color(0xFFC5A3FF);
  static const text = Color(0xFFF5F3FF);
  static const textSecondary = Color(0xFFB9B4CA);
  static const error = Color(0xFFFF5C77);
  static const success = Color(0xFF3DDC97);
  static const warning = Color(0xFFFFBE55);
  static const disabled = Color(0xFF676274);
  static const scrim = Color(0xB311101E);
  static const cinematicScrim = Color(0xEE020B18);
  static const posterScrim = Color(0xE611101E);
  static const primaryGlow = Color(0x66500071);
  static const readerPaper = Color(0xFFF4EFE6);
  static const readerPaperAlt = Color(0xFFEBE2D4);
  static const readerInk = Color(0xFF241D2E);
  static const readerMuted = Color(0xFF6C6073);

  static const lightBackground = Color(0xFFFBF8FF);
  static const lightSurface = Color(0xFFF0EAF8);
  static const lightSurfaceElevated = Color(0xFFFFFFFF);
  static const lightPrimary = primary;
  static const lightAccent = Color(0xFF8E7CC3);
  static const lightText = Color(0xFF2F2A55);
  static const lightTextSecondary = Color(0xFF5E5879);
  static const lightBorder = Color(0xFF6D63A7);
}

abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}

abstract final class AppRadii {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

abstract final class AppSizes {
  static const minTouchTarget = 48.0;
  static const buttonHeight = 52.0;
  static const contentMaxWidth = 440.0;
  static const splashMark = 88.0;
  static const splashIcon = 56.0;
}

abstract final class AppMotion {
  static const quick = Duration(milliseconds: 200);
  static const standard = Duration(milliseconds: 300);
  static const ambient = Duration(milliseconds: 1600);
}

abstract final class AppTheme {
  static TextTheme _textTheme({
    required Color text,
    required Color secondaryText,
  }) => TextTheme(
    displaySmall: TextStyle(
      fontSize: 24,
      height: 1.2,
      fontWeight: FontWeight.w700,
      color: text,
    ),
    headlineSmall: TextStyle(
      fontSize: 20,
      height: 1.25,
      fontWeight: FontWeight.w700,
      color: text,
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: text,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: text,
    ),
    bodyLarge: TextStyle(fontSize: 15, height: 1.6, color: text),
    bodyMedium: TextStyle(fontSize: 14, height: 1.5, color: secondaryText),
    labelLarge: TextStyle(
      fontSize: 13,
      height: 1.3,
      fontWeight: FontWeight.w600,
      color: text,
    ),
  );

  static final dark = ThemeData(
    fontFamily: 'Outfit',
    brightness: Brightness.dark,
    useMaterial3: true,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.text,
        minimumSize: const Size(48, 48),
        textStyle: const TextStyle(
          fontFamily: 'Outfit',
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
    ),
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.lavender,
      surface: AppColors.surface,
      error: AppColors.error,
      onPrimary: AppColors.text,
      onSurface: AppColors.text,
    ),
    textTheme: _textTheme(
      text: AppColors.text,
      secondaryText: AppColors.textSecondary,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      floatingLabelStyle: const TextStyle(color: AppColors.lavender),
      errorStyle: const TextStyle(color: AppColors.error),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: AppColors.disabled),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: AppColors.surfaceElevated),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.text,
        disabledBackgroundColor: AppColors.disabled,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
        foregroundColor: AppColors.lavender,
        side: const BorderSide(color: AppColors.primary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(
          AppSizes.minTouchTarget,
          AppSizes.minTouchTarget,
        ),
        foregroundColor: AppColors.lavender,
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primaryDark,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
    ),
    iconTheme: const IconThemeData(color: AppColors.text, size: 24),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.lavender,
    ),
  );

  static final light = ThemeData(
    fontFamily: 'Outfit',
    brightness: Brightness.light,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.lightBackground,
    colorScheme: const ColorScheme.light(
      primary: AppColors.lightPrimary,
      primaryContainer: Color(0xFFE1D7F0),
      secondary: AppColors.lightAccent,
      secondaryContainer: AppColors.lightSurface,
      surface: AppColors.lightSurfaceElevated,
      error: Color(0xFFB4233D),
      onPrimary: Colors.white,
      onPrimaryContainer: AppColors.lightText,
      onSecondary: AppColors.lightText,
      onSecondaryContainer: AppColors.lightText,
      onSurface: AppColors.lightText,
    ),
    textTheme: _textTheme(
      text: AppColors.lightText,
      secondaryText: AppColors.lightTextSecondary,
    ),
    dividerColor: AppColors.lightAccent.withValues(alpha: .24),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.lightSurfaceElevated,
      labelStyle: const TextStyle(color: AppColors.lightTextSecondary),
      floatingLabelStyle: const TextStyle(color: AppColors.lightPrimary),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: BorderSide(
          color: AppColors.lightBorder.withValues(alpha: .42),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: AppColors.lightPrimary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        borderSide: const BorderSide(color: Color(0xFFB4233D)),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
        backgroundColor: AppColors.lightPrimary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFD8D3E2),
        disabledForegroundColor: AppColors.lightTextSecondary,
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
        foregroundColor: AppColors.lightPrimary,
        side: const BorderSide(color: AppColors.lightPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(
          AppSizes.minTouchTarget,
          AppSizes.minTouchTarget,
        ),
        foregroundColor: AppColors.lightPrimary,
      ),
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: AppColors.lightSurfaceElevated,
      indicatorColor: Color(0xFFE1D7F0),
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(color: AppColors.lightText, fontWeight: FontWeight.w600),
      ),
    ),
    navigationRailTheme: const NavigationRailThemeData(
      backgroundColor: AppColors.lightSurfaceElevated,
      indicatorColor: Color(0xFFE1D7F0),
      selectedIconTheme: IconThemeData(color: AppColors.lightPrimary),
    ),
    cardTheme: CardThemeData(
      color: AppColors.lightSurfaceElevated,
      elevation: 2,
      shadowColor: AppColors.lightPrimary.withValues(alpha: .12),
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        side: BorderSide(color: AppColors.lightAccent.withValues(alpha: .18)),
      ),
    ),
    iconTheme: const IconThemeData(color: AppColors.lightText, size: 24),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.lightPrimary,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Colors.white
            : AppColors.lightTextSecondary,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? AppColors.lightPrimary
            : AppColors.lightSurface,
      ),
    ),
  );
}
