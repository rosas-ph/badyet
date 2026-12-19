import 'package:material_ui/material_ui.dart';

/// Persistent banner displayed whenever the database is in read-only recovery mode (AN-05).
class RecoveryBanner extends StatelessWidget {
  const RecoveryBanner({
    super.key,
    this.reason,
  });

  final String? reason;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      liveRegion: true,
      label: 'Read-only recovery mode active',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: colorScheme.tertiaryContainer,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Read-Only Recovery Mode',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: colorScheme.onTertiaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              reason == null || reason!.isEmpty
                  ? 'Your existing ledger is preserved for safe inspection. Changes are disabled until a valid backup is restored.'
                  : 'Your existing ledger is preserved for safe inspection. Changes are disabled. ($reason)',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onTertiaryContainer,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dismissible error banner surfacing domain/backing rejections without mutating state.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({
    required this.message,
    required this.onDismiss,
    super.key,
  });

  final String message;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      liveRegion: true,
      label: 'Error: $message',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color: colorScheme.errorContainer,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.close, color: colorScheme.onErrorContainer),
              tooltip: 'Dismiss error',
              onPressed: onDismiss,
            ),
          ],
        ),
      ),
    );
  }
}

/// Narrow-screen-safe borderless, transparent paper group container so the
/// underlying PaperCanvas ruling/grid flows cleanly behind all screen sections.
class PaperCard extends StatelessWidget {
  const PaperCard({
    required this.child,
    super.key,
    this.padding = const EdgeInsets.symmetric(vertical: 10),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.transparent),
      child: Padding(
        padding: padding,
        child: child,
      ),
    );
  }
}

/// Narrow-screen-safe label/value row that wraps cleanly at high font scales (AN-08).
class KeyValueRow extends StatelessWidget {
  const KeyValueRow({
    required this.label,
    required this.value,
    super.key,
    this.subtitle,
    this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final String? subtitle;
  final Color? valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      label: '$label: $value',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          runSpacing: 2,
          spacing: 8,
          children: <Widget>[
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    label,
                    style: bold
                        ? textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600)
                        : textTheme.bodyMedium,
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Text(
                      subtitle!,
                      style: textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            Text(
              value,
              style: (bold ? textTheme.titleSmall : textTheme.bodyMedium)
                  ?.copyWith(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: valueColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Non-visual committed-revision marker attached to each destination so automated
/// verification (AN-06) can confirm single-revision consistency without showing
/// internal revision numbers in the consumer UI.
class CommittedRevisionTag extends StatelessWidget {
  const CommittedRevisionTag({
    required this.committedRevision,
    super.key,
  });

  final int committedRevision;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Committed revision $committedRevision',
      child: const SizedBox.shrink(),
    );
  }
}
