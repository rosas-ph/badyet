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
      case OpenAccountWithInitialIncomeCommand():
        if (command.name.trim().isEmpty) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'Account name cannot be empty.',
          );
        }
        _assertPhp(command.initialIncomeAmount);
        if (!command.initialIncomeAmount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Initial income amount must be strictly positive.',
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
      case RecognizeOpeningDebtCommand():
        if (command.name.trim().isEmpty) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'Liability name cannot be empty.',
          );
        }
        _assertPhp(command.openingPrincipal);
        if (!command.openingPrincipal.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Opening debt principal must be strictly positive.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case BorrowMoneyCommand():
        _assertPhp(command.principal);
        if (!command.principal.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Borrowed principal must be strictly positive.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case RepayDebtCommand():
        _assertPhp(command.totalCashPaid);
        _assertPhp(command.principalAmount);
        _assertPhp(command.interestAmount);
        _assertPhp(command.feesAmount);
        if (!command.totalCashPaid.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Total cash paid must be strictly positive.',
          );
        }
        if (command.principalAmount.isNegative ||
            command.interestAmount.isNegative ||
            command.feesAmount.isNegative) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'Principal, interest, and fees cannot be negative.',
          );
        }
        final splitSum =
            command.principalAmount + command.interestAmount + command.feesAmount;
        if (splitSum != command.totalCashPaid) {
          throw DomainException(
            DomainErrorCode.repaymentSplitMismatch,
            'Repayment cash (${command.totalCashPaid.formatPhp()}) must equal '
            'principal + interest + fees (${splitSum.formatPhp()}).',
          );
        }
        IanaTimezone.validate(command.timezone);
      case CreateObligationCommand():
        if (command.name.trim().isEmpty) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'Obligation name cannot be empty.',
          );
        }
        _assertPhp(command.amount);
        if (!command.amount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Obligation amount must be strictly positive.',
          );
        }
        if (command.materializeCount < 1) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'materializeCount must be at least 1.',
          );
        }
        if (command.occurrenceIds != null &&
            command.occurrenceIds!.length < command.materializeCount) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'occurrenceIds length must be at least materializeCount.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case UpdateObligationScheduleCommand():
        if (command.newAmount != null) {
          _assertPhp(command.newAmount!);
          if (!command.newAmount!.isPositive) {
            throw const DomainException(
              DomainErrorCode.nonPositiveAmount,
              'Updated obligation amount must be strictly positive.',
            );
          }
        }
        if (command.materializeCount < 0) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'materializeCount cannot be negative.',
          );
        }
      case ReserveForObligationCommand():
        _assertPhp(command.amount);
        if (!command.amount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Reservation amount must be strictly positive.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case ReleaseObligationReservationCommand():
        _assertPhp(command.amount);
        if (!command.amount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Release amount must be strictly positive.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case PayObligationCommand():
        _assertPhp(command.paidAmount);
        if (!command.paidAmount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Paid amount must be strictly positive.',
          );
        }
        final applied = command.appliedAmount ?? command.paidAmount;
        _assertPhp(applied);
        if (!applied.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Applied amount must be strictly positive.',
          );
        }
        if (applied > command.paidAmount) {
          throw DomainException(
            DomainErrorCode.overApplication,
            'Applied amount (${applied.formatPhp()}) cannot exceed paid amount (${command.paidAmount.formatPhp()}).',
          );
        }
        IanaTimezone.validate(command.timezone);
      case ConfigureFinancialRhythmCommand():
        if (command.name.trim().isEmpty) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'Financial rhythm name cannot be empty.',
          );
        }
        if (command.schedule.frequency == RecurrenceFrequency.oneTime) {
          throw const DomainException(
            DomainErrorCode.invalidSchedule,
            'Financial rhythm schedule must be recurring (weekly, fortnightly, monthly, or twice_monthly).',
          );
        }
        IanaTimezone.validate(command.timezone);
      case CreateFundCommand():
        if (command.name.trim().isEmpty) {
          throw const DomainException(
            DomainErrorCode.invalidInput,
            'Savings fund name cannot be empty.',
          );
        }
      case SetTargetCommand():
        _assertPhp(command.targetAmount);
        if (!command.targetAmount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Savings target amount must be strictly positive.',
          );
        }
      case AllocateFundingCommand():
        _assertPhp(command.amount);
        if (!command.amount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Allocation amount must be strictly positive.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case ReleaseFundingCommand():
        _assertPhp(command.amount);
        if (!command.amount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Release amount must be strictly positive.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case MoveFundingBetweenFundsCommand():
        if (command.fromFundId == command.toFundId) {
          throw const DomainException(
            DomainErrorCode.sameFundMove,
            'Source and destination funds must be distinct.',
          );
        }
        _assertPhp(command.amount);
        if (!command.amount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Funding move amount must be strictly positive.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case ReassignFundingAccountCommand():
        if (command.fromAccountId == command.toAccountId) {
          throw const DomainException(
            DomainErrorCode.sameAccountReassign,
            'Source and destination accounts must be distinct.',
          );
        }
        _assertPhp(command.amount);
        if (!command.amount.isPositive) {
          throw const DomainException(
            DomainErrorCode.nonPositiveAmount,
            'Reassignment amount must be strictly positive.',
          );
        }
        IanaTimezone.validate(command.timezone);
      case ChangeAccountEligibilityCommand():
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
      case OpenAccountWithInitialIncomeCommand():
        return _handleOpenAccountWithInitialIncome(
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
      case RecognizeOpeningDebtCommand():
        return _handleRecognizeOpeningDebt(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case BorrowMoneyCommand():
        return _handleBorrowMoney(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case RepayDebtCommand():
        return _handleRepayDebt(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case CreateObligationCommand():
        return _handleCreateObligation(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case UpdateObligationScheduleCommand():
        return _handleUpdateObligationSchedule(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case ReserveForObligationCommand():
        return _handleReserveForObligation(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case ReleaseObligationReservationCommand():
        return _handleReleaseObligationReservation(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case PayObligationCommand():
        return _handlePayObligation(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case ConfigureFinancialRhythmCommand():
        return _handleConfigureFinancialRhythm(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case CreateFundCommand():
        return _handleCreateFund(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case SetTargetCommand():
        return _handleSetTarget(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case AllocateFundingCommand():
        return _handleAllocateFunding(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case ReleaseFundingCommand():
        return _handleReleaseFunding(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case MoveFundingBetweenFundsCommand():
        return _handleMoveFundingBetweenFunds(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case ReassignFundingAccountCommand():
        return _handleReassignFundingAccount(
          command: command,
          fingerprint: fingerprint,
          committedRevision: committedRevision,
          nowUtc: nowUtc,
        );
      case ChangeAccountEligibilityCommand():
        return _handleChangeAccountEligibility(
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

  Future<Map<String, Object?>> _handleOpenAccountWithInitialIncome({
    required OpenAccountWithInitialIncomeCommand command,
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

    if (command.incomeSourceId != null) {
      final source = await _db.findIncomeSourceById(command.incomeSourceId!);
      if (source == null) {
        throw DomainException(
          DomainErrorCode.incomeSourceNotFound,
          'IncomeSource "${command.incomeSourceId}" does not exist.',
        );
      }
    }

    final checkpointId = _uuid.v4();
    final eventId = command.eventId ?? _uuid.v4();
    final effectId = _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);
    final resultData = <String, Object?>{
      'accountId': accountId,
      'checkpointId': checkpointId,
      'openingBalanceCentavos': 0,
      'eventId': eventId,
      'cashEffectId': effectId,
      'initialIncomeCentavos': command.initialIncomeAmount.centavos,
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
            amountCentavos: 0,
            currency: const Value<String>(kPhpCurrency),
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            commandId: command.commandId,
            createdAtUtc: nowUtc,
          ),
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
            accountId: accountId,
            signedAmountCentavos: command.initialIncomeAmount.centavos,
            currency: const Value<String>(kPhpCurrency),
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

    // OD-02 & I-09: ordinary outflows cannot create overdraft or consume protected claims.
    await _assertOutflowPreservesBacking(
      accountId: command.accountId,
      outflow: command.amount,
    );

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

    // OD-02 & I-09: ordinary transfers cannot create overdraft or consume protected claims.
    await _assertOutflowPreservesBacking(
      accountId: command.fromAccountId,
      outflow: command.amount,
    );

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
    final targetDebtEffects = await _db.findDebtEffectsForEvent(target.id);
    final targetApplications =
        await _db.findPaymentApplicationsForEvent(target.id);
    if (targetEffects.isEmpty &&
        targetDebtEffects.isEmpty &&
        targetApplications.isEmpty) {
      throw DomainException(
        DomainErrorCode.eventNotCorrectable,
        'Target event "${target.id}" has no financial effects to reverse.',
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
        case LedgerEventType.debtOpening:
        case LedgerEventType.debtBorrowing:
        case LedgerEventType.debtRepayment:
        case LedgerEventType.obligationPayment:
          throw DomainException(
            DomainErrorCode.eventNotCorrectable,
            'Inline replacement is not supported for ${targetType.dbValue}; '
            'reverse the event and submit a fresh typed command.',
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

    // Reverse linked DebtEffects atomically (I-07, I-11).
    for (final debtEffect in targetDebtEffects) {
      final negPrincipal = -Money.fromCentavos(
        debtEffect.signedPrincipalCentavos,
        currency: debtEffect.currency,
      );
      final negInterest = -Money.fromCentavos(
        debtEffect.interestCentavos,
        currency: debtEffect.currency,
      );
      final negFees = -Money.fromCentavos(
        debtEffect.feesCentavos,
        currency: debtEffect.currency,
      );
      await _db.into(_db.debtEffects).insert(
            DebtEffectsCompanion.insert(
              id: _uuid.v4(),
              eventId: reversalEventId,
              liabilityId: debtEffect.liabilityId,
              signedPrincipalCentavos: negPrincipal.centavos,
              interestCentavos: Value<int>(negInterest.centavos),
              feesCentavos: Value<int>(negFees.centavos),
              currency: const Value<String>(kPhpCurrency),
            ),
          );
    }

    // Reverse linked PaymentApplications atomically (OD-04, Q-02).
    // IMPORTANT: Never automatically restore released reservations (OD-04).
    for (final application in targetApplications) {
      final negApplied = -Money.fromCentavos(
        application.signedAmountCentavos,
        currency: application.currency,
      );
      await _db.into(_db.paymentApplications).insert(
            PaymentApplicationsCompanion.insert(
              id: _uuid.v4(),
              eventId: reversalEventId,
              occurrenceId: application.occurrenceId,
              signedAmountCentavos: negApplied.centavos,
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

  // ===========================================================================
  // Slice 2 Command Handlers: Debt, Obligations, Reservations & Rhythm
  // ===========================================================================

  Future<Liability> _requireActiveLiability(String liabilityId) async {
    final liability = await _db.findLiabilityById(liabilityId);
    if (liability == null) {
      throw DomainException(
        DomainErrorCode.liabilityNotFound,
        'Liability "$liabilityId" does not exist.',
      );
    }
    if (liability.archivedAtUtc != null) {
      throw DomainException(
        DomainErrorCode.liabilityArchived,
        'Liability "$liabilityId" is archived.',
      );
    }
    return liability;
  }

  Future<Map<String, Object?>> _handleRecognizeOpeningDebt({
    required RecognizeOpeningDebtCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    final liabilityId = command.liabilityId ?? _uuid.v4();
    final existing = await _db.findLiabilityById(liabilityId);
    if (existing != null) {
      throw DomainException(
        DomainErrorCode.liabilityAlreadyExists,
        'Liability "$liabilityId" already exists.',
      );
    }

    final eventId = command.eventId ?? _uuid.v4();
    final debtEffectId = _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);

    final resultData = <String, Object?>{
      'liabilityId': liabilityId,
      'eventId': eventId,
      'debtEffectId': debtEffectId,
      'openingPrincipalCentavos': command.openingPrincipal.centavos,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.liabilities).insert(
          LiabilitiesCompanion.insert(
            id: liabilityId,
            name: command.name.trim(),
            lenderName: Value<String?>(command.lenderName?.trim()),
            createdAtUtc: nowUtc,
          ),
        );

    await _db.into(_db.ledgerEvents).insert(
          LedgerEventsCompanion.insert(
            id: eventId,
            eventType: LedgerEventType.debtOpening.dbValue,
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            note: Value<String?>(command.note),
          ),
        );

    await _db.into(_db.debtEffects).insert(
          DebtEffectsCompanion.insert(
            id: debtEffectId,
            eventId: eventId,
            liabilityId: liabilityId,
            signedPrincipalCentavos: command.openingPrincipal.centavos,
            currency: const Value<String>(kPhpCurrency),
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleBorrowMoney({
    required BorrowMoneyCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    final liabilityId = command.liabilityId ?? _uuid.v4();
    final existingLiability = await _db.findLiabilityById(liabilityId);
    final createNewLiability = existingLiability == null;

    if (createNewLiability) {
      if (command.name == null || command.name!.trim().isEmpty) {
        throw const DomainException(
          DomainErrorCode.invalidInput,
          'Liability name is required when creating a new liability via BorrowMoney.',
        );
      }
    } else if (existingLiability.archivedAtUtc != null) {
      throw DomainException(
        DomainErrorCode.liabilityArchived,
        'Liability "$liabilityId" is archived.',
      );
    }

    if (command.disburseToAccountId != null) {
      await _requireActiveAccount(command.disburseToAccountId!);
    }

    final eventId = command.eventId ?? _uuid.v4();
    final debtEffectId = _uuid.v4();
    final cashEffectId = command.disburseToAccountId != null ? _uuid.v4() : null;
    final tz = IanaTimezone.validate(command.timezone);

    final resultData = <String, Object?>{
      'liabilityId': liabilityId,
      'eventId': eventId,
      'debtEffectId': debtEffectId,
      'cashEffectId': cashEffectId,
      'principalCentavos': command.principal.centavos,
      'disbursedAccountId': command.disburseToAccountId,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    if (createNewLiability) {
      await _db.into(_db.liabilities).insert(
            LiabilitiesCompanion.insert(
              id: liabilityId,
              name: command.name!.trim(),
              lenderName: Value<String?>(command.lenderName?.trim()),
              createdAtUtc: nowUtc,
            ),
          );
    }

    await _db.into(_db.ledgerEvents).insert(
          LedgerEventsCompanion.insert(
            id: eventId,
            eventType: LedgerEventType.debtBorrowing.dbValue,
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            note: Value<String?>(command.note),
          ),
        );

    await _db.into(_db.debtEffects).insert(
          DebtEffectsCompanion.insert(
            id: debtEffectId,
            eventId: eventId,
            liabilityId: liabilityId,
            signedPrincipalCentavos: command.principal.centavos,
            currency: const Value<String>(kPhpCurrency),
          ),
        );

    if (command.disburseToAccountId != null && cashEffectId != null) {
      await _db.into(_db.cashEffects).insert(
            CashEffectsCompanion.insert(
              id: cashEffectId,
              eventId: eventId,
              accountId: command.disburseToAccountId!,
              signedAmountCentavos: command.principal.centavos,
              currency: const Value<String>(kPhpCurrency),
            ),
          );
    }

    return resultData;
  }

  Future<Map<String, Object?>> _handleRepayDebt({
    required RepayDebtCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    await _requireActiveLiability(command.liabilityId);
    await _requireActiveAccount(command.accountId);

    // OD-02 & I-09: debt repayment cannot create overdraft or consume protected claims.
    await _assertOutflowPreservesBacking(
      accountId: command.accountId,
      outflow: command.totalCashPaid,
    );

    final outstanding =
        await _db.deriveLiabilityOutstandingPrincipal(command.liabilityId);
    if (command.principalAmount > outstanding) {
      throw DomainException(
        DomainErrorCode.overRepayment,
        'Principal repayment (${command.principalAmount.formatPhp()}) exceeds '
        'outstanding debt principal (${outstanding.formatPhp()}).',
      );
    }

    final eventId = command.eventId ?? _uuid.v4();
    final cashEffectId = _uuid.v4();
    final debtEffectId = _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);

    final resultData = <String, Object?>{
      'eventId': eventId,
      'cashEffectId': cashEffectId,
      'debtEffectId': debtEffectId,
      'liabilityId': command.liabilityId,
      'accountId': command.accountId,
      'totalCashPaidCentavos': command.totalCashPaid.centavos,
      'principalCentavos': command.principalAmount.centavos,
      'interestCentavos': command.interestAmount.centavos,
      'feesCentavos': command.feesAmount.centavos,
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
            eventType: LedgerEventType.debtRepayment.dbValue,
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            note: Value<String?>(command.note),
          ),
        );

    await _db.into(_db.cashEffects).insert(
          CashEffectsCompanion.insert(
            id: cashEffectId,
            eventId: eventId,
            accountId: command.accountId,
            signedAmountCentavos: (-command.totalCashPaid).centavos,
            currency: const Value<String>(kPhpCurrency),
          ),
        );

    await _db.into(_db.debtEffects).insert(
          DebtEffectsCompanion.insert(
            id: debtEffectId,
            eventId: eventId,
            liabilityId: command.liabilityId,
            signedPrincipalCentavos: (-command.principalAmount).centavos,
            interestCentavos: Value<int>(command.interestAmount.centavos),
            feesCentavos: Value<int>(command.feesAmount.centavos),
            currency: const Value<String>(kPhpCurrency),
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleCreateObligation({
    required CreateObligationCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    final templateId = command.templateId ?? _uuid.v4();
    final existing = await _db.findObligationTemplateById(templateId);
    if (existing != null) {
      throw DomainException(
        DomainErrorCode.obligationAlreadyExists,
        'ObligationTemplate "$templateId" already exists.',
      );
    }

    if (command.liabilityId != null) {
      await _requireActiveLiability(command.liabilityId!);
    }
    if (command.categoryId != null) {
      final category = await _db.findSpendingCategoryById(command.categoryId!);
      if (category == null) {
        throw DomainException(
          DomainErrorCode.categoryNotFound,
          'SpendingCategory "${command.categoryId}" does not exist.',
        );
      }
    }

    final tz = IanaTimezone.validate(command.timezone);
    final dueDates = command.schedule.generateOccurrences(
      fromDate: command.schedule.anchorDate,
      count: command.materializeCount,
    );

    final materialized = <Map<String, Object?>>[];
    for (var i = 0; i < dueDates.length; i++) {
      final dueDate = dueDates[i];
      final occId = command.occurrenceIds != null
          ? command.occurrenceIds![i]
          : _uuid.v4();
      materialized.add(<String, Object?>{
        'occurrenceId': occId,
        'occurrenceKey': dueDate.toIsoString(),
        'dueLocalDate': dueDate.toIsoString(),
        'scheduleRevision': 1,
      });
    }

    final resultData = <String, Object?>{
      'templateId': templateId,
      'scheduleRevision': 1,
      'occurrences': materialized,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.obligationTemplates).insert(
          ObligationTemplatesCompanion.insert(
            id: templateId,
            name: command.name.trim(),
            kind: Value<String>(command.kind.dbValue),
            amountCentavos: command.amount.centavos,
            currency: const Value<String>(kPhpCurrency),
            frequency: command.schedule.frequency.dbValue,
            anchorLocalDate: command.schedule.anchorDate.toIsoString(),
            nominalDay1: Value<int?>(command.schedule.nominalDay1),
            nominalDay2: Value<int?>(command.schedule.nominalDay2),
            scheduleRevision: const Value<int>(1),
            timezone: tz,
            liabilityId: Value<String?>(command.liabilityId),
            categoryId: Value<String?>(command.categoryId),
            createdAtUtc: nowUtc,
          ),
        );

    for (final occ in materialized) {
      await _db.into(_db.obligationOccurrences).insert(
            ObligationOccurrencesCompanion.insert(
              id: occ['occurrenceId']! as String,
              templateId: templateId,
              occurrenceKey: occ['occurrenceKey']! as String,
              scheduleRevision: 1,
              dueLocalDate: occ['dueLocalDate']! as String,
              dueAmountCentavos: command.amount.centavos,
              currency: const Value<String>(kPhpCurrency),
              createdAtUtc: nowUtc,
            ),
          );
    }

    return resultData;
  }

  Future<Map<String, Object?>> _handleUpdateObligationSchedule({
    required UpdateObligationScheduleCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    final existing = await _db.findObligationTemplateById(command.templateId);
    if (existing == null) {
      throw DomainException(
        DomainErrorCode.obligationNotFound,
        'ObligationTemplate "${command.templateId}" does not exist.',
      );
    }

    final nextRevision = existing.scheduleRevision + 1;
    final updatedAmountCentavos =
        command.newAmount?.centavos ?? existing.amountCentavos;
    final updatedSchedule = command.newSchedule ??
        RecurrenceSchedule(
          frequency: RecurrenceFrequency.fromDbValue(existing.frequency),
          anchorDate: LocalDate.parse(existing.anchorLocalDate),
          nominalDay1: existing.nominalDay1,
          nominalDay2: existing.nominalDay2,
        );

    final newlyMaterialized = <Map<String, Object?>>[];
    if (command.materializeCount > 0) {
      final dates = updatedSchedule.generateOccurrences(
        fromDate: command.materializeFrom ?? updatedSchedule.anchorDate,
        count: command.materializeCount,
      );
      for (final dueDate in dates) {
        final key = dueDate.toIsoString();
        final existingOcc =
            await _db.findObligationOccurrenceByKey(existing.id, key);
        if (existingOcc != null) {
          // Preserve already-materialized occurrence ID and old scheduleRevision (Q-01).
          continue;
        }
        newlyMaterialized.add(<String, Object?>{
          'occurrenceId': _uuid.v4(),
          'occurrenceKey': key,
          'dueLocalDate': key,
          'scheduleRevision': nextRevision,
        });
      }
    }

    final resultData = <String, Object?>{
      'templateId': existing.id,
      'scheduleRevision': nextRevision,
      'newOccurrences': newlyMaterialized,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await (_db.update(_db.obligationTemplates)
          ..where((t) => t.id.equals(existing.id)))
        .write(
      ObligationTemplatesCompanion(
        amountCentavos: Value<int>(updatedAmountCentavos),
        frequency: Value<String>(updatedSchedule.frequency.dbValue),
        anchorLocalDate: Value<String>(updatedSchedule.anchorDate.toIsoString()),
        nominalDay1: Value<int?>(updatedSchedule.nominalDay1),
        nominalDay2: Value<int?>(updatedSchedule.nominalDay2),
        scheduleRevision: Value<int>(nextRevision),
      ),
    );

    for (final occ in newlyMaterialized) {
      await _db.into(_db.obligationOccurrences).insert(
            ObligationOccurrencesCompanion.insert(
              id: occ['occurrenceId']! as String,
              templateId: existing.id,
              occurrenceKey: occ['occurrenceKey']! as String,
              scheduleRevision: nextRevision,
              dueLocalDate: occ['dueLocalDate']! as String,
              dueAmountCentavos: updatedAmountCentavos,
              currency: const Value<String>(kPhpCurrency),
              createdAtUtc: nowUtc,
            ),
          );
    }

    return resultData;
  }

  Future<Map<String, Object?>> _handleReserveForObligation({
    required ReserveForObligationCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    final account = await _requireActiveAccount(command.accountId);
    if (!account.isEligible) {
      throw DomainException(
        DomainErrorCode.accountNotEligible,
        'Account "${command.accountId}" is restricted and cannot accept new obligation reservations.',
      );
    }
    final settlement = await _db.deriveOccurrenceSettlement(command.occurrenceId);

    final currentOccReserved =
        await _db.deriveTotalActiveReservationsForOccurrence(command.occurrenceId);
    if (currentOccReserved + command.amount > settlement.unpaid) {
      throw DomainException(
        DomainErrorCode.overApplication,
        'Total reservation (${(currentOccReserved + command.amount).formatPhp()}) '
        'exceeds unpaid occurrence amount (${settlement.unpaid.formatPhp()}).',
      );
    }

    final unassignedCash =
        await _db.deriveAccountUnassignedCash(command.accountId);
    if (unassignedCash < command.amount) {
      throw DomainException(
        DomainErrorCode.insufficientUnassignedCash,
        'Insufficient unassigned cash on account "${command.accountId}": '
        'available ${unassignedCash.formatPhp()}, requested ${command.amount.formatPhp()}.',
      );
    }

    final movementId = command.movementId ?? _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);

    final resultData = <String, Object?>{
      'movementId': movementId,
      'occurrenceId': command.occurrenceId,
      'accountId': command.accountId,
      'reservedCentavos': command.amount.centavos,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.reservationMovements).insert(
          ReservationMovementsCompanion.insert(
            id: movementId,
            occurrenceId: command.occurrenceId,
            accountId: command.accountId,
            signedAmountCentavos: command.amount.centavos,
            currency: const Value<String>(kPhpCurrency),
            commandId: command.commandId,
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            note: Value<String?>(command.note),
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleReleaseObligationReservation({
    required ReleaseObligationReservationCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    await _requireActiveAccount(command.accountId);
    final active = await _db.deriveActiveReservation(
      occurrenceId: command.occurrenceId,
      accountId: command.accountId,
    );
    if (active < command.amount) {
      throw DomainException(
        DomainErrorCode.insufficientReservation,
        'Cannot release ${command.amount.formatPhp()} from account "${command.accountId}" '
        'for occurrence "${command.occurrenceId}": active reservation is ${active.formatPhp()}.',
      );
    }

    final movementId = command.movementId ?? _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);

    final resultData = <String, Object?>{
      'movementId': movementId,
      'occurrenceId': command.occurrenceId,
      'accountId': command.accountId,
      'releasedCentavos': command.amount.centavos,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.reservationMovements).insert(
          ReservationMovementsCompanion.insert(
            id: movementId,
            occurrenceId: command.occurrenceId,
            accountId: command.accountId,
            signedAmountCentavos: (-command.amount).centavos,
            currency: const Value<String>(kPhpCurrency),
            commandId: command.commandId,
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            note: Value<String?>(command.note),
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handlePayObligation({
    required PayObligationCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    await _requireActiveAccount(command.accountId);
    final occ = await _db.findObligationOccurrenceById(command.occurrenceId);
    if (occ == null) {
      throw DomainException(
        DomainErrorCode.occurrenceNotFound,
        'ObligationOccurrence "${command.occurrenceId}" does not exist.',
      );
    }
    final template = await _db.findObligationTemplateById(occ.templateId);

    final applied = command.appliedAmount ?? command.paidAmount;
    final settlement = await _db.deriveOccurrenceSettlement(command.occurrenceId);
    if (applied > settlement.unpaid) {
      throw DomainException(
        DomainErrorCode.overApplication,
        'Applied payment (${applied.formatPhp()}) exceeds unpaid occurrence '
        'amount (${settlement.unpaid.formatPhp()}).',
      );
    }

    // Release reservation ONLY on the paying account (up to min(applied, activeOnPayingAccount)).
    // Never implicitly transfer or release reservation held on another account (§7).
    final activeReserveOnPayingAccount = await _db.deriveActiveReservation(
      occurrenceId: command.occurrenceId,
      accountId: command.accountId,
    );
    final Money releaseAmount;
    if (activeReserveOnPayingAccount.isPositive) {
      releaseAmount = applied <= activeReserveOnPayingAccount
          ? applied
          : activeReserveOnPayingAccount;
    } else {
      releaseAmount = Money.zero;
    }

    // OD-02 & I-09: net outflow after releasing this occurrence's reservation on the
    // paying account must not create overdraft or consume other protected claims.
    await _assertOutflowPreservesBacking(
      accountId: command.accountId,
      outflow: command.paidAmount,
      reservationReleasedOnSameAccount: releaseAmount,
    );

    final eventId = command.eventId ?? _uuid.v4();
    final cashEffectId = _uuid.v4();
    final applicationId = _uuid.v4();
    final releaseMovementId = releaseAmount.isPositive ? _uuid.v4() : null;
    final tz = IanaTimezone.validate(command.timezone);
    final unpaidAfter = settlement.unpaid - applied;

    final resultData = <String, Object?>{
      'eventId': eventId,
      'cashEffectId': cashEffectId,
      'applicationId': applicationId,
      'releaseMovementId': releaseMovementId,
      'occurrenceId': command.occurrenceId,
      'accountId': command.accountId,
      'paidCentavos': command.paidAmount.centavos,
      'appliedCentavos': applied.centavos,
      'releasedReservationCentavos': releaseAmount.centavos,
      'unpaidAfterCentavos': unpaidAfter.centavos,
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
            eventType: LedgerEventType.obligationPayment.dbValue,
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            categoryId: Value<String?>(template?.categoryId),
            note: Value<String?>(command.note),
          ),
        );

    await _db.into(_db.cashEffects).insert(
          CashEffectsCompanion.insert(
            id: cashEffectId,
            eventId: eventId,
            accountId: command.accountId,
            signedAmountCentavos: (-command.paidAmount).centavos,
            currency: const Value<String>(kPhpCurrency),
          ),
        );

    await _db.into(_db.paymentApplications).insert(
          PaymentApplicationsCompanion.insert(
            id: applicationId,
            eventId: eventId,
            occurrenceId: command.occurrenceId,
            signedAmountCentavos: applied.centavos,
            currency: const Value<String>(kPhpCurrency),
          ),
        );

    if (releaseAmount.isPositive && releaseMovementId != null) {
      await _db.into(_db.reservationMovements).insert(
            ReservationMovementsCompanion.insert(
              id: releaseMovementId,
              occurrenceId: command.occurrenceId,
              accountId: command.accountId,
              signedAmountCentavos: (-releaseAmount).centavos,
              currency: const Value<String>(kPhpCurrency),
              eventId: Value<String?>(eventId),
              commandId: command.commandId,
              effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
              timezone: tz,
              postedAtUtc: nowUtc,
              note: Value<String?>(command.note),
            ),
          );
    }

    return resultData;
  }

  Future<Map<String, Object?>> _handleConfigureFinancialRhythm({
    required ConfigureFinancialRhythmCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    final rhythmId = command.rhythmId ?? _uuid.v4();
    final existing = await _db.findFinancialRhythmById(rhythmId);
    final nextRevision = existing == null ? 1 : existing.scheduleRevision + 1;
    final tz = IanaTimezone.validate(command.timezone);

    final resultData = <String, Object?>{
      'rhythmId': rhythmId,
      'scheduleRevision': nextRevision,
      'frequency': command.schedule.frequency.dbValue,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    if (existing == null) {
      await _db.into(_db.financialRhythms).insert(
            FinancialRhythmsCompanion.insert(
              id: rhythmId,
              name: command.name.trim(),
              scheduleRevision: const Value<int>(1),
              frequency: command.schedule.frequency.dbValue,
              anchorLocalDate: command.schedule.anchorDate.toIsoString(),
              nominalDay1: Value<int?>(command.schedule.nominalDay1),
              nominalDay2: Value<int?>(command.schedule.nominalDay2),
              timezone: tz,
              createdAtUtc: nowUtc,
            ),
          );
    } else {
      await (_db.update(_db.financialRhythms)
            ..where((t) => t.id.equals(rhythmId)))
          .write(
        FinancialRhythmsCompanion(
          name: Value<String>(command.name.trim()),
          scheduleRevision: Value<int>(nextRevision),
          frequency: Value<String>(command.schedule.frequency.dbValue),
          anchorLocalDate:
              Value<String>(command.schedule.anchorDate.toIsoString()),
          nominalDay1: Value<int?>(command.schedule.nominalDay1),
          nominalDay2: Value<int?>(command.schedule.nominalDay2),
          timezone: Value<String>(tz),
        ),
      );
    }

    return resultData;
  }

  // ===========================================================================
  // Slice 3 Protection Backing Guard & Command Handlers
  // ===========================================================================

  /// Enforces OD-02 (no ordinary overdraft) and I-09 / D6 (no silent consumption
  /// of protected fund allocations or obligation reservations).
  Future<void> _assertOutflowPreservesBacking({
    required String accountId,
    required Money outflow,
    Money reservationReleasedOnSameAccount = Money.zero,
  }) async {
    final currentBalance = await _db.deriveAccountBalance(accountId);
    if (currentBalance < outflow) {
      throw DomainException(
        DomainErrorCode.insufficientFunds,
        'Insufficient funds in account "$accountId": '
        'available ${currentBalance.formatPhp()}, required ${outflow.formatPhp()}.',
        details: <String, Object?>{
          'accountId': accountId,
          'availableCentavos': currentBalance.centavos,
          'requiredCentavos': outflow.centavos,
        },
      );
    }

    final totalClaimsBefore =
        await _db.deriveTotalActiveClaimsOnAccount(accountId);
    final remainingClaimsAfter =
        totalClaimsBefore - reservationReleasedOnSameAccount;
    final balanceAfter = currentBalance - outflow;

    if (remainingClaimsAfter.isPositive && balanceAfter < remainingClaimsAfter) {
      final shortfall = remainingClaimsAfter - balanceAfter;
      throw DomainException(
        DomainErrorCode.claimBackingViolation,
        'Outflow of ${outflow.formatPhp()} from account "$accountId" would '
        'violate protected claims by ${shortfall.formatPhp()}. Release or '
        'reassign funding explicitly first (D6, I-09).',
        details: <String, Object?>{
          'accountId': accountId,
          'outflowCentavos': outflow.centavos,
          'balanceAfterCentavos': balanceAfter.centavos,
          'remainingClaimsCentavos': remainingClaimsAfter.centavos,
          'shortfallCentavos': shortfall.centavos,
        },
      );
    }
  }

  Future<SavingsFund> _requireActiveFund(String fundId) async {
    final fund = await _db.findSavingsFundById(fundId);
    if (fund == null) {
      throw DomainException(
        DomainErrorCode.fundNotFound,
        'SavingsFund "$fundId" does not exist.',
      );
    }
    if (fund.archivedAtUtc != null) {
      throw DomainException(
        DomainErrorCode.fundArchived,
        'SavingsFund "$fundId" is archived.',
      );
    }
    return fund;
  }

  Future<Map<String, Object?>> _handleCreateFund({
    required CreateFundCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    final fundId = command.fundId ?? _uuid.v4();
    final existing = await _db.findSavingsFundById(fundId);
    if (existing != null) {
      throw DomainException(
        DomainErrorCode.fundAlreadyExists,
        'SavingsFund "$fundId" already exists.',
      );
    }

    final resultData = <String, Object?>{
      'fundId': fundId,
      'name': command.name.trim(),
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.savingsFunds).insert(
          SavingsFundsCompanion.insert(
            id: fundId,
            name: command.name.trim(),
            createdAtUtc: nowUtc,
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleSetTarget({
    required SetTargetCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    await _requireActiveFund(command.fundId);

    final targetId = command.targetId ?? _uuid.v4();
    final resultData = <String, Object?>{
      'targetId': targetId,
      'fundId': command.fundId,
      'targetAmountCentavos': command.targetAmount.centavos,
      'targetLocalDate': command.targetLocalDate?.toIsoString(),
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.savingsTargets).insert(
          SavingsTargetsCompanion.insert(
            id: targetId,
            fundId: command.fundId,
            targetAmountCentavos: command.targetAmount.centavos,
            currency: const Value<String>(kPhpCurrency),
            targetLocalDate:
                Value<String?>(command.targetLocalDate?.toIsoString()),
            effectiveAtUtc: nowUtc,
            commandId: command.commandId,
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleAllocateFunding({
    required AllocateFundingCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    await _requireActiveFund(command.fundId);
    final account = await _requireActiveAccount(command.accountId);
    if (!account.isEligible) {
      throw DomainException(
        DomainErrorCode.accountNotEligible,
        'Account "${command.accountId}" is restricted and cannot accept new fund allocations.',
      );
    }

    final unassigned = await _db.deriveAccountUnassignedCash(command.accountId);
    if (unassigned < command.amount) {
      throw DomainException(
        DomainErrorCode.insufficientUnassignedCash,
        'Insufficient unassigned cash on account "${command.accountId}": '
        'available ${unassigned.formatPhp()}, requested ${command.amount.formatPhp()}.',
        details: <String, Object?>{
          'accountId': command.accountId,
          'unassignedCentavos': unassigned.centavos,
          'requestedCentavos': command.amount.centavos,
        },
      );
    }

    final movementId = command.movementId ?? _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);
    final resultData = <String, Object?>{
      'movementId': movementId,
      'fundId': command.fundId,
      'accountId': command.accountId,
      'allocatedCentavos': command.amount.centavos,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.fundingMovements).insert(
          FundingMovementsCompanion.insert(
            id: movementId,
            movementType: FundingMovementType.allocate.dbValue,
            fundId: command.fundId,
            accountId: command.accountId,
            signedAmountCentavos: command.amount.centavos,
            currency: const Value<String>(kPhpCurrency),
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            note: Value<String?>(command.note),
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleReleaseFunding({
    required ReleaseFundingCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    await _requireActiveFund(command.fundId);
    // Explicitly allowed on restricted or underbacked accounts to resolve diagnostics (OD-06).
    await _requireActiveAccount(command.accountId);

    final active = await _db.deriveFundAllocationOnAccount(
      fundId: command.fundId,
      accountId: command.accountId,
    );
    if (active < command.amount) {
      throw DomainException(
        DomainErrorCode.insufficientFundAllocation,
        'Cannot release ${command.amount.formatPhp()} from fund "${command.fundId}" '
        'on account "${command.accountId}": active allocation is ${active.formatPhp()}.',
      );
    }

    final movementId = command.movementId ?? _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);
    final resultData = <String, Object?>{
      'movementId': movementId,
      'fundId': command.fundId,
      'accountId': command.accountId,
      'releasedCentavos': command.amount.centavos,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await _db.into(_db.fundingMovements).insert(
          FundingMovementsCompanion.insert(
            id: movementId,
            movementType: FundingMovementType.release.dbValue,
            fundId: command.fundId,
            accountId: command.accountId,
            signedAmountCentavos: (-command.amount).centavos,
            currency: const Value<String>(kPhpCurrency),
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            note: Value<String?>(command.note),
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleMoveFundingBetweenFunds({
    required MoveFundingBetweenFundsCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    await _requireActiveFund(command.fromFundId);
    await _requireActiveFund(command.toFundId);
    await _requireActiveAccount(command.accountId);

    final activeFrom = await _db.deriveFundAllocationOnAccount(
      fundId: command.fromFundId,
      accountId: command.accountId,
    );
    if (activeFrom < command.amount) {
      throw DomainException(
        DomainErrorCode.insufficientFundAllocation,
        'Cannot move ${command.amount.formatPhp()} from fund "${command.fromFundId}" '
        'on account "${command.accountId}": active allocation is ${activeFrom.formatPhp()}.',
      );
    }

    final groupId = command.groupId ?? _uuid.v4();
    final outId = _uuid.v4();
    final inId = _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);

    final resultData = <String, Object?>{
      'groupId': groupId,
      'moveOutMovementId': outId,
      'moveInMovementId': inId,
      'fromFundId': command.fromFundId,
      'toFundId': command.toFundId,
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

    await _db.into(_db.fundingMovements).insert(
          FundingMovementsCompanion.insert(
            id: outId,
            movementType: FundingMovementType.moveOut.dbValue,
            fundId: command.fromFundId,
            accountId: command.accountId,
            signedAmountCentavos: (-command.amount).centavos,
            currency: const Value<String>(kPhpCurrency),
            groupId: Value<String?>(groupId),
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            note: Value<String?>(command.note),
          ),
        );

    await _db.into(_db.fundingMovements).insert(
          FundingMovementsCompanion.insert(
            id: inId,
            movementType: FundingMovementType.moveIn.dbValue,
            fundId: command.toFundId,
            accountId: command.accountId,
            signedAmountCentavos: command.amount.centavos,
            currency: const Value<String>(kPhpCurrency),
            groupId: Value<String?>(groupId),
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            note: Value<String?>(command.note),
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleReassignFundingAccount({
    required ReassignFundingAccountCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    await _requireActiveFund(command.fundId);
    // Source account may be restricted or underbacked (explicit resolution; OD-06).
    await _requireActiveAccount(command.fromAccountId);
    final toAccount = await _requireActiveAccount(command.toAccountId);
    if (!toAccount.isEligible) {
      throw DomainException(
        DomainErrorCode.accountNotEligible,
        'Destination account "${command.toAccountId}" is restricted and cannot receive fund placement.',
      );
    }

    final activeSource = await _db.deriveFundAllocationOnAccount(
      fundId: command.fundId,
      accountId: command.fromAccountId,
    );
    if (activeSource < command.amount) {
      throw DomainException(
        DomainErrorCode.insufficientFundAllocation,
        'Cannot reassign ${command.amount.formatPhp()} of fund "${command.fundId}" '
        'from account "${command.fromAccountId}": active allocation is ${activeSource.formatPhp()}.',
      );
    }

    final destUnassigned =
        await _db.deriveAccountUnassignedCash(command.toAccountId);
    if (destUnassigned < command.amount) {
      throw DomainException(
        DomainErrorCode.insufficientUnassignedCash,
        'Destination account "${command.toAccountId}" has insufficient unassigned cash: '
        'available ${destUnassigned.formatPhp()}, required ${command.amount.formatPhp()}.',
      );
    }

    final groupId = command.groupId ?? _uuid.v4();
    final outId = _uuid.v4();
    final inId = _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);

    final resultData = <String, Object?>{
      'groupId': groupId,
      'reassignOutMovementId': outId,
      'reassignInMovementId': inId,
      'fundId': command.fundId,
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

    await _db.into(_db.fundingMovements).insert(
          FundingMovementsCompanion.insert(
            id: outId,
            movementType: FundingMovementType.reassignOut.dbValue,
            fundId: command.fundId,
            accountId: command.fromAccountId,
            signedAmountCentavos: (-command.amount).centavos,
            currency: const Value<String>(kPhpCurrency),
            groupId: Value<String?>(groupId),
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            note: Value<String?>(command.note),
          ),
        );

    await _db.into(_db.fundingMovements).insert(
          FundingMovementsCompanion.insert(
            id: inId,
            movementType: FundingMovementType.reassignIn.dbValue,
            fundId: command.fundId,
            accountId: command.toAccountId,
            signedAmountCentavos: command.amount.centavos,
            currency: const Value<String>(kPhpCurrency),
            groupId: Value<String?>(groupId),
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
            note: Value<String?>(command.note),
          ),
        );

    return resultData;
  }

  Future<Map<String, Object?>> _handleChangeAccountEligibility({
    required ChangeAccountEligibilityCommand command,
    required String fingerprint,
    required int committedRevision,
    required String nowUtc,
  }) async {
    final account = await _requireActiveAccount(command.accountId);
    final auditId = command.auditId ?? _uuid.v4();
    final tz = IanaTimezone.validate(command.timezone);

    final resultData = <String, Object?>{
      'auditId': auditId,
      'accountId': command.accountId,
      'previousIsEligible': account.isEligible,
      'newIsEligible': command.isEligible,
    };

    await _insertCommandReceipt(
      command: command,
      fingerprint: fingerprint,
      committedRevision: committedRevision,
      nowUtc: nowUtc,
      resultData: resultData,
    );

    await (_db.update(_db.financialAccounts)
          ..where((t) => t.id.equals(command.accountId)))
        .write(
      FinancialAccountsCompanion(
        isEligible: Value<bool>(command.isEligible),
      ),
    );

    await _db.into(_db.accountEligibilityAudits).insert(
          AccountEligibilityAuditsCompanion.insert(
            id: auditId,
            accountId: command.accountId,
            previousIsEligible: account.isEligible,
            newIsEligible: command.isEligible,
            reason: Value<String?>(command.reason),
            effectiveLocalDate: command.effectiveLocalDate.toIsoString(),
            timezone: tz,
            postedAtUtc: nowUtc,
            commandId: command.commandId,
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
