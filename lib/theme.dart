import 'package:flutter/material.dart';

/// Modern soft glass palette — light & dark (bukan neo-brutalism)
class AppColors {
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color ink;
  final Color muted;
  final Color border;
  final Color primary;
  final Color primarySoft;
  final Color success;
  final Color warning;
  final Color danger;
  final Color glass;
  final Color glassBorder;
  final Color shadow;
  final Brightness brightness;

  const AppColors({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.ink,
    required this.muted,
    required this.border,
    required this.primary,
    required this.primarySoft,
    required this.success,
    required this.warning,
    required this.danger,
    required this.glass,
    required this.glassBorder,
    required this.shadow,
    required this.brightness,
  });

  static const light = AppColors(
    bg: Color(0xFFF5F7FB),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFEEF2F8),
    ink: Color(0xFF0F172A),
    muted: Color(0xFF64748B),
    border: Color(0xFFE2E8F0),
    primary: Color(0xFF0EA5E9),
    primarySoft: Color(0xFFE0F2FE),
    success: Color(0xFF10B981),
    warning: Color(0xFFF59E0B),
    danger: Color(0xFFEF4444),
    glass: Color(0xCCFFFFFF),
    glassBorder: Color(0x66FFFFFF),
    shadow: Color(0x140F172A),
    brightness: Brightness.light,
  );

  static const dark = AppColors(
    bg: Color(0xFF0B1220),
    surface: Color(0xFF151C2C),
    surface2: Color(0xFF1C2538),
    ink: Color(0xFFF1F5F9),
    muted: Color(0xFF94A3B8),
    border: Color(0xFF2A3548),
    primary: Color(0xFF38BDF8),
    primarySoft: Color(0xFF0C4A6E),
    success: Color(0xFF34D399),
    warning: Color(0xFFFBBF24),
    danger: Color(0xFFF87171),
    glass: Color(0xCC151C2C),
    glassBorder: Color(0x33FFFFFF),
    shadow: Color(0x66000000),
    brightness: Brightness.dark,
  );
}

class AppTheme {
  static ThemeData of(AppColors c) {
    final scheme = ColorScheme(
      brightness: c.brightness,
      primary: c.primary,
      onPrimary: Colors.white,
      secondary: c.primarySoft,
      onSecondary: c.ink,
      error: c.danger,
      onError: Colors.white,
      surface: c.surface,
      onSurface: c.ink,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: c.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.bg,
      textTheme: TextTheme(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: c.ink, height: 1.15),
        titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: c.ink, height: 1.2),
        titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: c.ink, height: 1.25),
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: c.ink, height: 1.4),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: c.muted, height: 1.4),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: c.ink),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: c.ink,
        centerTitle: false,
      ),
      dividerColor: c.border,
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.ink,
        contentTextStyle: TextStyle(color: c.bg),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

extension ThemeX on BuildContext {
  AppColors get c {
    final dark = Theme.of(this).brightness == Brightness.dark;
    return dark ? AppColors.dark : AppColors.light;
  }
}
