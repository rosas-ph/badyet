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
      seedColor: tokens.functionalAccent,
      brightness: tokens.brightness,
      surface: tokens.paperColor,
      onSurface: tokens.primaryInk,
      error: tokens.committedColor,
    );

    final colorScheme = baseScheme.copyWith(
      primary: tokens.functionalAccent,
      onPrimary: tokens.onFunctionalAccent,
      secondary: tokens.secondaryInk,
      onSecondary: tokens.paperColor,
      secondaryContainer: tokens.secondarySurface,
      onSecondaryContainer: tokens.primaryInk,
      surface: tokens.paperColor,
      onSurface: tokens.primaryInk,
      onSurfaceVariant: tokens.mutedInk,
      outline: tokens.rulingColor,
      outlineVariant: tokens.subtleBorderColor,
      error: tokens.committedColor,
      surfaceContainerLowest: tokens.paperColor,
      surfaceContainerLow: tokens.secondarySurface,
      surfaceContainer: tokens.secondarySurface,
      surfaceContainerHigh: tokens.secondarySurface,
      surfaceContainerHighest: tokens.secondarySurface,
    );

    final baseTextTheme = tokens.brightness == Brightness.dark
        ? Typography.material2021().white
        : Typography.material2021().black;

    const tabularFeatures = <FontFeature>[FontFeature.tabularFigures()];

    TextStyle? withInk(
      TextStyle? style,
      Color color, {
      FontWeight? fontWeight,
      bool tabular = false,
    }) {
      return style?.copyWith(
        color: color,
        fontWeight: fontWeight ?? style.fontWeight,
        fontFeatures: tabular ? tabularFeatures : style.fontFeatures,
      );
    }

    final textTheme = baseTextTheme.copyWith(
      displayLarge: withInk(
        baseTextTheme.displayLarge,
        tokens.primaryInk,
        fontWeight: FontWeight.w600,
        tabular: true,
      ),
      displayMedium: withInk(
        baseTextTheme.displayMedium,
        tokens.primaryInk,
        fontWeight: FontWeight.w600,
        tabular: true,
      ),
      displaySmall: withInk(
        baseTextTheme.displaySmall,
        tokens.primaryInk,
        fontWeight: FontWeight.w600,
        tabular: true,
      ),
      headlineLarge: withInk(
        baseTextTheme.headlineLarge,
        tokens.primaryInk,
        fontWeight: FontWeight.w500,
        tabular: true,
      ),
      headlineMedium: withInk(
        baseTextTheme.headlineMedium,
        tokens.primaryInk,
        fontWeight: FontWeight.w600,
        tabular: true,
      ),
      headlineSmall: withInk(
        baseTextTheme.headlineSmall,
        tokens.primaryInk,
        fontWeight: FontWeight.w500,
        tabular: true,
      ),
      titleLarge: withInk(
        baseTextTheme.titleLarge,
        tokens.primaryInk,
        fontWeight: FontWeight.w500,
        tabular: true,
      ),
      titleMedium: withInk(
        baseTextTheme.titleMedium,
        tokens.primaryInk,
        fontWeight: FontWeight.w500,
        tabular: true,
      ),
      titleSmall: withInk(
        baseTextTheme.titleSmall,
        tokens.secondaryInk,
        fontWeight: FontWeight.w500,
        tabular: true,
      ),
      bodyLarge: withInk(
        baseTextTheme.bodyLarge,
        tokens.primaryInk,
        fontWeight: FontWeight.w400,
        tabular: true,
      ),
      bodyMedium: withInk(
        baseTextTheme.bodyMedium,
        tokens.secondaryInk,
        fontWeight: FontWeight.w400,
        tabular: true,
      ),
      bodySmall: withInk(
        baseTextTheme.bodySmall,
        tokens.mutedInk,
        fontWeight: FontWeight.w400,
        tabular: true,
      ),
      labelLarge: withInk(
        baseTextTheme.labelLarge,
        tokens.primaryInk,
        fontWeight: FontWeight.w400,
        tabular: true,
      ),
      labelMedium: withInk(
        baseTextTheme.labelMedium,
        tokens.secondaryInk,
        fontWeight: FontWeight.w400,
        tabular: true,
      ),
      labelSmall: withInk(
        baseTextTheme.labelSmall,
        tokens.mutedInk,
        fontWeight: FontWeight.w400,
        tabular: true,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: tokens.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.transparent,
      splashColor: tokens.highlightWash,
      highlightColor: Colors.transparent,
      hoverColor: tokens.highlightWash.withValues(alpha: 0.08),
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: tokens.primaryInk,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: tokens.primaryInk,
          fontWeight: FontWeight.w500,
        ),
        systemOverlayStyle: tokens.systemUiOverlayStyle,
      ),
      cardTheme: const CardThemeData(
        color: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: tokens.paperColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: tokens.primaryInk,
          fontWeight: FontWeight.w500,
        ),
        contentTextStyle:
            textTheme.bodyMedium?.copyWith(color: tokens.secondaryInk),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: tokens.subtleBorderColor, width: 1),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: tokens.paperColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        dragHandleColor: tokens.subtleBorderColor,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          side: BorderSide(color: tokens.subtleBorderColor, width: 1),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: tokens.paperColor,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        textStyle: textTheme.bodyMedium?.copyWith(color: tokens.primaryInk),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: tokens.subtleBorderColor, width: 1),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: tokens.functionalAccent,
          foregroundColor: tokens.onFunctionalAccent,
          disabledBackgroundColor: tokens.disabledAccentFill,
          disabledForegroundColor: tokens.mutedInk,
          elevation: 0,
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          overlayColor: tokens.onFunctionalAccent.withValues(alpha: 0.14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: tokens.secondarySurface,
          foregroundColor: tokens.primaryInk,
          disabledBackgroundColor: tokens.secondarySurface,
          disabledForegroundColor: tokens.mutedInk,
          elevation: 0,
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w400,
          ),
          overlayColor: tokens.highlightWash,
          side: BorderSide(color: tokens.rulingColor, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          backgroundColor: tokens.secondarySurface,
          foregroundColor: tokens.secondaryInk,
          disabledBackgroundColor: tokens.secondarySurface,
          disabledForegroundColor: tokens.mutedInk,
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w400,
          ),
          overlayColor: tokens.highlightWash,
          side: BorderSide(color: tokens.rulingColor, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: tokens.subtleBorderColor,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        helperMaxLines: 2,
        errorMaxLines: 2,
        hintStyle: TextStyle(color: tokens.mutedInk),
        helperStyle: TextStyle(color: tokens.mutedInk),
        labelStyle: TextStyle(color: tokens.secondaryInk),
        border: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.subtleBorderColor),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.subtleBorderColor),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.functionalAccent, width: 1.5),
        ),
        errorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.committedColor),
        ),
        focusedErrorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: tokens.committedColor, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: tokens.secondarySurface,
        selectedColor: tokens.functionalAccent,
        disabledColor: tokens.secondarySurface,
        side: BorderSide(color: tokens.rulingColor, width: 1),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        labelStyle: TextStyle(
          color: tokens.primaryInk,
          fontWeight: FontWeight.w400,
        ),
        secondaryLabelStyle: TextStyle(
          color: tokens.onFunctionalAccent,
          fontWeight: FontWeight.w500,
        ),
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
