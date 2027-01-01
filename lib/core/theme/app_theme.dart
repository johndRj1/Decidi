import 'package:flutter/material.dart';

class AppColors {
  static const navy = Color(0xFF172554);
  static const blue = Color(0xFF4F6BED);
  static const purple = Color(0xFF8B5CF6);
  static const background = Color(0xFFF8FAFC);
  static const text = Color(0xFF172033);
  static const textSecondary = Color(0xFF64748B);
}

class AppTheme {
  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final scheme = ColorScheme.fromSeed(seedColor: AppColors.blue, brightness: b).copyWith(
      primary: isDark ? const Color(0xFFA5B4FC) : AppColors.blue,
      onPrimary: isDark ? AppColors.navy : Colors.white,
      secondary: AppColors.purple,
      surface: isDark ? const Color(0xFF0F172A) : AppColors.background,
      onSurface: isDark ? const Color(0xFFF1F5F9) : AppColors.text,
      onSurfaceVariant: isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary,
      surfaceContainerLow: isDark ? const Color(0xFF1E293B) : Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(backgroundColor: scheme.surface, centerTitle: false),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }
}
