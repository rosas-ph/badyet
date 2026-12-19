import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/badyet_paper_theme.dart';

/// Adaptive Bádyet in-app SVG logo lockup tinted dynamically with `tokens.primaryInk`.
class BadyetAdaptiveLogo extends StatelessWidget {
  const BadyetAdaptiveLogo({
    required this.size,
    super.key,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);
    return SvgPicture.asset(
      'assets/icons/badyet_in_app_logo.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(tokens.primaryInk, BlendMode.srcIn),
    );
  }
}

/// Restrained Pen & Paper section header with a subtle `2dp × 12dp` vertical
/// accent bar to the left of the title and an optional trailing widget.
class PaperSectionHeader extends StatelessWidget {
  const PaperSectionHeader({
    required this.title,
    super.key,
    this.trailing,
    this.titleColor,
    this.tickColor,
  });

  final String title;
  final Widget? trailing;
  final Color? titleColor;
  final Color? tickColor;

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Container(
          width: 2,
          height: 12,
          decoration: BoxDecoration(
            color: tickColor ?? titleColor ?? tokens.sectionBarColor,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              color: titleColor ?? tokens.primaryInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Visual hierarchy variants for [PaperInkButton].
enum PaperButtonVariant {
  /// Solid `tokens.functionalAccent` fill + high-contrast `tokens.onFunctionalAccent` text.
  primary,

  /// Solid `tokens.functionalAccent` fill + `tokens.onFunctionalAccent` text (Onboarding CTA).
  solidCta,

  /// Solid `tokens.secondarySurface` fill + `1dp` `tokens.rulingColor` border + `tokens.primaryInk` text.
  secondary,

  /// Compact solid `tokens.secondarySurface` fill + `1dp` `tokens.rulingColor` border + `tokens.secondaryInk` text.
  tertiary,
}

/// Standardized compact, opaque Pen & Paper button with tactile `0.97` press
/// scale (`90ms`) and theme-driven Functional Accent / Secondary Surface fills.
class PaperInkButton extends StatefulWidget {
  const PaperInkButton({
    required this.label,
    required this.onPressed,
    this.variant = PaperButtonVariant.secondary,
    this.icon,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final PaperButtonVariant variant;
  final IconData? icon;
  final bool expand;

  @override
  State<PaperInkButton> createState() => _PaperInkButtonState();
}

class _PaperInkButtonState extends State<PaperInkButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final enabled = widget.onPressed != null;

    final Color bgColor;
    final Color fgColor;
    final Border border;
    final EdgeInsetsGeometry padding;
    final bool isAccentVariant = widget.variant == PaperButtonVariant.primary ||
        widget.variant == PaperButtonVariant.solidCta;

    switch (widget.variant) {
      case PaperButtonVariant.primary:
        bgColor =
            enabled ? tokens.actionButtonColor : tokens.disabledAccentFill;
        fgColor = enabled ? tokens.onActionButtonColor : tokens.mutedInk;
        border = Border.all(color: bgColor, width: 1);
        padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 6);
      case PaperButtonVariant.solidCta:
        bgColor =
            enabled ? tokens.actionButtonColor : tokens.disabledAccentFill;
        fgColor = enabled ? tokens.onActionButtonColor : tokens.mutedInk;
        border = Border.all(color: bgColor, width: 1);
        padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8);
      case PaperButtonVariant.secondary:
        bgColor = tokens.secondarySurface;
        fgColor = enabled ? tokens.primaryInk : tokens.mutedInk;
        border = Border.all(color: tokens.rulingColor, width: 1);
        padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 6);
      case PaperButtonVariant.tertiary:
        bgColor = tokens.secondarySurface;
        fgColor = enabled ? tokens.secondaryInk : tokens.mutedInk;
        border = Border.all(color: tokens.rulingColor, width: 1);
        padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
    }

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (widget.icon != null) ...<Widget>[
          Icon(widget.icon, size: 16, color: fgColor),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            widget.label,
            softWrap: true,
            textAlign: TextAlign.center,
            style: textTheme.labelLarge?.copyWith(
              color: fgColor,
              fontWeight: isAccentVariant ? FontWeight.w500 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: AnimatedScale(
        scale: _pressed && enabled ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onPressed,
            onTapDown: enabled ? (_) => _setPressed(true) : null,
            onTapUp: enabled ? (_) => _setPressed(false) : null,
            onTapCancel: enabled ? () => _setPressed(false) : null,
            borderRadius: BorderRadius.circular(8),
            splashColor: isAccentVariant
                ? tokens.onFunctionalAccent.withValues(alpha: 0.16)
                : tokens.highlightWash,
            highlightColor: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 36, minWidth: 36),
              child: Ink(
                padding: padding,
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                  border: border,
                ),
                child: Center(
                  widthFactor: widget.expand ? null : 1,
                  heightFactor: 1,
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact, content-hugging solid Pen & Paper selector chip using
/// `tokens.functionalAccent` when selected and `tokens.secondarySurface` with
/// a `1dp` `tokens.rulingColor` border when unselected.
class PaperFilterChip extends StatefulWidget {
  const PaperFilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onSelected;

  @override
  State<PaperFilterChip> createState() => _PaperFilterChipState();
}

class _PaperFilterChipState extends State<PaperFilterChip> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);
    final textTheme = Theme.of(context).textTheme;
    final enabled = widget.onSelected != null;

    final Color bgColor = widget.selected
        ? (enabled ? tokens.functionalAccent : tokens.disabledAccentFill)
        : tokens.secondarySurface;
    final Color fgColor = widget.selected
        ? (enabled ? tokens.onFunctionalAccent : tokens.mutedInk)
        : (enabled ? tokens.secondaryInk : tokens.mutedInk);
    final Color borderColor =
        widget.selected ? bgColor : tokens.rulingColor;

    return Semantics(
      button: true,
      selected: widget.selected,
      enabled: enabled,
      label: widget.label,
      child: AnimatedScale(
        scale: _pressed && enabled ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onSelected,
            onTapDown: enabled ? (_) => _setPressed(true) : null,
            onTapUp: enabled ? (_) => _setPressed(false) : null,
            onTapCancel: enabled ? () => _setPressed(false) : null,
            borderRadius: BorderRadius.circular(8),
            splashColor: widget.selected
                ? tokens.onFunctionalAccent.withValues(alpha: 0.16)
                : tokens.highlightWash,
            highlightColor: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 34),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOutCubic,
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: borderColor, width: 1),
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    widget.label,
                    softWrap: true,
                    textAlign: TextAlign.center,
                    style: textTheme.labelLarge?.copyWith(
                      color: fgColor,
                      fontWeight:
                          widget.selected ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Slim theme-aware ink switch (`38 × 22 dp` track with `44dp` vertical touch target).
class PaperSlimSwitch extends StatelessWidget {
  const PaperSlimSwitch({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);
    final enabled = onChanged != null;

    final trackColor = value
        ? (enabled ? tokens.functionalAccent : tokens.disabledAccentFill)
        : tokens.secondarySurface;
    final thumbColor = value ? tokens.onFunctionalAccent : tokens.mutedInk;

    return Semantics(
      toggled: value,
      enabled: enabled,
      child: InkWell(
        onTap: enabled ? () => onChanged!(!value) : null,
        borderRadius: BorderRadius.circular(14),
        splashColor: tokens.highlightWash,
        highlightColor: Colors.transparent,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 38,
              height: 22,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: trackColor,
                borderRadius: BorderRadius.circular(11),
                border: value
                    ? null
                    : Border.all(color: tokens.rulingColor, width: 1),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: thumbColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Minimal `2dp` horizontal accent progress rule for targeted savings funds.
class PaperProgressRule extends StatelessWidget {
  const PaperProgressRule({
    required this.progress,
    super.key,
  });

  final double progress;

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);
    final clamped = progress.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(1),
      child: Container(
        height: 2,
        width: double.infinity,
        color: tokens.secondarySurface,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: clamped,
          child: Container(
            height: 2,
            color: tokens.functionalAccent,
          ),
        ),
      ),
    );
  }
}

/// Standardized `22dp` stroke-matched header action button with `44 × 44 dp` hit area.
class PaperHeaderIconButton extends StatelessWidget {
  const PaperHeaderIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);
    return IconButton(
      icon: Icon(icon, size: 22, color: color ?? tokens.secondaryInk),
      tooltip: tooltip,
      onPressed: onPressed,
      splashColor: tokens.highlightWash,
      highlightColor: Colors.transparent,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      padding: EdgeInsets.zero,
    );
  }
}

/// Bottom-left overlay host for primary page action bars and the Journal FAB.
///
/// Positioned `26 dp` above the bottom navigation bar for comfortable thumb
/// clearance. Stays mounted while hidden (wrapped in [IgnorePointer]) so it
/// sinks smoothly downward with a fade-out (`170 ms`, [Curves.easeInOutCubic])
/// during horizontal swipes, then reveals smoothly (`200 ms`,
/// [Curves.easeOutCubic]) once the active destination settles.
class PaperBottomActionOverlay extends StatelessWidget {
  const PaperBottomActionOverlay({
    required this.visible,
    required this.child,
    this.left = 16,
    this.right = 16,
    this.bottom = defaultBottomOffset,
    super.key,
  });

  static const double defaultBottomOffset = 26.0;
  static const double listBottomClearance = 92.0;

  final bool visible;
  final Widget child;
  final double left;
  final double? right;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final duration = visible
        ? const Duration(milliseconds: 200)
        : const Duration(milliseconds: 170);
    final curve = visible ? Curves.easeOutCubic : Curves.easeInOutCubic;

    return Positioned(
      left: left,
      right: right,
      bottom: bottom,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedSlide(
          offset: visible ? Offset.zero : const Offset(0, 0.35),
          duration: duration,
          curve: curve,
          child: AnimatedOpacity(
            opacity: visible ? 1.0 : 0.0,
            duration: duration,
            curve: curve,
            child: Align(
              alignment: Alignment.bottomLeft,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens a theme-aware dialog with a gentle `220ms` fade + `12dp` upward slide.
Future<T?> showPaperDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (BuildContext dialogContext, Animation<double> _, Animation<double> _) {
      return builder(dialogContext);
    },
    transitionBuilder: (
      BuildContext ctx,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: AnimatedBuilder(
          animation: curved,
          builder: (BuildContext _, Widget? c) {
            return Transform.translate(
              offset: Offset(0, (1.0 - curved.value) * 12.0),
              child: c,
            );
          },
          child: child,
        ),
      );
    },
  );
}

/// Opens a theme-aware modal bottom sheet matching `tokens.paperColor` with a
/// subtle `1px` border and gentle `220ms` slide transition.
Future<T?> showPaperModalBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  final tokens = BadyetPaperTokens.of(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: tokens.paperColor,
    elevation: 0,
    shape: RoundedRectangleBorder(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      side: BorderSide(color: tokens.subtleBorderColor, width: 1),
    ),
    sheetAnimationStyle: const AnimationStyle(
      duration: Duration(milliseconds: 220),
      reverseDuration: Duration(milliseconds: 180),
    ),
    builder: builder,
  );
}
