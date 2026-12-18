import 'package:material_ui/material_ui.dart';

import 'badyet_paper_theme.dart';

/// Builds Bádyet's tactile Pen & Paper Material 3 [ThemeData] from any
/// [BadyetPaperTokens] preset.
///
/// Emphasizes transparent paper-through surfaces, crisp hairline rulings,
/// underline ink inputs, and tabular numeric alignment.
class BadyetTheme {
  BadyetTheme._();

  static ThemeData fromTokens(BadyetPaperTokens tokens) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: tokens.primaryInk,
      brightness: tokens.brightness,
      surface: tokens.paperColor,
      onSurface: tokens.primaryInk,
      error: tokens.committedColor,
    );

    final colorScheme = baseScheme.copyWith(
      primary: tokens.primaryInk,
      onPrimary: tokens.paperColor,
      secondary: tokens.secondaryInk,
      onSecondary: tokens.paperColor,
      surface: tokens.paperColor,
      onSurface: tokens.primaryInk,
      onSurfaceVariant: tokens.mutedInk,
      outline: tokens.rulingColor,
      outlineVariant: tokens.rulingColor,
      error: tokens.committedColor,
      surfaceContainerLowest: tokens.paperColor,
      surfaceContainerLow: tokens.paperColor,
      surfaceContainer: tokens.paperColor,
      surfaceContainerHigh: tokens.paperColor,
      surfaceContainerHighest: tokens.paperColor,
    );

    final baseTextTheme = tokens.brightness == Brightness.dark
        ? Typography.material2021().white
        : Typography.material2021().black;

    const tabularFeatures = <FontFeature>[FontFeature.tabularFigures()];

    TextStyle? withInk(
      TextStyle? style,
      Color color, {
      bool tabular = false,
    }) {
      return style?.copyWith(
        color: color,
        fontFeatures: tabular ? tabularFeatures : style.fontFeatures,
      );
    }

    final textTheme = baseTextTheme.copyWith(
      displayLarge: withInk(baseTextTheme.displayLarge, tokens.primaryInk, tabular: true),
      displayMedium: withInk(baseTextTheme.displayMedium, tokens.primaryInk, tabular: true),
      displaySmall: withInk(baseTextTheme.displaySmall, tokens.primaryInk, tabular: true),
      headlineLarge: withInk(baseTextTheme.headlineLarge, tokens.primaryInk, tabular: true),
      headlineMedium: withInk(baseTextTheme.headlineMedium, tokens.primaryInk, tabular: true),
      headlineSmall: withInk(baseTextTheme.headlineSmall, tokens.primaryInk, tabular: true),
      titleLarge: withInk(baseTextTheme.titleLarge, tokens.primaryInk, tabular: true),
      titleMedium: withInk(baseTextTheme.titleMedium, tokens.primaryInk, tabular: true),
      titleSmall: withInk(baseTextTheme.titleSmall, tokens.secondaryInk, tabular: true),
      bodyLarge: withInk(baseTextTheme.bodyLarge, tokens.primaryInk, tabular: true),
      bodyMedium: withInk(baseTextTheme.bodyMedium, tokens.secondaryInk, tabular: true),
      bodySmall: withInk(baseTextTheme.bodySmall, tokens.mutedInk, tabular: true),
      labelLarge: withInk(baseTextTheme.labelLarge, tokens.primaryInk, tabular: true),
      labelMedium: withInk(baseTextTheme.labelMedium, tokens.secondaryInk, tabular: true),
      labelSmall: withInk(baseTextTheme.labelSmall, tokens.mutedInk, tabular: true),
    );

    final cardFill = tokens.brightness == Brightness.dark
        ? tokens.paperColor.withValues(alpha: 0.72)
        : tokens.paperColor.withValues(alpha: 0.68);

    return ThemeData(
      useMaterial3: true,
      brightness: tokens.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: tokens.primaryInk,
        systemOverlayStyle: tokens.systemUiOverlayStyle,
      ),
      cardTheme: CardThemeData(
        color: cardFill,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: tokens.rulingColor),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.paperColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: tokens.rulingColor),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.rulingColor,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        hintStyle: TextStyle(color: tokens.mutedInk),
        labelStyle: TextStyle(color: tokens.secondaryInk),
        border: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.rulingColor),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.rulingColor),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.primaryInk, width: 1.5),
        ),
        errorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.committedColor),
        ),
        focusedErrorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.committedColor, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.transparent,
        selectedColor: tokens.highlightWash,
        side: BorderSide(color: tokens.rulingColor),
        labelStyle: TextStyle(color: tokens.primaryInk),
        secondaryLabelStyle: TextStyle(color: tokens.primaryInk),
      ),
      extensions: <ThemeExtension<dynamic>>[tokens],
    );
  }

  static ThemeData fromStyle(BadyetPaperStyle style) {
    return fromTokens(BadyetPaperTokens.fromStyle(style));
  }

  static ThemeData light() => fromTokens(BadyetPaperTokens.illustrationWhite);

  static ThemeData dark() => fromTokens(BadyetPaperTokens.illustrationDark);
}
