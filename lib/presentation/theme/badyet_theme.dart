import 'package:material_ui/material_ui.dart';

/// Plain-paper light and dark Material 3 themes for Bádyet.
///
/// Emphasizes high contrast, legible typography at large text scales,
/// clean hairline dividers, and zero visual clutter.
class BadyetTheme {
  BadyetTheme._();

  static const Color _lightPaper = Color(0xFFFAF9F6);
  static const Color _lightCard = Color(0xFFFFFFFF);
  static const Color _lightInk = Color(0xFF1A1D1F);
  static const Color _lightAccent = Color(0xFF1F5E4B);
  static const Color _lightHairline = Color(0xFFE3E1DC);
  static const Color _lightError = Color(0xFFB42318);

  static const Color _darkPaper = Color(0xFF141618);
  static const Color _darkCard = Color(0xFF1C2024);
  static const Color _darkInk = Color(0xFFECEAE4);
  static const Color _darkAccent = Color(0xFF63B99D);
  static const Color _darkHairline = Color(0xFF2D3238);
  static const Color _darkError = Color(0xFFF07167);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _lightAccent,
      brightness: Brightness.light,
      surface: _lightPaper,
      onSurface: _lightInk,
      error: _lightError,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _lightPaper,
      cardTheme: CardThemeData(
        color: _lightCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: _lightHairline),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: _lightHairline,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _lightCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _lightHairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _lightHairline),
        ),
      ),
    );
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _darkAccent,
      brightness: Brightness.dark,
      surface: _darkPaper,
      onSurface: _darkInk,
      error: _darkError,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _darkPaper,
      cardTheme: CardThemeData(
        color: _darkCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: _darkHairline),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: _darkHairline,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _darkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _darkHairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _darkHairline),
        ),
      ),
    );
  }
}
