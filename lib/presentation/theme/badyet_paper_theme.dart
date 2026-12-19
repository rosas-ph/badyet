import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Available tactile Pen & Paper styles for Bádyet.
enum BadyetPaperStyle {
  illustrationWhite('illustration_white', 'Illustration White'),
  illustrationDark('illustration_dark', 'Illustration Dark'),
  yellowPad('yellow_pad', 'Yellow Pad'),
  graphPaper('graph_paper', 'Graph Paper'),
  stickyPink('sticky_pink', 'Sticky Pink'),
  stickyMint('sticky_mint', 'Sticky Mint'),
  stickyLavender('sticky_lavender', 'Sticky Lavender');

  const BadyetPaperStyle(this.storageKey, this.displayName);

  final String storageKey;
  final String displayName;

  static BadyetPaperStyle fromStorageKey(String? key) {
    for (final style in BadyetPaperStyle.values) {
      if (style.storageKey == key) {
        return style;
      }
    }
    return BadyetPaperStyle.illustrationWhite;
  }
}

/// ThemeExtension carrying the complete Pen & Paper color and ruling tokens.
@immutable
class BadyetPaperTokens extends ThemeExtension<BadyetPaperTokens> {
  const BadyetPaperTokens({
    required this.style,
    required this.brightness,
    required this.paperColor,
    required this.secondarySurface,
    required this.sectionBarColor,
    required this.actionButtonColor,
    required this.primaryInk,
    required this.secondaryInk,
    required this.mutedInk,
    required this.rulingColor,
    required this.marginColor,
    required this.highlightWash,
    required this.committedColor,
    required this.expectedColor,
  });

  final BadyetPaperStyle style;
  final Brightness brightness;
  final Color paperColor;
  final Color secondarySurface;
  final Color sectionBarColor;
  final Color actionButtonColor;
  final Color primaryInk;
  final Color secondaryInk;
  final Color mutedInk;
  final Color rulingColor;
  final Color? marginColor;
  final Color highlightWash;
  final Color committedColor;
  final Color expectedColor;

  static const BadyetPaperTokens illustrationWhite = BadyetPaperTokens(
    style: BadyetPaperStyle.illustrationWhite,
    brightness: Brightness.light,
    paperColor: Color(0xFFFBFBFA),
    secondarySurface: Color(0xFFF3F3F0),
    sectionBarColor: Color(0xFF343C46),
    actionButtonColor: Color(0xFF386A83),
    primaryInk: Color(0xFF1A1A1A),
    secondaryInk: Color(0xFF2D3238),
    mutedInk: Color(0xFF6B7280),
    rulingColor: Color(0xFFD2D4D8),
    marginColor: null,
    highlightWash: Color(0x1FE67E22),
    committedColor: Color(0xFFC0392B),
    expectedColor: Color(0xFFB45309),
  );

  static const BadyetPaperTokens illustrationDark = BadyetPaperTokens(
    style: BadyetPaperStyle.illustrationDark,
    brightness: Brightness.dark,
    paperColor: Color(0xFF161618),
    secondarySurface: Color(0xFF202327),
    sectionBarColor: Color(0xFFE6A477),
    actionButtonColor: Color(0xFF9ABBA9),
    primaryInk: Color(0xFFF5F6F8),
    secondaryInk: Color(0xFFBCC1C8),
    mutedInk: Color(0xFF8A9099),
    rulingColor: Color(0xFF26292E),
    marginColor: null,
    highlightWash: Color(0x2438BDF8),
    committedColor: Color(0xFFF87171),
    expectedColor: Color(0xFFFBBF24),
  );

  static const BadyetPaperTokens yellowPad = BadyetPaperTokens(
    style: BadyetPaperStyle.yellowPad,
    brightness: Brightness.light,
    paperColor: Color(0xFFFFF5B8),
    secondarySurface: Color(0xFFF7EC94),
    sectionBarColor: Color(0xFF1640A0),
    actionButtonColor: Color(0xFF76513D),
    primaryInk: Color(0xFF122876),
    secondaryInk: Color(0xFF1B365D),
    mutedInk: Color(0xFF56657D),
    rulingColor: Color(0x6698BCC7),
    marginColor: Color(0x55D9383A),
    highlightWash: Color(0x26122876),
    committedColor: Color(0xFFB91C1C),
    expectedColor: Color(0xFF854D0E),
  );

  static const BadyetPaperTokens graphPaper = BadyetPaperTokens(
    style: BadyetPaperStyle.graphPaper,
    brightness: Brightness.light,
    paperColor: Color(0xFFF0F8F5),
    secondarySurface: Color(0xFFE8F2F2),
    sectionBarColor: Color(0xFF276B78),
    actionButtonColor: Color(0xFF485F92),
    primaryInk: Color(0xFF1A2530),
    secondaryInk: Color(0xFF003366),
    mutedInk: Color(0xFF52667A),
    rulingColor: Color(0x5584B3C4),
    marginColor: null,
    highlightWash: Color(0x2200A896),
    committedColor: Color(0xFFC0392B),
    expectedColor: Color(0xFF9A6700),
  );

  static const BadyetPaperTokens stickyPink = BadyetPaperTokens(
    style: BadyetPaperStyle.stickyPink,
    brightness: Brightness.light,
    paperColor: Color(0xFFFFD6E0),
    secondarySurface: Color(0xFFF7CFD9),
    sectionBarColor: Color(0xFFA13759),
    actionButtonColor: Color(0xFF66518A),
    primaryInk: Color(0xFF2E1528),
    secondaryInk: Color(0xFF4C1D3A),
    mutedInk: Color(0xFF7D4B69),
    rulingColor: Color(0x66E8A8B8),
    marginColor: Color(0x55D98AA0),
    highlightWash: Color(0x244C1D3A),
    committedColor: Color(0xFF9F1239),
    expectedColor: Color(0xFF831843),
  );

  static const BadyetPaperTokens stickyMint = BadyetPaperTokens(
    style: BadyetPaperStyle.stickyMint,
    brightness: Brightness.light,
    paperColor: Color(0xFFD2F2E2),
    secondarySurface: Color(0xFFCBE8DA),
    sectionBarColor: Color(0xFF25694F),
    actionButtonColor: Color(0xFF3D668E),
    primaryInk: Color(0xFF0C3A2F),
    secondaryInk: Color(0xFF143D30),
    mutedInk: Color(0xFF436B5E),
    rulingColor: Color(0x66A9DCC1),
    marginColor: Color(0x557BC4A1),
    highlightWash: Color(0x240C3A2F),
    committedColor: Color(0xFF991B1B),
    expectedColor: Color(0xFF713F12),
  );

  static const BadyetPaperTokens stickyLavender = BadyetPaperTokens(
    style: BadyetPaperStyle.stickyLavender,
    brightness: Brightness.light,
    paperColor: Color(0xFFE6DDF2),
    secondarySurface: Color(0xFFDDD2F2),
    sectionBarColor: Color(0xFF62439B),
    actionButtonColor: Color(0xFF92516E),
    primaryInk: Color(0xFF251648),
    secondaryInk: Color(0xFF321A5C),
    mutedInk: Color(0xFF624E87),
    rulingColor: Color(0x66C2B3DC),
    marginColor: Color(0x55A792CC),
    highlightWash: Color(0x24321A5C),
    committedColor: Color(0xFF9F1239),
    expectedColor: Color(0xFF6B21A8),
  );

  static BadyetPaperTokens fromStyle(BadyetPaperStyle style) {
    switch (style) {
      case BadyetPaperStyle.illustrationWhite:
        return illustrationWhite;
      case BadyetPaperStyle.illustrationDark:
        return illustrationDark;
      case BadyetPaperStyle.yellowPad:
        return yellowPad;
      case BadyetPaperStyle.graphPaper:
        return graphPaper;
      case BadyetPaperStyle.stickyPink:
        return stickyPink;
      case BadyetPaperStyle.stickyMint:
        return stickyMint;
      case BadyetPaperStyle.stickyLavender:
        return stickyLavender;
    }
  }

  static BadyetPaperTokens of(BuildContext context) {
    return Theme.of(context).extension<BadyetPaperTokens>() ?? illustrationWhite;
  }

  /// Primary interactive accent color (alias of [actionButtonColor]).
  Color get functionalAccent => actionButtonColor;

  /// High-contrast foreground color rendered on solid [actionButtonColor] fills.
  ///
  /// Uses dark ink (`#16181A`) on `Illustration Dark`'s `#9ABBA9` button and
  /// crisp white (`#FFFFFF`) on the 6 darker button colors (all ≥ 5.7:1).
  Color get onActionButtonColor {
    const darkInk = Color(0xFF16181A);
    const white = Color(0xFFFFFFFF);
    final accentLum = actionButtonColor.computeLuminance();
    final darkContrast =
        (accentLum + 0.05) / (darkInk.computeLuminance() + 0.05);
    final whiteContrast =
        (white.computeLuminance() + 0.05) / (accentLum + 0.05);
    return darkContrast > whiteContrast ? darkInk : white;
  }

  /// High-contrast foreground color alias for [onActionButtonColor].
  Color get onFunctionalAccent => onActionButtonColor;

  /// 100% opaque solid fill for primary / active actions and selected chips.
  Color get primaryButtonFill => actionButtonColor;

  /// Crisp 1dp border for primary ink actions.
  Color get primaryButtonBorder => actionButtonColor;

  /// 100% opaque disabled fill blended between [actionButtonColor] and [secondarySurface].
  Color get disabledAccentFill =>
      Color.lerp(actionButtonColor, secondarySurface, 0.55) ?? secondarySurface;

  /// Subtle hairline border for dialogs, sheets, and dividers.
  Color get subtleBorderColor =>
      rulingColor.withValues(alpha: brightness == Brightness.dark ? 0.90 : 0.60);

  /// Transparent status bar with high-contrast icons matching this paper surface.
  SystemUiOverlayStyle get systemUiOverlayStyle {
    final isDarkPaper = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDarkPaper ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDarkPaper ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness:
          isDarkPaper ? Brightness.light : Brightness.dark,
    );
  }

  @override
  BadyetPaperTokens copyWith({
    BadyetPaperStyle? style,
    Brightness? brightness,
    Color? paperColor,
    Color? secondarySurface,
    Color? sectionBarColor,
    Color? actionButtonColor,
    Color? primaryInk,
    Color? secondaryInk,
    Color? mutedInk,
    Color? rulingColor,
    Color? marginColor,
    Color? highlightWash,
    Color? committedColor,
    Color? expectedColor,
  }) {
    return BadyetPaperTokens(
      style: style ?? this.style,
      brightness: brightness ?? this.brightness,
      paperColor: paperColor ?? this.paperColor,
      secondarySurface: secondarySurface ?? this.secondarySurface,
      sectionBarColor: sectionBarColor ?? this.sectionBarColor,
      actionButtonColor: actionButtonColor ?? this.actionButtonColor,
      primaryInk: primaryInk ?? this.primaryInk,
      secondaryInk: secondaryInk ?? this.secondaryInk,
      mutedInk: mutedInk ?? this.mutedInk,
      rulingColor: rulingColor ?? this.rulingColor,
      marginColor: marginColor ?? this.marginColor,
      highlightWash: highlightWash ?? this.highlightWash,
      committedColor: committedColor ?? this.committedColor,
      expectedColor: expectedColor ?? this.expectedColor,
    );
  }

  @override
  BadyetPaperTokens lerp(
    covariant ThemeExtension<BadyetPaperTokens>? other,
    double t,
  ) {
    if (other is! BadyetPaperTokens) return this;
    return BadyetPaperTokens(
      style: t < 0.5 ? style : other.style,
      brightness: t < 0.5 ? brightness : other.brightness,
      paperColor: Color.lerp(paperColor, other.paperColor, t) ?? paperColor,
      secondarySurface:
          Color.lerp(secondarySurface, other.secondarySurface, t) ??
              secondarySurface,
      sectionBarColor:
          Color.lerp(sectionBarColor, other.sectionBarColor, t) ??
              sectionBarColor,
      actionButtonColor:
          Color.lerp(actionButtonColor, other.actionButtonColor, t) ??
              actionButtonColor,
      primaryInk: Color.lerp(primaryInk, other.primaryInk, t) ?? primaryInk,
      secondaryInk:
          Color.lerp(secondaryInk, other.secondaryInk, t) ?? secondaryInk,
      mutedInk: Color.lerp(mutedInk, other.mutedInk, t) ?? mutedInk,
      rulingColor:
          Color.lerp(rulingColor, other.rulingColor, t) ?? rulingColor,
      marginColor: Color.lerp(marginColor, other.marginColor, t),
      highlightWash:
          Color.lerp(highlightWash, other.highlightWash, t) ?? highlightWash,
      committedColor:
          Color.lerp(committedColor, other.committedColor, t) ?? committedColor,
      expectedColor:
          Color.lerp(expectedColor, other.expectedColor, t) ?? expectedColor,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is BadyetPaperTokens &&
            other.style == style &&
            other.brightness == brightness &&
            other.paperColor == paperColor &&
            other.secondarySurface == secondarySurface &&
            other.sectionBarColor == sectionBarColor &&
            other.actionButtonColor == actionButtonColor &&
            other.primaryInk == primaryInk &&
            other.secondaryInk == secondaryInk &&
            other.mutedInk == mutedInk &&
            other.rulingColor == rulingColor &&
            other.marginColor == marginColor &&
            other.highlightWash == highlightWash &&
            other.committedColor == committedColor &&
            other.expectedColor == expectedColor);
  }

  @override
  int get hashCode => Object.hash(
        style,
        brightness,
        paperColor,
        secondarySurface,
        sectionBarColor,
        actionButtonColor,
        primaryInk,
        secondaryInk,
        mutedInk,
        rulingColor,
        marginColor,
        highlightWash,
        committedColor,
        expectedColor,
      );
}
