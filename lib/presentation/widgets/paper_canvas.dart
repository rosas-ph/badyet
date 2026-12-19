import 'package:material_ui/material_ui.dart';

import '../theme/badyet_paper_theme.dart';

/// Full-bleed paper background surface painting tactile ruling patterns
/// continuously behind transparent scaffolds, app bars, and navigation bars.
class PaperCanvas extends StatelessWidget {
  const PaperCanvas({
    required this.child,
    this.tokens,
    super.key,
  });

  final Widget child;
  final BadyetPaperTokens? tokens;

  @override
  Widget build(BuildContext context) {
    final activeTokens = tokens ?? BadyetPaperTokens.of(context);
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              key: ValueKey<String>('paper_canvas_${activeTokens.style.storageKey}'),
              painter: _PaperBackgroundPainter(activeTokens),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _PaperBackgroundPainter extends CustomPainter {
  const _PaperBackgroundPainter(this.tokens);

  final BadyetPaperTokens tokens;

  static const double _ruledLineSpacing = 28.0;
  static const double _yellowPadMarginX = 12.0;
  static const double _graphGridSpacing = 24.0;
  static const double _stickyDashWidth = 5.0;
  static const double _stickyDashGap = 6.0;

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()..color = tokens.paperColor;
    canvas.drawRect(Offset.zero & size, fillPaint);

    switch (tokens.style) {
      case BadyetPaperStyle.illustrationWhite:
      case BadyetPaperStyle.illustrationDark:
        // Plain illustration board: crisp solid paper with no ruling lines.
        return;

      case BadyetPaperStyle.yellowPad:
        _paintYellowPad(canvas, size);
        return;

      case BadyetPaperStyle.graphPaper:
        _paintGraphPaper(canvas, size);
        return;

      case BadyetPaperStyle.stickyPink:
      case BadyetPaperStyle.stickyMint:
      case BadyetPaperStyle.stickyLavender:
        _paintStickyNote(canvas, size);
        return;
    }
  }

  void _paintYellowPad(Canvas canvas, Size size) {
    final rulePaint = Paint()
      ..color = tokens.rulingColor.withValues(alpha: 0.22)
      ..strokeWidth = 0.65;

    for (double y = _ruledLineSpacing; y < size.height; y += _ruledLineSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rulePaint);
    }

    final marginColor = tokens.marginColor;
    if (marginColor != null && size.width > _yellowPadMarginX) {
      final marginPaint = Paint()
        ..color = marginColor.withValues(alpha: 0.28)
        ..strokeWidth = 0.9;
      canvas.drawLine(
        const Offset(_yellowPadMarginX, 0),
        Offset(_yellowPadMarginX, size.height),
        marginPaint,
      );
    }
  }

  void _paintGraphPaper(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = tokens.rulingColor.withValues(alpha: 0.18)
      ..strokeWidth = 0.55;

    for (double x = _graphGridSpacing; x < size.width; x += _graphGridSpacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = _graphGridSpacing; y < size.height; y += _graphGridSpacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  void _paintStickyNote(Canvas canvas, Size size) {
    final dashPaint = Paint()
      ..color = tokens.rulingColor.withValues(alpha: 0.22)
      ..strokeWidth = 0.65;

    final step = _stickyDashWidth + _stickyDashGap;
    for (double y = _ruledLineSpacing; y < size.height; y += _ruledLineSpacing) {
      for (double x = 0; x < size.width; x += step) {
        final endX = (x + _stickyDashWidth).clamp(0.0, size.width);
        canvas.drawLine(Offset(x, y), Offset(endX, y), dashPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PaperBackgroundPainter oldDelegate) {
    return oldDelegate.tokens != tokens;
  }
}
