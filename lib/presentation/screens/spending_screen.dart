import 'package:material_ui/material_ui.dart';

import '../../application/application.dart';
import '../../domain/domain.dart';
import '../state/badyet_app_state.dart';
import '../widgets/form_dialog_host.dart';
import '../widgets/status_banners.dart';

/// Spending destination: "Where did it go?" (§3).
///
/// Renders actual net ordinary expenditure from [SpendingProjectionEngine] at the
/// active revision—broken down by category, essentiality, and Padala separately.
class SpendingScreen extends StatelessWidget {
  const SpendingScreen({
    required this.state,
    super.key,
  });

  final BadyetAppState state;

  Future<void> _showCreateCategoryDialog(BuildContext context) async {
    var isEssential = false;
    final commandId = state.nextCommandId();

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 1,
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter setModalState,
          ) {
            final nameController = controllers[0];
            return AlertDialog(
              title: const Text('New Spending Category'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    TextField(
                      key: const Key('category_name_field'),
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Category name',
                        helperText: 'Example: Food, Transport, Padala',
                      ),
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: isEssential,
                      onChanged: (bool? v) =>
                          setModalState(() => isEssential = v ?? false),
                      title: const Text('Essential spending'),
                    ),
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  key: const Key('category_save_button'),
                  onPressed: state.isSubmitting
                      ? null
                      : () async {
                          final name = nameController.text.trim();
                          if (name.isEmpty) return;
                          final res = await state.submitCommand(
                            CreateSpendingCategoryCommand(
                              commandId: commandId,
                              name: name,
                              isEssential: isEssential,
                            ),
                            successMessage: 'Category "$name" added.',
                          );
                          if (res != null && dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bundle = state.bundle;
    if (bundle == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final categoriesById = <String, SpendingCategoryRecord>{
      for (final c in bundle.snapshot.spendingCategories) c.id: c,
    };

    final padalaEntries = <MapEntry<String, Money>>[];
    final essentialEntries = <MapEntry<String, Money>>[];
    final nonEssentialEntries = <MapEntry<String, Money>>[];

    for (final entry in bundle.spending.byCategoryId.entries) {
      final cat = categoriesById[entry.key];
      final name = cat?.name ?? entry.key;
      if (name.toLowerCase().contains('padala')) {
        padalaEntries.add(entry);
      } else if (cat?.isEssential ?? false) {
        essentialEntries.add(entry);
      } else {
        nonEssentialEntries.add(entry);
      }
    }

    final padalaObligations = bundle.obligations.dueInWindowOccurrences
        .where((occ) {
      for (final t in bundle.snapshot.obligationTemplates) {
        if (t.id == occ.templateId && t.kind == ObligationKind.padala) {
          return true;
        }
      }
      return false;
    }).toList();

    return ListView(
      key: const Key('spending_screen_list'),
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Spending', style: textTheme.headlineSmall),
                CommittedRevisionTag(
                  key: const Key('spending_revision_tag'),
                  committedRevision: bundle.committedRevision,
                ),
                Text(
                  '${bundle.context.window.startInclusive} to ${bundle.context.window.endInclusive}',
                  style: textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            OutlinedButton.icon(
              key: const Key('spending_add_category_btn'),
              onPressed: state.isReadOnlyRecovery
                  ? null
                  : () => _showCreateCategoryDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Category'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Actual Expenditure',
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Semantics(
                label:
                    'Total spending ${bundle.spending.totalExpenditure.formatPhp()}',
                child: Text(
                  bundle.spending.totalExpenditure.formatPhp(),
                  key: const Key('spending_total_value'),
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Transfers, savings movements, and debt principal repayments are excluded.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Essential Spending', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              if (essentialEntries.isEmpty)
                Text(
                  'No essential expenses in this window.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                )
              else
                for (final e in essentialEntries)
                  KeyValueRow(
                    label: categoriesById[e.key]?.name ?? e.key,
                    subtitle: 'Essential',
                    value: e.value.formatPhp(),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Non-Essential & Uncategorized', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              if (nonEssentialEntries.isEmpty &&
                  bundle.spending.uncategorizedExpenditure.isZero)
                Text(
                  'No non-essential expenses in this window.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                )
              else ...<Widget>[
                for (final e in nonEssentialEntries)
                  KeyValueRow(
                    label: categoriesById[e.key]?.name ?? e.key,
                    subtitle: 'Non-essential',
                    value: e.value.formatPhp(),
                  ),
                if (!bundle.spending.uncategorizedExpenditure.isZero)
                  KeyValueRow(
                    label: 'Uncategorized',
                    value: bundle.spending.uncategorizedExpenditure.formatPhp(),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Padala (Tracked Separately)', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              if (padalaEntries.isEmpty && padalaObligations.isEmpty)
                Text(
                  'No Padala entries in this window.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                )
              else ...<Widget>[
                for (final e in padalaEntries)
                  KeyValueRow(
                    label: categoriesById[e.key]?.name ?? e.key,
                    subtitle: 'Padala expense',
                    value: e.value.formatPhp(),
                  ),
                for (final occ in padalaObligations)
                  KeyValueRow(
                    label: 'Padala commitment (${occ.dueLocalDate})',
                    subtitle: 'Paid ${occ.paidAmount.formatPhp()} of ${occ.dueAmount.formatPhp()}',
                    value: occ.unpaidAmount.formatPhp(),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Spending Categories', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              if (bundle.snapshot.spendingCategories.isEmpty)
                Text(
                  'No custom categories yet.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (final c in bundle.snapshot.spendingCategories)
                      Chip(
                        label: Text(
                          c.isEssential ? '${c.name} • Essential' : c.name,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
