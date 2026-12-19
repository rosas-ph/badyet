import 'package:material_ui/material_ui.dart';

import '../../application/application.dart';
import '../../domain/domain.dart';
import '../state/badyet_app_state.dart';
import '../theme/badyet_paper_theme.dart';
import '../widgets/date_formatting.dart';
import '../widgets/form_dialog_host.dart';
import '../widgets/ledger_dialogs.dart';
import '../widgets/money_input_field.dart';
import '../widgets/paper_components.dart';
import '../widgets/status_banners.dart';

/// Journal destination: "What actually happened?" (§3).
///
/// Displays the chronological append-only ledger feed and submits typed commands
/// with single-intent idempotent `commandId`s (AN-07).
class JournalScreen extends StatefulWidget {
  const JournalScreen({
    required this.state,
    this.showBottomActions = true,
    super.key,
  });

  final BadyetAppState state;
  final bool showBottomActions;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _menuController;
  late final Animation<double> _menuCurve;
  bool _isMenuOpen = false;

  BadyetAppState get state => widget.state;

  @override
  void initState() {
    super.initState();
    _menuController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _menuCurve = CurvedAnimation(
      parent: _menuController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
  }

  @override
  void didUpdateWidget(covariant JournalScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showBottomActions && !widget.showBottomActions) {
      if (_isMenuOpen || !_menuController.isDismissed) {
        _isMenuOpen = false;
        _menuController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _menuController.dispose();
    super.dispose();
  }

  void _toggleMenu() {
    if (_isMenuOpen) {
      _closeMenu();
    } else {
      setState(() => _isMenuOpen = true);
      _menuController.forward();
    }
  }

  void _closeMenu() {
    if (!_isMenuOpen && _menuController.isDismissed) return;
    setState(() => _isMenuOpen = false);
    _menuController.reverse();
  }

  Future<void> _showExpenseDialog(BuildContext context) async {
    await showRecordExpenseDialog(context, state);
  }

  Future<void> _showIncomeDialog(BuildContext context) async {
    final bundle = state.bundle;
    if (bundle == null || bundle.snapshot.accounts.isEmpty) return;

    final formKey = GlobalKey<FormState>();
    var selectedAccountId = bundle.snapshot.accounts.first.id;
    String? selectedSourceId;
    final commandId = state.nextCommandId();
    var submitting = false;

    await showPaperDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 2,
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter setModalState,
          ) {
            final amountController = controllers[0];
            final noteController = controllers[1];
            return AlertDialog(
              title: const Text('Record Income'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      DropdownButtonFormField<String>(
                        initialValue: selectedAccountId,
                        isExpanded: true,
                        decoration: const InputDecoration(labelText: 'Account'),
                        items: bundle.snapshot.accounts
                            .map(
                              (a) => DropdownMenuItem<String>(
                                value: a.id,
                                child: Text(
                                  a.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) {
                            setModalState(() => selectedAccountId = v);
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        key: const Key('income_amount_field'),
                        controller: amountController,
                        labelText: 'Amount (PHP)',
                      ),
                      if (bundle.snapshot.incomeSources.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String?>(
                          initialValue: selectedSourceId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Income source (optional)',
                          ),
                          items: <DropdownMenuItem<String?>>[
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('One-time / Unassigned'),
                            ),
                            ...bundle.snapshot.incomeSources.map(
                              (s) => DropdownMenuItem<String?>(
                                value: s.id,
                                child: Text(
                                  s.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (String? v) =>
                              setModalState(() => selectedSourceId = v),
                        ),
                      ],
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('income_note_field'),
                        controller: noteController,
                        decoration: const InputDecoration(
                          labelText: 'Note (optional)',
                          hintText: 'Add a short note...',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  key: const Key('income_submit_button'),
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final amount =
                              MoneyInputField.tryParse(amountController.text);
                          if (amount == null) return;
                          setModalState(() => submitting = true);
                          await state.submitCommand(
                            RecordIncomeCommand(
                              commandId: commandId,
                              accountId: selectedAccountId,
                              amount: amount,
                              effectiveLocalDate: state.evaluationDate,
                              timezone: state.timezone,
                              incomeSourceId: selectedSourceId,
                              note: noteController.text.trim().isEmpty
                                  ? null
                                  : noteController.text.trim(),
                            ),
                            successMessage:
                                'Income ${amount.formatPhp()} recorded.',
                          );
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        },
                  child: const Text('Save Income'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showTransferDialog(BuildContext context) async {
    final bundle = state.bundle;
    if (bundle == null || bundle.snapshot.accounts.length < 2) {
      await showPaperDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            key: const Key('journal_transfer_needs_two_accounts_dialog'),
            title: const Text('Add Another Account'),
            content: const Text(
              'Transfers move cash between two accounts. Add a second account in You > Your Money first.',
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('OK'),
              ),
            ],
          );
        },
      );
      return;
    }

    final formKey = GlobalKey<FormState>();
    var fromId = bundle.snapshot.accounts[0].id;
    var toId = bundle.snapshot.accounts[1].id;
    final commandId = state.nextCommandId();
    var submitting = false;

    await showPaperDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 2,
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter setModalState,
          ) {
            final amountController = controllers[0];
            final noteController = controllers[1];
            return AlertDialog(
              title: const Text('Move Money Between Accounts'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      DropdownButtonFormField<String>(
                        initialValue: fromId,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'From account'),
                        items: bundle.snapshot.accounts
                            .map(
                              (a) => DropdownMenuItem<String>(
                                value: a.id,
                                child: Text(
                                  a.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) setModalState(() => fromId = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: toId,
                        isExpanded: true,
                        decoration:
                            const InputDecoration(labelText: 'To account'),
                        items: bundle.snapshot.accounts
                            .map(
                              (a) => DropdownMenuItem<String>(
                                value: a.id,
                                child: Text(
                                  a.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (String? v) {
                          if (v != null) setModalState(() => toId = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        controller: amountController,
                        labelText: 'Transfer amount (PHP)',
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        key: const Key('transfer_note_field'),
                        controller: noteController,
                        decoration: const InputDecoration(
                          labelText: 'Note (optional)',
                          hintText: 'Add a short note...',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final amount =
                              MoneyInputField.tryParse(amountController.text);
                          if (amount == null) return;
                          setModalState(() => submitting = true);
                          await state.submitCommand(
                            TransferCashCommand(
                              commandId: commandId,
                              fromAccountId: fromId,
                              toAccountId: toId,
                              amount: amount,
                              effectiveLocalDate: state.evaluationDate,
                              timezone: state.timezone,
                              note: noteController.text.trim().isEmpty
                                  ? null
                                  : noteController.text.trim(),
                            ),
                            successMessage:
                                'Transfer ${amount.formatPhp()} saved.',
                          );
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        },
                  child: const Text('Transfer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showBorrowDialog(BuildContext context) async {
    final bundle = state.bundle;
    if (bundle == null) return;

    final formKey = GlobalKey<FormState>();
    String? disburseAccountId;
    final commandId = state.nextCommandId();
    var submitting = false;

    await showPaperDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 2,
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter setModalState,
          ) {
            final nameController = controllers[0];
            final principalController = controllers[1];
            return AlertDialog(
              title: const Text('Borrow Money'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      TextFormField(
                        controller: nameController,
                        decoration:
                            const InputDecoration(labelText: 'Loan name'),
                        validator: (String? v) =>
                            (v ?? '').trim().isEmpty ? 'Enter a name.' : null,
                      ),
                      const SizedBox(height: 12),
                      MoneyInputField(
                        controller: principalController,
                        labelText: 'Principal amount (PHP)',
                        helperText: 'Increases debt; never counts as income.',
                      ),
                      if (bundle.snapshot.accounts.isNotEmpty) ...<Widget>[
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String?>(
                          initialValue: disburseAccountId,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Disburse to account (optional)',
                          ),
                          items: <DropdownMenuItem<String?>>[
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('No cash disbursement'),
                            ),
                            ...bundle.snapshot.accounts.map(
                              (a) => DropdownMenuItem<String?>(
                                value: a.id,
                                child: Text(
                                  a.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (String? v) =>
                              setModalState(() => disburseAccountId = v),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final principal =
                              MoneyInputField.tryParse(principalController.text);
                          if (principal == null) return;
                          setModalState(() => submitting = true);
                          await state.submitCommand(
                            BorrowMoneyCommand(
                              commandId: commandId,
                              name: nameController.text.trim(),
                              principal: principal,
                              disburseToAccountId: disburseAccountId,
                              effectiveLocalDate: state.evaluationDate,
                              timezone: state.timezone,
                            ),
                            successMessage:
                                'Borrowing ${principal.formatPhp()} recorded.',
                          );
                          if (dialogContext.mounted) {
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

  static String _eventTypeLabel(LedgerEventType type) {
    switch (type) {
      case LedgerEventType.income:
        return 'Income';
      case LedgerEventType.expense:
        return 'Expense';
      case LedgerEventType.transfer:
        return 'Transfer';
      case LedgerEventType.reconciliationAdjustment:
        return 'Balance check';
      case LedgerEventType.correctionReversal:
        return 'Removed entry';
      case LedgerEventType.debtOpening:
        return 'Opening debt';
      case LedgerEventType.debtBorrowing:
        return 'Borrowed money';
      case LedgerEventType.debtRepayment:
        return 'Debt repayment';
      case LedgerEventType.obligationPayment:
        return 'Bill payment';
    }
  }

  Future<void> _showAuditHistorySheet(
    BuildContext context, {
    required LedgerEventRecord displayEvent,
    required List<LedgerEventRecord> historyChain,
    required Map<String, List<CashEffectRecord>> effectsByEvent,
    required Map<String, String> accountsById,
    required int refYear,
  }) async {
    await showPaperModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        final textTheme = Theme.of(sheetContext).textTheme;
        final colorScheme = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Padding(
            key: const Key('journal_audit_sheet'),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(sheetContext).size.height * 0.72,
              ),
              child: ListView(
                shrinkWrap: true,
                children: <Widget>[
                  Text('Entry History', style: textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    'Original records are kept safely for your audit trail.',
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (var i = 0; i < historyChain.length; i++) ...<Widget>[
                    Builder(
                      builder: (BuildContext ctx) {
                        final item = historyChain[i];
                        final isCurrent = item.id == displayEvent.id &&
                            item.eventType != LedgerEventType.correctionReversal;
                        final badge = isCurrent
                            ? 'Current entry'
                            : item.eventType ==
                                    LedgerEventType.correctionReversal
                                ? 'Removed'
                                : 'Original entry';
                        final effects = effectsByEvent[item.id] ??
                            const <CashEffectRecord>[];
                        return PaperCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Wrap(
                                alignment: WrapAlignment.spaceBetween,
                                spacing: 8,
                                runSpacing: 4,
                                children: <Widget>[
                                  Text(
                                    '${_eventTypeLabel(item.eventType)} • $badge',
                                    style: textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    BadyetDateFormatting.formatShortDate(
                                      item.effectiveLocalDate,
                                      referenceYear: refYear,
                                    ),
                                    style: textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              for (final eff in effects)
                                KeyValueRow(
                                  label: accountsById[eff.accountId] ??
                                      eff.accountId,
                                  value: eff.signedAmount.formatPhp(),
                                ),
                              if (item.note != null &&
                                  item.note!.isNotEmpty) ...<Widget>[
                                const SizedBox(height: 4),
                                Text(
                                  item.note!,
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _showCorrectDialog(
    BuildContext context,
    LedgerEventRecord event,
  ) async {
    final canReplace = event.eventType == LedgerEventType.income ||
        event.eventType == LedgerEventType.expense ||
        event.eventType == LedgerEventType.transfer;
    final commandId = state.nextCommandId();
    var submitting = false;

    await showPaperDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return FormDialogHost(
          controllerCount: 1,
          builder: (
            BuildContext ctx,
            List<TextEditingController> controllers,
            StateSetter setModalState,
          ) {
            final replacementController = controllers[0];
            return AlertDialog(
              title: const Text('Edit or Remove Entry'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Update this ${_eventTypeLabel(event.eventType).toLowerCase()} from '
                      '${BadyetDateFormatting.formatShortDate(event.effectiveLocalDate)}. '
                      'Original history stays saved.',
                    ),
                    if (canReplace) ...<Widget>[
                      const SizedBox(height: 12),
                      TextField(
                        controller: replacementController,
                        decoration: const InputDecoration(
                          labelText: 'New amount (optional)',
                          helperText: 'Leave blank to remove this entry.',
                          prefixText: '₱ ',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: submitting
                      ? null
                      : () async {
                          EventReplacement? replacement;
                          final raw = replacementController.text.trim();
                          if (canReplace && raw.isNotEmpty) {
                            final parsed = MoneyInputField.tryParse(raw);
                            if (parsed == null) return;
                            replacement = EventReplacement(amount: parsed);
                          }
                          setModalState(() => submitting = true);
                          await state.submitCommand(
                            CorrectEventCommand(
                              commandId: commandId,
                              targetEventId: event.id,
                              replacement: replacement,
                            ),
                            successMessage: 'Entry updated.',
                          );
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        },
                  child: const Text('Save Change'),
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
    final tokens = BadyetPaperTokens.of(context);
    final eventsById = <String, LedgerEventRecord>{
      for (final e in bundle.snapshot.events) e.id: e,
    };
    final reversalsByTargetId = <String, LedgerEventRecord>{};
    final originalByGroupId = <String, LedgerEventRecord>{};
    final replacementByGroupId = <String, LedgerEventRecord>{};

    for (final e in bundle.snapshot.events) {
      if (e.eventType == LedgerEventType.correctionReversal &&
          e.reversesEventId != null) {
        reversalsByTargetId[e.reversesEventId!] = e;
        final orig = eventsById[e.reversesEventId!];
        if (orig != null && e.correctionGroupId != null) {
          originalByGroupId[e.correctionGroupId!] = orig;
        }
      }
    }
    for (final e in bundle.snapshot.events) {
      if (e.eventType != LedgerEventType.correctionReversal &&
          e.correctionGroupId != null &&
          originalByGroupId.containsKey(e.correctionGroupId)) {
        replacementByGroupId[e.correctionGroupId!] = e;
      }
    }

    List<LedgerEventRecord> buildHistoryChain(LedgerEventRecord event) {
      final chain = <LedgerEventRecord>[event];
      var cursor = event;
      final visited = <String>{event.id};
      while (cursor.correctionGroupId != null) {
        final prev = originalByGroupId[cursor.correctionGroupId!];
        if (prev == null || !visited.add(prev.id)) break;
        chain.add(prev);
        cursor = prev;
      }
      return chain;
    }

    final effectsByEvent = <String, List<CashEffectRecord>>{};
    for (final eff in bundle.snapshot.cashEffects) {
      effectsByEvent
          .putIfAbsent(eff.eventId, () => <CashEffectRecord>[])
          .add(eff);
    }
    final accountsById = <String, String>{
      for (final a in bundle.snapshot.accounts) a.id: a.name,
    };
    final categoriesById = <String, String>{
      for (final c in bundle.snapshot.spendingCategories) c.id: c.name,
    };

    // Build clean feed: collapse reversed originals & reversals when replaced;
    // show active replacements with quiet "Edited" tag and reversal-only as "Removed".
    final visibleEntries = <({
      LedgerEventRecord event,
      bool isEdited,
      bool isRemoved,
      List<LedgerEventRecord> historyChain,
    })>[];

    for (final event in bundle.snapshot.events.reversed) {
      // Skip originals that have been reversed (they appear in the audit sheet).
      if (reversalsByTargetId.containsKey(event.id)) {
        continue;
      }
      // Skip reversals that have a replacement (the replacement carries the Edited tag).
      if (event.eventType == LedgerEventType.correctionReversal) {
        final groupId = event.correctionGroupId;
        if (groupId != null && replacementByGroupId.containsKey(groupId)) {
          continue;
        }
        final orig = event.reversesEventId != null
            ? eventsById[event.reversesEventId!]
            : null;
        visibleEntries.add((
          event: event,
          isEdited: false,
          isRemoved: true,
          historyChain: <LedgerEventRecord>[
            event,
            ?orig,
          ],
        ));
        continue;
      }

      final isEdited = event.correctionGroupId != null &&
          originalByGroupId.containsKey(event.correctionGroupId);
      visibleEntries.add((
        event: event,
        isEdited: isEdited,
        isRemoved: false,
        historyChain: isEdited ? buildHistoryChain(event) : <LedgerEventRecord>[event],
      ));
    }

    // Group visible entries by effective local date (newest date first).
    final groupedDates = <LocalDate>[];
    final entriesByDate = <LocalDate,
        List<({
          LedgerEventRecord event,
          bool isEdited,
          bool isRemoved,
          List<LedgerEventRecord> historyChain,
        })>>{};

    for (final item in visibleEntries) {
      final date = item.event.effectiveLocalDate;
      if (!entriesByDate.containsKey(date)) {
        groupedDates.add(date);
        entriesByDate[date] = <({
          LedgerEventRecord event,
          bool isEdited,
          bool isRemoved,
          List<LedgerEventRecord> historyChain,
        })>[];
      }
      entriesByDate[date]!.add(item);
    }
    groupedDates.sort((a, b) => b.compareTo(a));

    final evalDate = bundle.context.evaluationDate;
    final fabDisabled = state.isReadOnlyRecovery;

    return Stack(
      children: <Widget>[
        ListView(
          key: const Key('journal_screen_list'),
          padding: const EdgeInsets.fromLTRB(
            16,
            16,
            16,
            PaperBottomActionOverlay.listBottomClearance,
          ),
          children: <Widget>[
            Text('Journal', style: textTheme.headlineSmall),
            CommittedRevisionTag(
              key: const Key('journal_revision_tag'),
              committedRevision: bundle.committedRevision,
            ),
            const SizedBox(height: 16),
            if (groupedDates.isEmpty)
              PaperCard(
                child: Text(
                  'No entries yet. Record expenses, income, or transfers here to keep an honest daily log.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (var dIdx = 0; dIdx < groupedDates.length; dIdx++) ...<Widget>[
                if (dIdx > 0) const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    BadyetDateFormatting.formatJournalDayHeader(
                      groupedDates[dIdx],
                      evalDate,
                    ),
                    key: Key(
                      'journal_day_header_${groupedDates[dIdx].toIsoString()}',
                    ),
                    style: textTheme.titleSmall?.copyWith(
                      color: tokens.mutedInk,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                for (final item
                    in entriesByDate[groupedDates[dIdx]]!) ...<Widget>[
                  Builder(
                    builder: (BuildContext ctx) {
                      final event = item.event;
                      final canInspectHistory =
                          item.isEdited || item.isRemoved;
                      final originalForRemoved = item.isRemoved &&
                              event.reversesEventId != null
                          ? eventsById[event.reversesEventId!]
                          : null;
                      final displayTitle = item.isRemoved &&
                              originalForRemoved != null
                          ? _eventTypeLabel(originalForRemoved.eventType)
                          : _eventTypeLabel(event.eventType);
                      final categoryName = event.categoryId != null
                          ? categoriesById[event.categoryId!]
                          : null;
                      final displayEffects = item.isRemoved &&
                              originalForRemoved != null
                          ? (effectsByEvent[originalForRemoved.id] ??
                              const <CashEffectRecord>[])
                          : (effectsByEvent[event.id] ??
                              const <CashEffectRecord>[]);
                      final displayNote =
                          (event.note != null && event.note!.isNotEmpty)
                              ? event.note
                              : (item.isRemoved
                                  ? originalForRemoved?.note
                                  : null);

                      final cardContent = PaperCard(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                Expanded(
                                  child: Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: <Widget>[
                                      Text(
                                        categoryName == null
                                            ? displayTitle
                                            : '$displayTitle • $categoryName',
                                        style: textTheme.titleSmall?.copyWith(
                                          color: tokens.primaryInk,
                                          fontWeight: FontWeight.w500,
                                          decoration: item.isRemoved
                                              ? TextDecoration.lineThrough
                                              : null,
                                        ),
                                      ),
                                      if (item.isEdited)
                                        Container(
                                          key: Key(
                                            'journal_edited_tag_${event.id}',
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: tokens.secondarySurface,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: tokens.rulingColor,
                                            ),
                                          ),
                                          child: Text(
                                            'Edited',
                                            style:
                                                textTheme.labelSmall?.copyWith(
                                              color: tokens.primaryInk,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        )
                                      else if (item.isRemoved)
                                        Container(
                                          key: Key(
                                            'journal_removed_tag_${event.id}',
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: tokens.secondarySurface,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                            border: Border.all(
                                              color: tokens.rulingColor,
                                            ),
                                          ),
                                          child: Text(
                                            'Removed',
                                            style:
                                                textTheme.labelSmall?.copyWith(
                                              color: tokens.mutedInk,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                if (!item.isRemoved &&
                                    !state.isReadOnlyRecovery)
                                  PaperInkButton(
                                    key: Key('journal_edit_${event.id}'),
                                    label: 'Edit',
                                    variant: PaperButtonVariant.tertiary,
                                    onPressed: () =>
                                        _showCorrectDialog(context, event),
                                  ),
                              ],
                            ),
                            for (final eff in displayEffects)
                              KeyValueRow(
                                label: accountsById[eff.accountId] ??
                                    eff.accountId,
                                value: eff.signedAmount.formatPhp(),
                                valueColor: item.isRemoved
                                    ? tokens.mutedInk
                                    : eff.signedAmount.isNegative
                                        ? colorScheme.error
                                        : tokens.primaryInk,
                              ),
                            if (displayNote != null &&
                                displayNote.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                displayNote,
                                style: textTheme.bodySmall?.copyWith(
                                  color: tokens.mutedInk,
                                ),
                              ),
                            ],
                            if (canInspectHistory) ...<Widget>[
                              const SizedBox(height: 4),
                              Text(
                                'Tap to view original entry',
                                style: textTheme.labelSmall?.copyWith(
                                  color: tokens.mutedInk,
                                ),
                              ),
                            ],
                          ],
                        ),
                      );

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: canInspectHistory
                            ? InkWell(
                                key: Key('journal_entry_${event.id}'),
                                onTap: () => _showAuditHistorySheet(
                                  ctx,
                                  displayEvent: event,
                                  historyChain: item.historyChain,
                                  effectsByEvent: effectsByEvent,
                                  accountsById: accountsById,
                                  refYear: evalDate.year,
                                ),
                                borderRadius: BorderRadius.circular(8),
                                splashColor: tokens.highlightWash,
                                highlightColor: Colors.transparent,
                                child: cardContent,
                              )
                            : cardContent,
                      );
                    },
                  ),
                ],
              ],
          ],
        ),
        if (_isMenuOpen && widget.showBottomActions)
          Positioned.fill(
            child: GestureDetector(
              key: const Key('journal_fab_scrim'),
              behavior: HitTestBehavior.opaque,
              onTap: _closeMenu,
              child: const ColoredBox(color: Colors.transparent),
            ),
          ),
        PaperBottomActionOverlay(
          key: const Key('journal_bottom_actions_overlay'),
          visible: widget.showBottomActions,
          right: null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              AnimatedBuilder(
                animation: _menuCurve,
                builder: (BuildContext _, Widget? child) {
                  if (!_isMenuOpen && _menuController.isDismissed) {
                    return const SizedBox.shrink();
                  }
                  final t = _menuCurve.value;
                  return IgnorePointer(
                    ignoring: !_isMenuOpen,
                    child: ClipRect(
                      child: Align(
                        alignment: Alignment.bottomLeft,
                        heightFactor: t.clamp(0.0, 1.0),
                        child: Opacity(
                          opacity: t.clamp(0.0, 1.0),
                          child: Transform.translate(
                            offset: Offset(0, (1.0 - t) * 10.0),
                            child: child,
                          ),
                        ),
                      ),
                    ),
                  );
                },
                child: Padding(
                  key: const Key('journal_speed_dial_menu'),
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      PaperInkButton(
                        key: const Key('journal_add_expense_btn'),
                        label: 'Expense',
                        variant: PaperButtonVariant.secondary,
                        onPressed: fabDisabled
                            ? null
                            : () {
                                _closeMenu();
                                _showExpenseDialog(context);
                              },
                      ),
                      const SizedBox(height: 8),
                      PaperInkButton(
                        key: const Key('journal_add_income_btn'),
                        label: 'Income',
                        variant: PaperButtonVariant.secondary,
                        onPressed: fabDisabled
                            ? null
                            : () {
                                _closeMenu();
                                _showIncomeDialog(context);
                              },
                      ),
                      const SizedBox(height: 8),
                      PaperInkButton(
                        key: const Key('journal_add_transfer_btn'),
                        label: 'Transfer',
                        variant: PaperButtonVariant.secondary,
                        onPressed: fabDisabled
                            ? null
                            : () {
                                _closeMenu();
                                _showTransferDialog(context);
                              },
                      ),
                      const SizedBox(height: 8),
                      PaperInkButton(
                        key: const Key('journal_add_borrow_btn'),
                        label: 'Borrow',
                        variant: PaperButtonVariant.secondary,
                        onPressed: fabDisabled
                            ? null
                            : () {
                                _closeMenu();
                                _showBorrowDialog(context);
                              },
                      ),
                    ],
                  ),
                ),
              ),
              Semantics(
                button: true,
                enabled: !fabDisabled,
                label: _isMenuOpen
                    ? 'Close journal actions'
                    : 'New journal entry',
                child: Material(
                  color: fabDisabled
                      ? tokens.disabledAccentFill
                      : tokens.actionButtonColor,
                  shape: const CircleBorder(),
                  elevation: 2,
                  shadowColor: Colors.black.withValues(alpha: 0.22),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: const Key('journal_speed_dial_fab'),
                    onTap: fabDisabled ? null : _toggleMenu,
                    customBorder: const CircleBorder(),
                    splashColor:
                        tokens.onActionButtonColor.withValues(alpha: 0.16),
                    highlightColor: Colors.transparent,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: RotationTransition(
                          turns: Tween<double>(begin: 0.0, end: 0.125)
                              .animate(_menuCurve),
                          child: Icon(
                            Icons.add,
                            size: 24,
                            color: fabDisabled
                                ? tokens.mutedInk
                                : tokens.onActionButtonColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
