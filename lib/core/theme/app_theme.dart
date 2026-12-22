import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_type.dart';

/// Dark Luxury / Oura & Whoop Material 3 theme.
/// Solid matte surfaces, 1px hairline borders, crisp pill CTAs, zero gradients.
abstract class AppTheme {
  static const double radius = 16;
  static const double radiusLg = 18;

  static ThemeData light() => _base(Brightness.light);
  static ThemeData dark() => _base(Brightness.dark);

  static ThemeData _base(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final bg = isDark ? AppColors.paperDark : AppColors.paper;
    final surface = isDark ? AppColors.surfaceDark : AppColors.surface;
    final recess = isDark ? AppColors.recessDark : AppColors.recess;
    final nav = isDark ? AppColors.navDark : AppColors.navLight;
    final ink = isDark ? AppColors.inkDark : AppColors.ink;
    final muted = isDark ? AppColors.mutedDark : AppColors.muted;
    final faint = isDark ? AppColors.faintDark : AppColors.faint;
    final line = isDark ? AppColors.hairlineDark : AppColors.hairline;
    final lineStrong = isDark
        ? AppColors.hairlineStrongDark
        : AppColors.hairlineStrong;
    final sage = isDark ? AppColors.sage : AppColors.sageLight;
    final onCta = isDark ? AppColors.paperDark : const Color(0xFFF8F8F6);

    final scheme = ColorScheme(
      brightness: brightness,
      primary: sage,
      onPrimary: isDark ? const Color(0xFF07160F) : Colors.white,
      primaryContainer: isDark
          ? AppColors.sageSoftDark
          : AppColors.sageSoftLight,
      onPrimaryContainer: sage,
      secondary: isDark ? AppColors.champagne : AppColors.champagneLight,
      onSecondary: isDark ? AppColors.paperDark : Colors.white,
      surface: surface,
      onSurface: ink,
      onSurfaceVariant: muted,
      surfaceContainerLowest: nav,
      surfaceContainerLow: recess,
      surfaceContainer: surface,
      surfaceContainerHigh: isDark
          ? const Color(0xFF171A20)
          : const Color(0xFFF0EEE9),
      surfaceContainerHighest: isDark
          ? const Color(0xFF1D2128)
          : const Color(0xFFE7E5DF),
      outline: lineStrong,
      outlineVariant: line,
      error: AppColors.rejected,
      onError: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      fontFamily: AppType.sans,
      textTheme: _textTheme(ink, muted),
      dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: bg,
        surfaceTintColor: Colors.transparent,
        foregroundColor: ink,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        titleTextStyle: TextStyle(
          fontFamily: AppType.sans,
          fontSize: 22,
          fontWeight: FontWeight.w500,
          letterSpacing: -0.5,
          color: ink,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: line),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: onCta,
          disabledBackgroundColor: lineStrong,
          disabledForegroundColor: muted,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: AppType.sans,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: onCta,
          disabledBackgroundColor: lineStrong,
          disabledForegroundColor: muted,
          minimumSize: const Size.fromHeight(52),
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: AppType.sans,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: ink,
          backgroundColor: surface,
          side: BorderSide(color: lineStrong),
          textStyle: const TextStyle(
            fontFamily: AppType.sans,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: sage,
          textStyle: const TextStyle(
            fontFamily: AppType.sans,
            fontSize: 13.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: recess,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        hintStyle: AppType.body.copyWith(color: faint),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: sage, width: 1.4),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: lineStrong),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          side: BorderSide(color: lineStrong),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: ink,
        side: BorderSide(color: line),
        labelStyle: AppType.monoSmall.copyWith(color: muted),
        shape: const StadiumBorder(),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? const Color(0xFF1D2128) : ink,
        contentTextStyle: AppType.body.copyWith(
          color: isDark ? ink : Colors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: lineStrong),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: sage,
        linearTrackColor: isDark
            ? const Color(0x14FFFFFF)
            : const Color(0x140F172A),
      ),
    );
  }

  static TextTheme _textTheme(Color ink, Color muted) {
    TextStyle c(TextStyle s) => s.copyWith(color: ink);
    return TextTheme(
      headlineSmall: c(AppType.screenTitle),
      titleLarge: c(AppType.screenTitle),
      titleMedium: c(AppType.heading),
      bodyLarge: c(AppType.body),
      bodyMedium: c(AppType.body),
      bodySmall: AppType.caption.copyWith(color: muted),
      labelLarge: c(AppType.bodyStrong),
      labelSmall: AppType.label.copyWith(color: muted),
    );
  }
}
