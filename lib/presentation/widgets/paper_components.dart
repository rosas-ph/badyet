import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/badyet_paper_theme.dart';

/// Adaptive Bádyet SVG logo mark tinted dynamically with `tokens.primaryInk`.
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
      'assets/icons/badyet_nav_logo.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(tokens.primaryInk, BlendMode.srcIn),
    );
  }
}

/// Restrained Pen & Paper section header with a subtle `2dp × 12dp` vertical ink
/// tick to the left of the bold title and an optional trailing widget.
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
            color: tickColor ?? titleColor ?? tokens.primaryInk,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: textTheme.titleMedium?.copyWith(
              color: titleColor ?? tokens.primaryInk,
              fontWeight: FontWeight.w700,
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
  /// Translucent wash fill (`12–16%`) + `tokens.primaryInk` text + `1dp` ink border.
  primary,

  /// Solid `tokens.primaryInk` fill + `tokens.paperColor` text (Onboarding CTA).
  solidCta,

  /// Transparent fill + subtle `1dp` `tokens.subtleBorderColor` + `tokens.secondaryInk` text.
  secondary,

  /// Plain inline `tokens.secondaryInk` text with `44dp` touch target (no box).
  tertiary,
}

/// Standardized Pen & Paper button with tactile `0.97` press scale (`90ms`) and
/// soft `tokens.highlightWash` ink splash.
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
    final Border? border;
    final EdgeInsetsGeometry padding;

    switch (widget.variant) {
      case PaperButtonVariant.primary:
        bgColor = enabled
            ? tokens.primaryButtonFill
            : tokens.primaryButtonFill.withValues(alpha: 0.06);
        fgColor = enabled
            ? tokens.primaryInk
            : tokens.mutedInk.withValues(alpha: 0.7);
        border = Border.all(
          color: enabled
              ? tokens.primaryButtonBorder
              : tokens.subtleBorderColor,
          width: 1,
        );
        padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10);
      case PaperButtonVariant.solidCta:
        bgColor = enabled
            ? tokens.primaryInk
            : tokens.mutedInk.withValues(alpha: 0.35);
        fgColor = tokens.paperColor;
        border = null;
        padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 12);
      case PaperButtonVariant.secondary:
        bgColor = Colors.transparent;
        fgColor = enabled
            ? tokens.secondaryInk
            : tokens.mutedInk.withValues(alpha: 0.65);
        border = Border.all(
          color: enabled
              ? tokens.subtleBorderColor
              : tokens.subtleBorderColor.withValues(alpha: 0.45),
          width: 1,
        );
        padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10);
      case PaperButtonVariant.tertiary:
        bgColor = Colors.transparent;
        fgColor = enabled
            ? tokens.secondaryInk
            : tokens.mutedInk.withValues(alpha: 0.65);
        border = null;
        padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 10);
    }

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        if (widget.icon != null) ...<Widget>[
          Icon(widget.icon, size: 18, color: fgColor),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            widget.label,
            softWrap: true,
            textAlign: TextAlign.center,
            style: textTheme.labelLarge?.copyWith(
              color: fgColor,
              fontWeight: widget.variant == PaperButtonVariant.primary ||
                      widget.variant == PaperButtonVariant.solidCta
                  ? FontWeight.w600
                  : FontWeight.w500,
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
            splashColor: widget.variant == PaperButtonVariant.solidCta
                ? tokens.paperColor.withValues(alpha: 0.16)
                : tokens.highlightWash,
            highlightColor: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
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

/// Transparent Pen & Paper filter chip with a crisp `2dp` bottom ink underline
/// when active, subtle `0.97` press feedback, and `44dp` tap target.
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
            borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
            splashColor: tokens.highlightWash,
            highlightColor: Colors.transparent,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: widget.selected
                      ? tokens.primaryButtonFill
                      : Colors.transparent,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(6)),
                  border: Border(
                    bottom: BorderSide(
                      color: widget.selected
                          ? tokens.primaryInk
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  widget.label,
                  style: textTheme.labelLarge?.copyWith(
                    color: widget.selected
                        ? tokens.primaryInk
                        : tokens.mutedInk,
                    fontWeight:
                        widget.selected ? FontWeight.w600 : FontWeight.w400,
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
        ? (enabled ? tokens.primaryInk : tokens.mutedInk.withValues(alpha: 0.45))
        : (enabled
            ? tokens.rulingColor.withValues(alpha: 0.75)
            : tokens.rulingColor.withValues(alpha: 0.35));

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
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: tokens.paperColor,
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

/// Minimal `2dp` horizontal ink progress rule for targeted savings funds.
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
        color: tokens.rulingColor.withValues(alpha: 0.45),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: clamped,
          child: Container(
            height: 2,
            color: tokens.primaryInk,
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
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = BadyetPaperTokens.of(context);
    return IconButton(
      icon: Icon(icon, size: 22, color: tokens.secondaryInk),
      tooltip: tooltip,
      onPressed: onPressed,
      splashColor: tokens.highlightWash,
      highlightColor: Colors.transparent,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      padding: EdgeInsets.zero,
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
