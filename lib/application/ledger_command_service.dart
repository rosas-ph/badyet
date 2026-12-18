import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/domain.dart';
import '../persistence/persistence.dart';
import 'canonical_payload_hasher.dart';
import 'command_result.dart';
import 'commands.dart';

/// Optional hook invoked right before SQLite transaction commit for deterministic
/// interruption/rollback verification (AT-03, AT-12).
typedef BeforeCommitHook = Future<void> Function(
  String commandType,
  String commandId,
);

/// Atomic, idempotent application command orchestrator for Slice 1.
///
/// Follows the approved lifecycle (Domain Architecture §8):
/// validate format -> open DB transaction -> resolve idempotency -> read authoritative
/// state -> validate invariants -> append rows -> bump revision -> commit.
class LedgerCommandService {
  LedgerCommandService(
    this._db, {
    Uuid? uuid,
    DateTime Function()? clock,
    this.beforeCommitHook,
    this.accessMode = DatabaseAccessMode.readWrite,
    this.accessModeProvider,
  })  : _uuid = uuid ?? const Uuid(),
        _clock = clock ?? _defaultUtcClock;

  final BadyetDatabase _db;
  final Uuid _uuid;
  final DateTime Function() _clock;
  final BeforeCommitHook? beforeCommitHook;
  final DatabaseAccessMode accessMode;
  final DatabaseAccessMode Function()? accessModeProvider;

  DatabaseAccessMode get effectiveAccessMode {
    if (_db.readOnly) return DatabaseAccessMode.readOnlyRecovery;
    return accessModeProvider?.call() ?? accessMode;
  }

  static DateTime _defaultUtcClock() => DateTime.now().toUtc();

  Future<CommandResult> execute(LedgerCommand command) async {
    if (effectiveAccessMode == DatabaseAccessMode.readOnlyRecovery) {
      throw DomainException(
        DomainErrorCode.readOnlyRecovery,
        'Database is in read-only recovery mode; command "${command.commandType}" rejected.',
        details: <String, Object?>{
          'commandId': command.commandId,
          'commandType': command.commandType,
        },
      );
    }

    _validateCommandFormat(command);

    final fingerprint = CanonicalPayloadHasher.fingerprint(
      commandType: command.commandType,
      payload: command.toCanonicalPayload(),
    );

    return _db.transaction<CommandResult>(() async {
      final existing = await _db.findCommandReceipt(command.commandId);
      if (existing != null) {
        if (existing.payloadFingerprint != fingerprint) {
          throw DomainException(
            DomainErrorCode.idempotencyConflict,
            'Command "${command.commandId}" was previously committed with a different payload.',
            details: <String, Object?>{
              'commandId': command.commandId,
              'existingCommandType': existing.commandType,
              'incomingCommandType': command.commandType,
            },
          );
        }
        return CommandResult.fromReceiptJson(
          commandId: existing.commandId,
          commandType: existing.commandType,
          committedRevision: existing.committedRevision,
          resultJson: existing.resultJson,
          wasIdempotentReplay: true,
        );
      }

      final nowUtc = _clock().toUtc().toIso8601String();
      final nextRevision = await _db.incrementCommittedRevision(nowUtc);

      final resultData = await _executeValidated(
        command: command,
        fingerprint: fingerprint,
        committedRevision: nextRevision,
        nowUtc: nowUtc,
      );

      final hook = beforeCommitHook;
      if (hook != null) {
        await hook(command.commandType, command.commandId);
      }

      return CommandResult(
        commandId: command.commandId,
        commandType: command.commandType,
        committedRevision: nextRevision,
        wasIdempotentReplay: false,
        data: Map<String, Object?>.unmodifiable(resultData),
      );
    });
  }

  void _validateCommandFormat(LedgerCommand command) {
    if (command.commandId.trim().isEmpty) {
      throw const DomainException(
        DomainErrorCode.invalidInput,
        'commandId cannot be empty.',
      );
    }

    switch (command) {
      case OpenAccountCommand():
        if (command.name.trim().isEmpty) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'Account name cannot be empty.',
          );
        }
        _assertPhp(command.openingBalance);
        if (command.openingBalance.isNegative) {
          throw const DomainException(
            DomainErrorCode.negativeOpeningBalance,
            'Opening balance checkpoint cannot be negative.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case CreateSpendingCategoryCommand():
        if (command.name.trim().isEmpty) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'Spending category name cannot be empty.',
          );
        }
      case CreateIncomeSourceCommand():
        if (command.name.trim().isEmpty) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'Income source name cannot be empty.',
          );
        }
        if (command.expectedAmount != null) {
          _assertPhp(command.expectedAmount!);
          if (!command.expectedAmount!.isPositive) {
            throw const DomainException(
              DomainErrorCode.nonPositiveAmount,
              'Expected income amount must be positive when provided.',
            );
          }
        }
      case RecordIncomeCommand():
        _assertPhp(command.amount);
        if (!command.amount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Income receipt amount must be strictly positive.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case RecordExpenseCommand():
        _assertPhp(command.amount);
        if (!command.amount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Expense amount must be strictly positive.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case TransferCashCommand():
        if (command.fromAccountId == command.toAccountId) {
          throw const DomainException(
            DomainErrorCode.sameAccountTransfer,
            'Transfer source and destination accounts must be distinct.',
          );
        }
        _assertPhp(command.amount);
        if (!command.amount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Transfer amount must be strictly positive.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case CorrectEventCommand():
        if (command.targetEventId.trim().isEmpty) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'targetEventId cannot be empty.',
          );
        }
        final replacement = command.replacement;
        if (replacement != null) {
          _assertPhp(replacement.amount);
          if (replacement.timezone != null) {
            IanaTimezone.validate(replacement.timezone!);
          }
        }
      case ReconcileBalanceCommand():
        _assertPhp(command.observedBalance);
        IanaTimezone.validate(command.timezone);
    }
  }

  void _assertPhp(Money money) {
    if (money.currency != kPhpCurrency) {
      throw DomainException(
        DomainErrorCode.unsupportedCurrency,
        'Unsupported currency "${money.currency}". Only $kPhpCurrency is supported.',
      );
    }
  }

  Future<void> _insertCommandReceipt({
    required LedgerCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
    required Map<String, Object?> resultData,
  }) async {
    await _db.into(_db.commandReceipts).insert(
          CommandReceiptsCompanion.insert(
            commandId: command.commandId,
            commandType: command.commandType,
            payloadFingerprint: fingerprint,
            resultJson: jsonEncode(resultData),
            committedRevision: committedRevision,
            createdAtUtc: nowUtc,
          ),
        );
  }

  Future<Map<String, Object?>> _executeValidated({
    required LedgerCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    switch (command) {
      case OpenAccountCommand():
        return _handleOpenAccount(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case CreateSpendingCategoryCommand():
        return _handleCreateSpendingCategory(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case CreateIncomeSourceCommand():
        return _handleCreateIncomeSource(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case RecordIncomeCommand():
        return _handleRecordIncome(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case RecordExpenseCommand():
        return _handleRecordExpense(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case TransferCashCommand():
        return _handleTransferCash(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case CorrectEventCommand():
        return _handleCorrectEvent(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case ReconcileBalanceCommand():
        return _handleReconcileBalance(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
    }
  }

  Future<Map<String, Object?>> _handleOpenAccount({
    required OpenAccountCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    final accountId = command.accountId ?? _uuid.v4();
    final existingAccount = await _db.findAccountById(accountId);
    if (existingAccount != null) {
      throw DomainException(
        DomainErrorCode.accountAlreadyExists,
        'Account "$accountId" already exists.',
      );
    }

    final checkpointId = _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);
    final resultData = <String, Object?>{
      'accountId': accountId,
      'checkpointId': checkpointId,
      'openingBalanceCentavos': command.openingBalance.centavos,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.financialAccounts).insert(
          FinancialAccountsCompanion.insert(
            id: accountId,
            name: command.name.trim(),
            accountType: command.accountType.dbValue,
            isEligible: Value<bool>(command.isEligible),
            createdAtUtc: nowUtc,
          ),
        );

    await _db.into(_db.openingCheckpoints).insert(
          OpeningCheckpointsCompanion.insert(
            id: checkpointId,
            accountId: accountId,
            amountCentavos: command.openingBalance.centavos,
            currency: const Value<String>(kPhpCurrency),
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            commandId: command.commandId,
            createdAtUtc: nowUtc,
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleCreateSpendingCategory({
    required CreateSpendingCategoryCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    final categoryId = command.categoryId ?? _uuid.v4();
    final resultData = <String, Object?>{
      'categoryId': categoryId,
      'name': command.name.trim(),
      'isEssential': command.isEssential,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.spendingCategories).insert(
          SpendingCategoriesCompanion.insert(
            id: categoryId,
            name: command.name.trim(),
            isEssential: Value<bool>(command.isEssential),
            createdAtUtc: nowUtc,
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleCreateIncomeSource({
    required CreateIncomeSourceCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    final sourceId = command.sourceId ?? _uuid.v4();
    final resultData = <String, Object?>{
      'sourceId': sourceId,
      'name': command.name.trim(),
      'expectedFrequency': command.expectedFrequency?.trim(),
      'expectedAmountCentavos': command.expectedAmount?.centavos,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.incomeSources).insert(
          IncomeSourcesCompanion.insert(
            id: sourceId,
            name: command.name.trim(),
            expectedFrequency: Value<String?>(command.expectedFrequency?.trim()),
            expectedAmountCentavos:
                Value<int?>(command.expectedAmount?.centavos),
            expectedCurrency: const Value<String>(kPhpCurrency),
            createdAtUtc: nowUtc,
          ),
        );

    return resultData;
  }

  Future<FinancialAccount> _requireActiveAccount(String accountId) async {
    final account = await _db.findAccountById(accountId);
    if (account == null) {
      throw DomainException(
        DomainErrorCode.accountNotFound,
        'Account "$accountId" does not exist.',
      );
    }
    if (account.archivedAtUtc != null) {
      throw DomainException(
        DomainErrorCode.accountArchived,
        'Account "$accountId" is archived.',
      );
    }
    return account;
  }

  Future<Map<String, Object?>> _handleRecordIncome({
    required RecordIncomeCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    await _requireActiveAccount(command.accountId);
    if (command.incomeSourceId != null) {
      final source = await _db.findIncomeSourceById(command.incomeSourceId!);
      if (source == null) {
        throw DomainException(
          DomainErrorCode.incomeSourceNotFound,
          'IncomeSource "${command.incomeSourceId}" does not exist.',
        );
      }
    }

    final eventId = command.eventId ?? _uuid.v4();
    final effectId = _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);
    final resultData = <String, Object?>{
      'eventId': eventId,
      'cashEffectId': effectId,
      'accountId': command.accountId,
      'amountCentavos': command.amount.centavos,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.ledgerEvents).insert(
          LedgerEventsCompanion.insert(
            id: eventId,
            eventType: LedgerEventType.income.dbValue,
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            incomeSourceId: Value<String?>(command.incomeSourceId),
            note: Value<String?>(command.note),
          ),
        );

    await _db.into(_db.cashEffects).insert(
          CashEffectsCompanion.insert(
            id: effectId,
            eventId: eventId,
            accountId: command.accountId,
            signedAmountCentavos: command.amount.centavos,
            currency: const Value<String>(kPhpCurrency),
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleRecordExpense({
    required RecordExpenseCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    await _requireActiveAccount(command.accountId);
    if (command.categoryId != null) {
      final category = await _db.findSpendingCategoryById(command.categoryId!);
      if (category == null) {
        throw DomainException(
          DomainErrorCode.categoryNotFound,
          'SpendingCategory "${command.categoryId}" does not exist.',
        );
      }
    }

    // OD-02: ordinary outflows cannot create overdraft.
    final currentBalance = await _db.deriveAccountBalance(command.accountId);
    if (currentBalance < command.amount) {
      throw DomainException(
        DomainErrorCode.insufficientFunds,
        'Insufficient funds in account "${command.accountId}": '
        'available ${currentBalance.formatPhp()}, required ${command.amount.formatPhp()}.',
        details: <String, Object?>{
          'accountId': command.accountId,
          'availableCentavos': currentBalance.centavos,
          'requiredCentavos': command.amount.centavos,
        },
      );
    }

    final eventId = command.eventId ?? _uuid.v4();
    final effectId = _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);
    final debit = -command.amount;
    final resultData = <String, Object?>{
      'eventId': eventId,
      'cashEffectId': effectId,
      'accountId': command.accountId,
      'amountCentavos': command.amount.centavos,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.ledgerEvents).insert(
          LedgerEventsCompanion.insert(
            id: eventId,
            eventType: LedgerEventType.expense.dbValue,
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            categoryId: Value<String?>(command.categoryId),
            note: Value<String?>(command.note),
          ),
        );

    await _db.into(_db.cashEffects).insert(
          CashEffectsCompanion.insert(
            id: effectId,
            eventId: eventId,
            accountId: command.accountId,
            signedAmountCentavos: debit.centavos,
            currency: const Value<String>(kPhpCurrency),
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleTransferCash({
    required TransferCashCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    await _requireActiveAccount(command.fromAccountId);
    await _requireActiveAccount(command.toAccountId);

    // OD-02: ordinary transfers cannot create overdraft.
    final sourceBalance = await _db.deriveAccountBalance(command.fromAccountId);
    if (sourceBalance < command.amount) {
      throw DomainException(
        DomainErrorCode.insufficientFunds,
        'Insufficient funds in source account "${command.fromAccountId}": '
        'available ${sourceBalance.formatPhp()}, required ${command.amount.formatPhp()}.',
        details: <String, Object?>{
          'fromAccountId': command.fromAccountId,
          'availableCentavos': sourceBalance.centavos,
          'requiredCentavos': command.amount.centavos,
        },
      );
    }

    final eventId = command.eventId ?? _uuid.v4();
    final debitEffectId = _uuid.v4();
    final creditEffectId = _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);
    final debit = -command.amount;
    final credit = command.amount;

    // Invariant I-03 check before persisting.
    assert((debit + credit).isZero);

    final resultData = <String, Object?>{
      'eventId': eventId,
      'debitEffectId': debitEffectId,
      'creditEffectId': creditEffectId,
      'fromAccountId': command.fromAccountId,
      'toAccountId': command.toAccountId,
      'amountCentavos': command.amount.centavos,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.ledgerEvents).insert(
          LedgerEventsCompanion.insert(
            id: eventId,
            eventType: LedgerEventType.transfer.dbValue,
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            note: Value<String?>(command.note),
          ),
        );

    await _db.into(_db.cashEffects).insert(
          CashEffectsCompanion.insert(
            id: debitEffectId,
            eventId: eventId,
            accountId: command.fromAccountId,
            signedAmountCentavos: debit.centavos,
            currency: const Value<String>(kPhpCurrency),
          ),
        );

    await _db.into(_db.cashEffects).insert(
          CashEffectsCompanion.insert(
            id: creditEffectId,
            eventId: eventId,
            accountId: command.toAccountId,
            signedAmountCentavos: credit.centavos,
            currency: const Value<String>(kPhpCurrency),
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleCorrectEvent({
    required CorrectEventCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    final target = await _db.findLedgerEventById(command.targetEventId);
    if (target == null) {
      throw DomainException(
        DomainErrorCode.eventNotFound,
        'Target event "${command.targetEventId}" does not exist.',
      );
    }

    final targetType = LedgerEventType.fromDbValue(target.eventType);
    if (targetType == LedgerEventType.correctionReversal) {
      throw DomainException(
        DomainErrorCode.eventNotCorrectable,
        'Cannot reverse a correctionReversal event ("${target.id}").',
      );
    }

    // AN-03: reversal cannot be applied twice.
    final existingReversal = await _db.findReversalForEvent(target.id);
    if (existingReversal != null) {
      throw DomainException(
        DomainErrorCode.eventAlreadyReversed,
        'Event "${target.id}" has already been reversed by "${existingReversal.id}".',
        details: <String, Object?>{
          'targetEventId': target.id,
          'existingReversalId': existingReversal.id,
        },
      );
    }

    final targetEffects = await _db.findCashEffectsForEvent(target.id);
    if (targetEffects.isEmpty) {
      throw DomainException(
        DomainErrorCode.eventNotCorrectable,
        'Target event "${target.id}" has no cash effects to reverse.',
      );
    }

    final replacement = command.replacement;
    String? replacementEventId;
    List<_PendingCashEffect>? replacementEffects;
    String? replacementDateIso;
    String? replacementTz;
    String? replacementCategoryId;
    String? replacementSourceId;
    String? replacementNote;

    if (replacement != null) {
      replacementEventId = command.replacementEventId ?? _uuid.v4();
      replacementDateIso =
          (replacement.effectiveLocalDate ?? LocalDate.parse(target.effectiveLocalDate))
              .toIsoString();
      replacementTz = IanaTimezone.validate(replacement.timezone ?? target.timezone);
      replacementCategoryId = replacement.categoryId ?? target.categoryId;
      replacementSourceId = replacement.incomeSourceId ?? target.incomeSourceId;
      replacementNote = replacement.note ?? command.note ?? target.note;

      if (replacementCategoryId != null) {
        final category =
            await _db.findSpendingCategoryById(replacementCategoryId);
        if (category == null) {
          throw DomainException(
            DomainErrorCode.categoryNotFound,
            'SpendingCategory "$replacementCategoryId" does not exist.',
          );
        }
      }
      if (replacementSourceId != null) {
        final source = await _db.findIncomeSourceById(replacementSourceId);
        if (source == null) {
          throw DomainException(
            DomainErrorCode.incomeSourceNotFound,
            'IncomeSource "$replacementSourceId" does not exist.',
          );
        }
      }

      switch (targetType) {
        case LedgerEventType.income:
          if (!replacement.amount.isPositive) {
            throw const DomainException(
              DomainErrorCode.nonPositiveAmount,
              'Replacement income amount must be strictly positive.',
            );
          }
          final accountId = replacement.accountId ?? targetEffects.first.accountId;
          await _requireActiveAccount(accountId);
          replacementEffects = <_PendingCashEffect>[
            _PendingCashEffect(
              id: _uuid.v4(),
              accountId: accountId,
              signedAmount: replacement.amount,
            ),
          ];
        case LedgerEventType.expense:
          if (!replacement.amount.isPositive) {
            throw const DomainException(
              DomainErrorCode.nonPositiveAmount,
              'Replacement expense amount must be strictly positive.',
            );
          }
          final accountId = replacement.accountId ?? targetEffects.first.accountId;
          await _requireActiveAccount(accountId);
          replacementEffects = <_PendingCashEffect>[
            _PendingCashEffect(
              id: _uuid.v4(),
              accountId: accountId,
              signedAmount: -replacement.amount,
            ),
          ];
        case LedgerEventType.transfer:
          if (!replacement.amount.isPositive) {
            throw const DomainException(
              DomainErrorCode.nonPositiveAmount,
              'Replacement transfer amount must be strictly positive.',
            );
          }
          final origDebit =
              targetEffects.firstWhere((e) => e.signedAmountCentavos < 0);
          final origCredit =
              targetEffects.firstWhere((e) => e.signedAmountCentavos > 0);
          final fromId = replacement.fromAccountId ?? origDebit.accountId;
          final toId = replacement.toAccountId ?? origCredit.accountId;
          if (fromId == toId) {
            throw const DomainException(
              DomainErrorCode.sameAccountTransfer,
              'Replacement transfer accounts must be distinct.',
            );
          }
          await _requireActiveAccount(fromId);
          await _requireActiveAccount(toId);
          replacementEffects = <_PendingCashEffect>[
            _PendingCashEffect(
              id: _uuid.v4(),
              accountId: fromId,
              signedAmount: -replacement.amount,
            ),
            _PendingCashEffect(
              id: _uuid.v4(),
              accountId: toId,
              signedAmount: replacement.amount,
            ),
          ];
        case LedgerEventType.reconciliationAdjustment:
          final accountId = replacement.accountId ?? targetEffects.first.accountId;
          await _requireActiveAccount(accountId);
          replacementEffects = <_PendingCashEffect>[
            _PendingCashEffect(
              id: _uuid.v4(),
              accountId: accountId,
              signedAmount: replacement.amount,
            ),
          ];
        case LedgerEventType.correctionReversal:
          throw const DomainException(
            DomainErrorCode.eventNotCorrectable,
            'Cannot replace a correctionReversal event.',
          );
      }
    }

    final correctionGroupId = command.correctionGroupId ?? _uuid.v4();
    final reversalEventId = command.reversalEventId ?? _uuid.v4();

    final resultData = <String, Object?>{
      'correctionGroupId': correctionGroupId,
      'targetEventId': target.id,
      'reversalEventId': reversalEventId,
      'replacementEventId': replacementEventId,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    // 1. Append inverse reversal event in original effective date/period (I-11, AT-11).
    await _db.into(_db.ledgerEvents).insert(
          LedgerEventsCompanion.insert(
            id: reversalEventId,
            eventType: LedgerEventType.correctionReversal.dbValue,
            effectiveLocalDate: target.effectiveLocalDate,
            timezone: target.timezone,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            categoryId: Value<String?>(target.categoryId),
            incomeSourceId: Value<String?>(target.incomeSourceId),
            correctionGroupId: Value<String?>(correctionGroupId),
            reversesEventId: Value<String?>(target.id),
            note: Value<String?>(command.note),
          ),
        );

    for (final effect in targetEffects) {
      final negated = -Money.fromCentavos(
        effect.signedAmountCentavos,
        currency: effect.currency,
      );
      await _db.into(_db.cashEffects).insert(
            CashEffectsCompanion.insert(
              id: _uuid.v4(),
              eventId: reversalEventId,
              accountId: effect.accountId,
              signedAmountCentavos: negated.centavos,
              currency: const Value<String>(kPhpCurrency),
            ),
          );
    }

    // 2. Append optional replacement event inside the same atomic transaction & group.
    if (replacementEventId != null && replacementEffects != null) {
      await _db.into(_db.ledgerEvents).insert(
            LedgerEventsCompanion.insert(
              id: replacementEventId,
              eventType: target.eventType,
              effectiveLocalDate: replacementDateIso!,
              timezone: replacementTz!,
              postedAtUtc: nowUtc,
              commandId: command.commandId,
              categoryId: Value<String?>(replacementCategoryId),
              incomeSourceId: Value<String?>(replacementSourceId),
              correctionGroupId: Value<String?>(correctionGroupId),
              note: Value<String?>(replacementNote),
            ),
          );

      for (final pending in replacementEffects) {
        await _db.into(_db.cashEffects).insert(
              CashEffectsCompanion.insert(
                id: pending.id,
                eventId: replacementEventId,
                accountId: pending.accountId,
                signedAmountCentavos: pending.signedAmount.centavos,
                currency: const Value<String>(kPhpCurrency),
              ),
            );
      }
    }

    return resultData;
  }

  Future<Map<String, Object?>> _handleReconcileBalance({
    required ReconcileBalanceCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    await _requireActiveAccount(command.accountId);

    final derivedBefore = await _db.deriveAccountBalance(command.accountId);
    final adjustment = command.observedBalance - derivedBefore;

    final eventId = command.eventId ?? _uuid.v4();
    final effectId = _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);

    final resultData = <String, Object?>{
      'eventId': eventId,
      'cashEffectId': effectId,
      'accountId': command.accountId,
      'derivedBeforeCentavos': derivedBefore.centavos,
      'observedCentavos': command.observedBalance.centavos,
      'adjustmentCentavos': adjustment.centavos,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.ledgerEvents).insert(
          LedgerEventsCompanion.insert(
            id: eventId,
            eventType: LedgerEventType.reconciliationAdjustment.dbValue,
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            note: Value<String?>(command.note),
          ),
        );

    await _db.into(_db.cashEffects).insert(
          CashEffectsCompanion.insert(
            id: effectId,
            eventId: eventId,
            accountId: command.accountId,
            signedAmountCentavos: adjustment.centavos,
            currency: const Value<String>(kPhpCurrency),
          ),
        );

    return resultData;
  }
}

class _PendingCashEffect {
  const _PendingCashEffect({
    required this.id,
    required this.accountId,
    required this.signedAmount,
  });

  final String id;
  final String accountId;
  final Money signedAmount;
}
