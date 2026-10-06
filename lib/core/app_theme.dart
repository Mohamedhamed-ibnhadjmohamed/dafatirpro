import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFF006F7B);
  static const secondary = Color(0xFF00A286);
  static const accent = Color(0xFF7C3AED);
  static const success = Color(0xFF82D27B);
  static const warning = Color(0xFFF9F871);
  static const danger = Color(0xFFFF5A5F);
  static const background = Color(0xFF0B1220);
  static const surface = Color(0xFF003D54);
  static const textLight = Color(0xFFE6F1F2);
  static const onSurfaceLight = Color(0xFF1F2937);
  static const backgroundLight = Color(0xFFF0F4FF);
  static const surfaceLight = Color(0xFFF8FAFC);
}

class AppRadius {
  static const sm = 10.0;
  static const md = 16.0;
  static const lg = 24.0;
}

class AppTheme {
  static ThemeData _base(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
      surface: isDark ? AppColors.surface : AppColors.surfaceLight,
      error: AppColors.danger,
    ).copyWith(
      secondary: AppColors.secondary,
      tertiary: AppColors.accent,
      onSecondary: Colors.white,
      onSurface: isDark ? AppColors.textLight : AppColors.onSurfaceLight,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark ? AppColors.background : AppColors.backgroundLight,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppColors.surface : Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.inter(
          color: isDark ? AppColors.textLight : AppColors.onSurfaceLight,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      cardTheme: CardThemeData(
        color: isDark ? AppColors.surface : Colors.white,
        elevation: isDark ? 4 : 2,
        margin: const EdgeInsets.all(8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
        shadowColor: isDark ? Colors.black54 : Colors.black26,
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: colorScheme.tertiary.withValues(alpha: isDark ? 0.2 : 0.15),
        backgroundColor: isDark ? AppColors.surface : Colors.white,
        elevation: isDark ? 4 : 2,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: colorScheme.tertiary);
          }
          return GoogleFonts.inter(fontSize: 12, color: colorScheme.onSurface.withValues(alpha: 0.6));
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        indicatorColor: colorScheme.tertiary.withValues(alpha: isDark ? 0.2 : 0.15),
        backgroundColor: isDark ? AppColors.surface : Colors.white,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: isDark ? AppColors.secondary : AppColors.accent,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      textTheme: GoogleFonts.interTextTheme().apply(
        bodyColor: isDark ? AppColors.textLight : AppColors.onSurfaceLight,
        displayColor: isDark ? AppColors.textLight : AppColors.onSurfaceLight,
      ),
      iconTheme: IconThemeData(color: isDark ? AppColors.textLight : Colors.black87),
      dividerTheme: DividerThemeData(
        color: (isDark ? AppColors.textLight : AppColors.onSurfaceLight).withValues(alpha: 0.12),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppColors.surface.withValues(alpha: 0.5) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.danger),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  static final darkTheme = _base(Brightness.dark);
  static final lightTheme = _base(Brightness.light);
}
