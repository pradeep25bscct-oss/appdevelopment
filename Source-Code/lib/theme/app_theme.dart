import 'package:material_ui/material_ui.dart';

/// Balanced mid-tone glassmorphism palette tailored for Women & Child Development.
/// Designed to feel calm, warm, and reassuring — neither too dark nor too bright.
abstract final class AppColors {
  // Balanced twilight-slate & muted plum backdrop (mid-luminance)
  static const bgTop = Color(0xFF334457);
  static const bgMid = Color(0xFF42506A);
  static const bgBottom = Color(0xFF4E465F);

  // Soft ambient light orbs behind frosted glass
  static const orbRose = Color(0xFFEFA5B8);
  static const orbMint = Color(0xFF81CFC3);
  static const orbAmber = Color(0xFFF3C68A);
  static const orbLavender = Color(0xFFB7A8E8);

  // Accents
  static const rose = Color(0xFFF3A6B8);
  static const roseDeep = Color(0xFFE07D96);
  static const mint = Color(0xFF84D6C8);
  static const amber = Color(0xFFF5C97B);
  static const coral = Color(0xFFF28C96);
  static const lavender = Color(0xFFC5B8F3);

  // Glass surface tokens (enhanced frosted translucency & crisp highlight edge)
  static const glassFill = Color(0x2BFFFFFF);
  static const glassFillStrong = Color(0x38FFFFFF);
  static const glassFillSubtle = Color(0x1CFFFFFF);
  static const glassBorder = Color(0x52FFFFFF);
  static const glassBorderSoft = Color(0x34FFFFFF);

  // High-contrast readable text on mid-tone glass
  static const textPrimary = Color(0xFFF9F7FA);
  static const textSecondary = Color(0xFFD5DCE6);
  static const textMuted = Color(0xFFB4C0D0);
}

abstract final class AppTheme {
  static ThemeData get theme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.rose,
      brightness: Brightness.dark,
      primary: AppColors.rose,
      onPrimary: const Color(0xFF2B2130),
      secondary: AppColors.mint,
      onSecondary: const Color(0xFF15302E),
      tertiary: AppColors.amber,
      error: AppColors.coral,
      surface: AppColors.bgMid,
      onSurface: AppColors.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.transparent,
      canvasColor: AppColors.bgMid,
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
          letterSpacing: -0.5,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
          letterSpacing: -0.3,
        ),
        titleLarge: TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 15.5,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          color: AppColors.textSecondary,
          height: 1.4,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: AppColors.textMuted,
          height: 1.3,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColors.textPrimary,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x20FFFFFF),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.glassBorderSoft),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.glassBorderSoft),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.rose, width: 1.4),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xE6334457),
        contentTextStyle: const TextStyle(color: AppColors.textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.glassBorder),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xF03A4A60),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.glassBorder),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xF238475C),
        modalBackgroundColor: Color(0xF238475C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }
}
