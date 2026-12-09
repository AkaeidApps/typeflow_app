import 'package:flutter/material.dart';

abstract final class TypeflowColors {
  static const green = Color(0xFF0BE881);
  static const ink = Color(0xFF14231B);
  static const background = Color(0xFFF7FAF8);
  static const secondary = Color(0xFF66756D);
  static const border = Color(0xFFE5EEE9);
  static const softGreen = Color(0xFFE9FFF4);
  static const error = Color(0xFFE85959);
}

abstract final class TypeflowTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final surface = isDark ? const Color(0xFF1B2821) : Colors.white;
    final background = isDark
        ? const Color(0xFF101A14)
        : TypeflowColors.background;
    final foreground = isDark ? const Color(0xFFF2F8F4) : TypeflowColors.ink;
    final outline = isDark ? const Color(0xFF304138) : TypeflowColors.border;
    final scheme = ColorScheme.fromSeed(
      seedColor: TypeflowColors.green,
      brightness: brightness,
      primary: TypeflowColors.green,
      onPrimary: const Color(0xFF092417),
      surface: surface,
      onSurface: foreground,
      error: TypeflowColors.error,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      cardColor: surface,
      dividerColor: outline,
      textTheme: ThemeData(brightness: brightness).textTheme.apply(
        bodyColor: foreground,
        displayColor: foreground,
        fontFamily: 'Manrope',
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: TypeflowColors.green, width: 1.5),
        ),
      ),
    );
  }
}
