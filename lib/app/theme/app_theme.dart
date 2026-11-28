import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFFFFFFFF);
  static const surface = Color(0xFFF8F5FA);
  static const surfaceElevated = Color(0xFFF0EAF4);
  static const primary = Color(0xFF500071);
  static const primaryDark = Color(0xFF390051);
  static const lavender = Color(0xFF71328C);
  static const text = Color(0xFF24132D);
  static const textSecondary = Color(0xFF665B6C);
  static const onArtwork = Color(0xFFFFFFFF);
  static const darkBackground = Color(0xFF11101E);
  static const darkSurface = Color(0xFF1C1930);
  static const darkText = Color(0xFFF5F3FF);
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

  static const lightBackground = background;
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
  static const pill = 999.0;
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
}

abstract final class AppSizes {
  static const inputHeight = 64.0;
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
  static const columns = 2;
  static const coverAspectRatio = 1.6;
  static const gridMaxWidth = 640.0;
  static const readerCoverHeight = 144.0;
}

abstract final class AppNotifications {
  static const iconSize = 24.0;
  static const background = Color(0xFF2C2C2C);
  static const card = Color(0xFF414141);
  static const readCard = Color(0xFF373737);
  static const iconSurface = Color(0xFF303030);
  static const text = Color(0xFFF6F6F6);
  static const muted = Color(0xFFBCBCBC);
}

abstract final class AppPresence {
  static const dotSize = 8.0;
  static const online = Color(0xFF16804A);
  static const alone = Color(0xFFC62828);
}

abstract final class AppNavigation {
  // Legacy names, kept so nothing else breaks.
  static const height = 80.0;
  static const iconSlot = 44.0;
  static const bookmarkWidth = 44.0;
  static const bookmarkHeight = 40.0;
  static const widthFraction = .7;

  // Glass dock.
  static const accent = Color(0xFF5A14FF); // violet from the reference
  static const circle = 64.0; // diameter of each bubble
  static const pad = 8.0; // dock inner padding (circle + 2 * pad = 80)
  static const gap = 8.0; // space between bubbles (bubbles / ring)
  static const overlap = 14.0; // how far circles overlap (expanded)
  static const neckRatio = 2.7; // blob: bump spacing / bump radius
  static const travel = Duration(milliseconds: 520);
  static const entrance = Duration(milliseconds: 650);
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
        foregroundColor: AppColors.onArtwork,
        minimumSize: const Size(48, AppSizes.buttonHeight),
        textStyle: const TextStyle(
          fontFamily: 'Outfit',
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    scaffoldBackgroundColor: AppColors.darkBackground,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.primary,
      secondary: AppColors.lavender,
      surface: AppColors.darkSurface,
      error: AppColors.error,
      onPrimary: AppColors.onArtwork,
      onSurface: AppColors.darkText,
    ),
    textTheme: _textTheme(
      text: AppColors.darkText,
      secondaryText: AppColors.textSecondary,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkSurface,
      labelStyle: const TextStyle(color: AppColors.textSecondary),
      floatingLabelStyle: const TextStyle(color: AppColors.lavender),
      errorStyle: const TextStyle(color: AppColors.error),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        borderSide: const BorderSide(color: AppColors.disabled),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        borderSide: const BorderSide(color: AppColors.surfaceElevated),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 22,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onArtwork,
        disabledBackgroundColor: AppColors.disabled,
        textStyle: const TextStyle(
          fontFamily: 'Outfit',
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
        foregroundColor: AppColors.lavender,
        side: const BorderSide(color: AppColors.primary),
        shape: const StadiumBorder(),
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
      backgroundColor: AppColors.darkSurface,
      indicatorColor: AppColors.primaryDark,
    ),
    cardTheme: CardThemeData(
      color: AppColors.darkSurface,
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
    ),
    iconTheme: const IconThemeData(color: AppColors.darkText, size: 24),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.lavender,
    ),
  );

  static final light = ThemeData(
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onArtwork,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Outfit',
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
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
        borderRadius: BorderRadius.circular(AppRadii.pill),
        borderSide: const BorderSide(color: AppColors.lightBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        borderSide: BorderSide(
          color: AppColors.lightBorder.withValues(alpha: .42),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        borderSide: const BorderSide(color: AppColors.lightPrimary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        borderSide: const BorderSide(color: Color(0xFFB4233D)),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 22,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
        backgroundColor: AppColors.lightPrimary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0xFFD8D3E2),
        disabledForegroundColor: AppColors.lightTextSecondary,
        textStyle: const TextStyle(
          fontFamily: 'Outfit',
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        shape: const StadiumBorder(),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(AppSizes.minTouchTarget, AppSizes.buttonHeight),
        foregroundColor: AppColors.lightPrimary,
        side: const BorderSide(color: AppColors.lightPrimary),
        shape: const StadiumBorder(),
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
