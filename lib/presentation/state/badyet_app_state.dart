import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../../application/application.dart';
import '../../domain/domain.dart';
import '../../engines/engines.dart';
import '../../persistence/persistence.dart';
import '../theme/badyet_paper_theme.dart';

/// Active reporting window mode selected by the consumer (D4).
enum PlanningWindowMode {
  currentMonth,
  paydayToPayday,
  custom,
}

/// Immutable projection bundle computed from ONE [LedgerSnapshot] at ONE
/// [committedRevision] across all 8 pure Bádyet engines (I-12, Q-08, AN-06).
class BadyetProjectionBundle {
  const BadyetProjectionBundle({
    required this.snapshot,
    required this.context,
    required this.replay,
    required this.income,
    required this.spending,
    required this.debt,
    required this.obligations,
    required this.funding,
    required this.diagnostics,
    required this.safeToSpend,
  });

  factory BadyetProjectionBundle.compute({
    required LedgerSnapshot snapshot,
    required LocalDate evaluationDate,
    required String timezone,
    required LocalDateWindow window,
  }) {
    final context = ProjectionContext(
      evaluationDate: evaluationDate,
      timezone: timezone,
      window: window,
      committedRevision: snapshot.committedRevision,
    );
    return BadyetProjectionBundle(
      snapshot: snapshot,
      context: context,
      replay: const LedgerReplayEngine().project(snapshot, context),
      income: const IncomeProjectionEngine().project(snapshot, context),
      spending: const SpendingProjectionEngine().project(snapshot, context),
      debt: const DebtProjectionEngine().project(snapshot, context),
      obligations: const ObligationProjectionEngine().project(snapshot, context),
      funding: const FundingProjectionEngine().project(snapshot, context),
      diagnostics:
          const ProtectionDiagnosticsEngine().project(snapshot, context),
      safeToSpend: const SafeToSpendEngine().project(snapshot, context),
    );
  }

  final LedgerSnapshot snapshot;
  final ProjectionContext context;
  final LedgerReplayReport replay;
  final IncomeProjectionReport income;
  final SpendingProjectionReport spending;
  final DebtProjectionReport debt;
  final ObligationProjectionReport obligations;
  final FundingProjectionReport funding;
  final ProtectionDiagnosticsReport diagnostics;
  final SafeToSpendBreakdown safeToSpend;

  int get committedRevision => context.committedRevision;
  bool get hasAccounts => snapshot.accounts.isNotEmpty;
}

/// Application state coordinator connecting Presentation to [LedgerCommandService],
/// [BackupRestoreService], and all 8 pure projection engines at a single revision (AN-06, AN-07).
class BadyetAppState extends ChangeNotifier {
  BadyetAppState({
    required this._handle,
    this.liveDbPath,
    String? uiPrefsPath,
    BadyetPaperStyle initialPaperStyle = BadyetPaperStyle.illustrationWhite,
    bool? seedStarterCategoriesOnRefresh,
    BackupRestoreService? backupRestoreService,
    String timezone = 'Asia/Manila',
    DateTime Function()? clock,
    Uuid? uuid,
  })  : _uiPrefsPath = uiPrefsPath ??
            (liveDbPath != null
                ? p.join(p.dirname(liveDbPath), 'ui_prefs.json')
                : null),
        _seedStarterCategoriesOnRefresh =
            seedStarterCategoriesOnRefresh ?? (liveDbPath != null),
        _paperStyleNotifier = ValueNotifier<BadyetPaperStyle>(initialPaperStyle),
        _requestedShellTab = ValueNotifier<int?>(null),
        _backupRestoreService = backupRestoreService ?? BackupRestoreService(),
        _timezone = IanaTimezone.validate(timezone),
        _clock = clock ?? _defaultUtcClock,
        _uuid = uuid ?? const Uuid() {
    _commandService = _buildCommandService(_handle);
    _evaluationDate = LocalDate.fromUtcInstantInTimezone(_clock(), _timezone);
    _customWindow = _monthWindowFor(_evaluationDate);
  }

  /// 10 deterministic starter spending categories seeded idempotently on first
  /// consumer bootstrap when no categories exist yet (RC-2).
  static const List<
      ({
        String id,
        String commandId,
        String name,
        bool isEssential,
      })> starterCategories = <({
    String id,
    String commandId,
    String name,
    bool isEssential,
  })>[
    (
      id: 'cat_starter_food_groceries',
      commandId: 'seed-cat-food-groceries',
      name: 'Food & Groceries',
      isEssential: true,
    ),
    (
      id: 'cat_starter_transport',
      commandId: 'seed-cat-transport',
      name: 'Transport',
      isEssential: true,
    ),
    (
      id: 'cat_starter_utilities',
      commandId: 'seed-cat-utilities',
      name: 'Utilities',
      isEssential: true,
    ),
    (
      id: 'cat_starter_housing_rent',
      commandId: 'seed-cat-housing-rent',
      name: 'Housing & Rent',
      isEssential: true,
    ),
    (
      id: 'cat_starter_health_medicine',
      commandId: 'seed-cat-health-medicine',
      name: 'Health & Medicine',
      isEssential: true,
    ),
    (
      id: 'cat_starter_family_support_padala',
      commandId: 'seed-cat-family-support-padala',
      name: 'Family Support (Padala)',
      isEssential: true,
    ),
    (
      id: 'cat_starter_dining_out',
      commandId: 'seed-cat-dining-out',
      name: 'Dining Out',
      isEssential: false,
    ),
    (
      id: 'cat_starter_shopping',
      commandId: 'seed-cat-shopping',
      name: 'Shopping',
      isEssential: false,
    ),
    (
      id: 'cat_starter_entertainment',
      commandId: 'seed-cat-entertainment',
      name: 'Entertainment',
      isEssential: false,
    ),
    (
      id: 'cat_starter_personal_care',
      commandId: 'seed-cat-personal-care',
      name: 'Personal Care',
      isEssential: false,
    ),
  ];

  static DateTime _defaultUtcClock() => DateTime.now().toUtc();

  ManagedDatabaseHandle _handle;
  late LedgerCommandService _commandService;
  final BackupRestoreService _backupRestoreService;
  final String? liveDbPath;
  final String? _uiPrefsPath;
  final bool _seedStarterCategoriesOnRefresh;
  bool _hasAttemptedStarterCategorySeed = false;
  final ValueNotifier<BadyetPaperStyle> _paperStyleNotifier;
  final ValueNotifier<int?> _requestedShellTab;
  int _spendingTabIndex = 0;
  final String _timezone;
  final DateTime Function() _clock;
  final Uuid _uuid;

  late LocalDate _evaluationDate;
  PlanningWindowMode _windowMode = PlanningWindowMode.currentMonth;
  late LocalDateWindow _customWindow;

  BadyetProjectionBundle? _bundle;
  bool _isLoading = false;
  bool _isSubmitting = false;
  final Set<String> _inFlightCommandIds = <String>{};
  String _displayName = '';
  String? _lastErrorMessage;
  DomainErrorCode? _lastErrorCode;
  String? _lastSuccessMessage;

  BadyetDatabase get database => _handle.database;
  DatabaseAccessMode get accessMode => _handle.accessMode;
  bool get isReadOnlyRecovery => _handle.isReadOnlyRecovery;
  String? get recoveryReason => _handle.recoveryReason;
  String get timezone => _timezone;
  LocalDate get evaluationDate => _evaluationDate;
  PlanningWindowMode get windowMode => _windowMode;
  BadyetProjectionBundle? get bundle => _bundle;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String get displayName => _displayName;
  BadyetPaperStyle get paperStyle => _paperStyleNotifier.value;
  BadyetPaperTokens get paperTokens =>
      BadyetPaperTokens.fromStyle(_paperStyleNotifier.value);
  ValueListenable<BadyetPaperStyle> get paperStyleListenable =>
      _paperStyleNotifier;
  ValueListenable<int?> get requestedShellTab => _requestedShellTab;
  int get spendingTabIndex => _spendingTabIndex;
  String? get lastErrorMessage => _lastErrorMessage;
  DomainErrorCode? get lastErrorCode => _lastErrorCode;
  String? get lastSuccessMessage => _lastSuccessMessage;

  /// Derives `"Month Year"` from the earliest committed timestamp across the
  /// current [LedgerSnapshot] (zero schema changes).
  String? get journalingSinceLabel {
    final snapshot = _bundle?.snapshot;
    if (snapshot == null) return null;

    DateTime? earliest;
    void consider(String rawUtc) {
      final parsed = DateTime.tryParse(rawUtc)?.toUtc();
      if (parsed == null) return;
      if (earliest == null || parsed.isBefore(earliest!)) {
        earliest = parsed;
      }
    }

    for (final a in snapshot.accounts) {
      consider(a.createdAtUtc);
    }
    for (final c in snapshot.openingCheckpoints) {
      consider(c.createdAtUtc);
    }
    for (final e in snapshot.events) {
      consider(e.postedAtUtc);
    }
    for (final f in snapshot.savingsFunds) {
      consider(f.createdAtUtc);
    }
    for (final l in snapshot.liabilities) {
      consider(l.createdAtUtc);
    }
    for (final t in snapshot.obligationTemplates) {
      consider(t.createdAtUtc);
    }

    if (earliest == null) return null;
    final local = LocalDate.fromUtcInstantInTimezone(earliest!, _timezone);
    const months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[local.month - 1]} ${local.year}';
  }

  void setSpendingTabIndex(int index) {
    final clamped = index.clamp(0, 1);
    if (_spendingTabIndex != clamped) {
      _spendingTabIndex = clamped;
      notifyListeners();
    }
  }

  void navigateToShellTab(int tabIndex) {
    _requestedShellTab.value = tabIndex;
  }

  void consumeRequestedShellTab() {
    _requestedShellTab.value = null;
  }

  /// Switches Spending to Tab 2 (Commitments) and jumps the shell to Spending.
  void navigateToSpendingCommitments() {
    _spendingTabIndex = 1;
    notifyListeners();
    navigateToShellTab(1);
  }

  /// Idempotently seeds the 10 starter spending categories when none exist yet.
  /// Never runs in read-only recovery mode and never duplicates existing categories.
  Future<void> seedStarterCategoriesIfEmpty() async {
    if (isReadOnlyRecovery) return;
    final snapshot = await _handle.database.readSnapshot();
    if (snapshot.spendingCategories.isNotEmpty) return;

    for (final cat in starterCategories) {
      await _commandService.execute(
        CreateSpendingCategoryCommand(
          commandId: cat.commandId,
          categoryId: cat.id,
          name: cat.name,
          isEssential: cat.isEssential,
        ),
      );
    }
    await _rebuildBundleSilently();
    notifyListeners();
  }

  String nextCommandId() => _uuid.v4();

  LedgerCommandService _buildCommandService(ManagedDatabaseHandle handle) {
    return LedgerCommandService(
      handle.database,
      uuid: _uuid,
      clock: _clock,
      accessMode: handle.accessMode,
    );
  }

  /// Loads a fresh [LedgerSnapshot] and rebuilds all 8 pure projections at one revision (AN-06).
  Future<void> refresh() async {
    _isLoading = true;
    notifyListeners();
    try {
      var snapshot = await _handle.database.readSnapshot();
      if (_seedStarterCategoriesOnRefresh &&
          !_hasAttemptedStarterCategorySeed &&
          !isReadOnlyRecovery) {
        _hasAttemptedStarterCategorySeed = true;
        if (snapshot.spendingCategories.isEmpty) {
          for (final cat in starterCategories) {
            await _commandService.execute(
              CreateSpendingCategoryCommand(
                commandId: cat.commandId,
                categoryId: cat.id,
                name: cat.name,
                isEssential: cat.isEssential,
              ),
            );
          }
          snapshot = await _handle.database.readSnapshot();
        }
      }
      final window = _resolveWindow(snapshot);
      _bundle = BadyetProjectionBundle.compute(
        snapshot: snapshot,
        evaluationDate: _evaluationDate,
        timezone: _timezone,
        window: window,
      );
    } catch (e) {
      _lastErrorMessage = 'Unable to load financial snapshot: $e';
      _lastErrorCode = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setDisplayName(String name) {
    _displayName = name.trim();
    notifyListeners();
    unawaited(_persistUiPreferences());
  }

  /// Loads lightweight local presentation preferences from `ui_prefs.json`
  /// alongside the database file (never modifies Drift schema).
  Future<void> loadUiPreferences() async {
    final path = _uiPrefsPath;
    if (path == null) return;
    try {
      final file = File(path);
      if (!await file.exists()) return;
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        var changed = false;
        final storedStyle = decoded['paperStyle'];
        if (storedStyle is String) {
          final parsed = BadyetPaperStyle.fromStorageKey(storedStyle);
          if (_paperStyleNotifier.value != parsed) {
            _paperStyleNotifier.value = parsed;
            changed = true;
          }
        }
        final storedName = decoded['displayName'];
        if (storedName is String && storedName.trim() != _displayName) {
          _displayName = storedName.trim();
          changed = true;
        }
        if (changed) {
          notifyListeners();
        }
      }
    } catch (_) {
      // Ignore corrupt/unreadable UI preference files; fall back to default paper.
    }
  }

  /// Updates the active Pen & Paper style and persists it locally when file-backed.
  Future<void> setPaperStyle(BadyetPaperStyle style) async {
    if (_paperStyleNotifier.value != style) {
      _paperStyleNotifier.value = style;
      notifyListeners();
    }
    await _persistUiPreferences();
  }

  Future<void> _persistUiPreferences() async {
    final path = _uiPrefsPath;
    if (path == null) return;
    try {
      final file = File(path);
      await file.parent.create(recursive: true);
      await file.writeAsString(
        jsonEncode(<String, dynamic>{
          'paperStyle': _paperStyleNotifier.value.storageKey,
          if (_displayName.isNotEmpty) 'displayName': _displayName,
        }),
      );
    } catch (_) {
      // Non-fatal: keep in-memory selection even if prefs write fails.
    }
  }

  void clearMessages() {
    _lastErrorMessage = null;
    _lastErrorCode = null;
    _lastSuccessMessage = null;
    notifyListeners();
  }

  Future<void> setWindowMode(
    PlanningWindowMode mode, {
    LocalDateWindow? customWindow,
  }) async {
    _windowMode = mode;
    if (customWindow != null) {
      _customWindow = customWindow;
    }
    await refresh();
  }

  /// Executes a typed [LedgerCommand] with tap-deduplication and single-revision refresh (AN-07).
  Future<CommandResult?> submitCommand(
    LedgerCommand command, {
    String? successMessage,
  }) async {
    if (_isSubmitting || _inFlightCommandIds.contains(command.commandId)) {
      return null;
    }

    _isSubmitting = true;
    _inFlightCommandIds.add(command.commandId);
    _lastErrorMessage = null;
    _lastErrorCode = null;
    _lastSuccessMessage = null;
    notifyListeners();

    try {
      final result = await _commandService.execute(command);
      await _rebuildBundleSilently();
      _lastSuccessMessage = successMessage;
      return result;
    } on DomainException catch (e) {
      _lastErrorCode = e.code;
      _lastErrorMessage = formatDomainError(e);
      return null;
    } catch (e) {
      _lastErrorCode = null;
      _lastErrorMessage = 'Operation could not be completed: $e';
      return null;
    } finally {
      _inFlightCommandIds.remove(command.commandId);
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Progressive first-earnings setup (OD-01, AT-01): explicitly separates opening
  /// checkpoint ("Money I already have") from newly received income without double-posting.
  /// Both paths execute in ONE atomic SQLite transaction and ONE committed revision.
  Future<bool> submitFirstEarningsSetup({
    required String intentId,
    required String accountName,
    required AccountType accountType,
    required Money amount,
    required bool isNewlyReceivedIncome,
  }) async {
    if (_isSubmitting || _inFlightCommandIds.contains(intentId)) {
      return false;
    }

    _isSubmitting = true;
    _inFlightCommandIds.add(intentId);
    _lastErrorMessage = null;
    _lastErrorCode = null;
    _lastSuccessMessage = null;
    notifyListeners();

    try {
      final accountId = _uuid.v4();
      if (!isNewlyReceivedIncome) {
        await _commandService.execute(
          OpenAccountCommand(
            commandId: intentId,
            accountId: accountId,
            name: accountName,
            accountType: accountType,
            openingBalance: amount,
            effectiveLocalDate: _evaluationDate,
            timezone: _timezone,
          ),
        );
      } else {
        await _commandService.execute(
          OpenAccountWithInitialIncomeCommand(
            commandId: intentId,
            accountId: accountId,
            name: accountName,
            accountType: accountType,
            initialIncomeAmount: amount,
            effectiveLocalDate: _evaluationDate,
            timezone: _timezone,
            note: 'First earnings',
          ),
        );
      }

      await _rebuildBundleSilently();
      _lastSuccessMessage = isNewlyReceivedIncome
          ? 'Account created and initial income recorded.'
          : 'Account created with opening balance checkpoint.';
      return true;
    } on DomainException catch (e) {
      _lastErrorCode = e.code;
      _lastErrorMessage = formatDomainError(e);
      return false;
    } catch (e) {
      _lastErrorCode = null;
      _lastErrorMessage = 'Setup could not be completed: $e';
      return false;
    } finally {
      _inFlightCommandIds.remove(intentId);
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Exports a consistent encrypted backup archive to [outputPath] (AT-13).
  Future<BackupManifest?> exportEncryptedBackup({
    required String outputPath,
    required String passphrase,
  }) async {
    if (_isSubmitting) return null;
    _isSubmitting = true;
    _lastErrorMessage = null;
    _lastErrorCode = null;
    _lastSuccessMessage = null;
    notifyListeners();

    try {
      final manifest = await _backupRestoreService.exportEncryptedBackup(
        db: _handle.database,
        outputPath: outputPath,
        passphrase: passphrase,
      );
      _lastSuccessMessage =
          'Encrypted backup exported (Rev #${manifest.committedRevision}).';
      return manifest;
    } on DomainException catch (e) {
      _lastErrorCode = e.code;
      _lastErrorMessage = formatDomainError(e);
      return null;
    } catch (e) {
      _lastErrorCode = null;
      _lastErrorMessage = 'Backup export failed: $e';
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  /// Performs a staged validation restore from [archivePath] and rebuilds all projections (AT-13, Q-08).
  Future<bool> restoreEncryptedBackup({
    required String archivePath,
    required String passphrase,
  }) async {
    final dbPath = liveDbPath;
    if (dbPath == null) {
      _lastErrorMessage =
          'Restore requires a file-backed database path (unavailable in memory mode).';
      _lastErrorCode = DomainErrorCode.invalidInput;
      notifyListeners();
      return false;
    }
    if (_isSubmitting) return false;

    _isSubmitting = true;
    _lastErrorMessage = null;
    _lastErrorCode = null;
    _lastSuccessMessage = null;
    notifyListeners();

    try {
      final result = await _backupRestoreService.restoreEncryptedBackup(
        archivePath: archivePath,
        liveDbPath: dbPath,
        passphrase: passphrase,
        closeLiveDb: () => _handle.database.close(),
        openDb: (String path) async =>
            BadyetDatabase(openBadyetExplicitFileExecutor(File(path))),
      );

      _handle = ManagedDatabaseHandle(
        database: result.database,
        accessMode: DatabaseAccessMode.readWrite,
      );
      _commandService = _buildCommandService(_handle);
      await _rebuildBundleSilently();
      _lastSuccessMessage =
          'Backup restored cleanly at Rev #${result.manifest.committedRevision}.';
      return true;
    } on DomainException catch (e) {
      _lastErrorCode = e.code;
      _lastErrorMessage = formatDomainError(e);
      return false;
    } catch (e) {
      _lastErrorCode = null;
      _lastErrorMessage = 'Restore failed; your existing data is preserved: $e';
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> _rebuildBundleSilently() async {
    final snapshot = await _handle.database.readSnapshot();
    final window = _resolveWindow(snapshot);
    _bundle = BadyetProjectionBundle.compute(
      snapshot: snapshot,
      evaluationDate: _evaluationDate,
      timezone: _timezone,
      window: window,
    );
  }

  LocalDateWindow _resolveWindow(LedgerSnapshot snapshot) {
    if (_windowMode == PlanningWindowMode.custom) {
      return _customWindow;
    }
    if (_windowMode == PlanningWindowMode.paydayToPayday) {
      final activeRhythms =
          snapshot.financialRhythms.where((r) => r.isActive).toList();
      if (activeRhythms.isNotEmpty) {
        return activeRhythms.last.schedule.resolvePaydayWindow(_evaluationDate);
      }
    }
    return _monthWindowFor(_evaluationDate);
  }

  static LocalDateWindow _monthWindowFor(LocalDate date) {
    final lastDay = LocalDate.daysInMonth(date.year, date.month);
    return LocalDateWindow(
      startInclusive: LocalDate(date.year, date.month, 1),
      endInclusive: LocalDate(date.year, date.month, lastDay),
    );
  }

  /// Maps typed [DomainException] codes to clear, non-destructive user guidance.
  static String formatDomainError(DomainException error) {
    switch (error.code) {
      case DomainErrorCode.claimBackingViolation:
        return 'This account protects savings or bill reservations. '
            'Release or reassign funding explicitly in Goals first.';
      case DomainErrorCode.readOnlyRecovery:
        return 'Read-only recovery mode is active. Your records are preserved '
            'for inspection, but new changes are blocked.';
      case DomainErrorCode.insufficientFunds:
        return 'Insufficient balance in the selected account for this transaction.';
      case DomainErrorCode.insufficientUnassignedCash:
        return 'Not enough unassigned eligible cash in that account.';
      case DomainErrorCode.insufficientFundAllocation:
        return 'Requested amount exceeds the fund allocation on that account.';
      case DomainErrorCode.insufficientReservation:
        return 'Requested release exceeds the active reservation on that account.';
      case DomainErrorCode.accountNotEligible:
        return 'This account is restricted. Re-enable eligibility in You before placing new claims.';
      case DomainErrorCode.invalidAmountPrecision:
        return 'Enter a valid PHP amount with at most 2 decimal places.';
      case DomainErrorCode.unsupportedCurrency:
        return 'Only Philippine Peso (PHP / ₱) amounts are supported.';
      case DomainErrorCode.amountOverflow:
        return 'Amount is outside supported PHP bounds.';
      case DomainErrorCode.invalidAmountFormat:
      case DomainErrorCode.nonPositiveAmount:
      case DomainErrorCode.negativeOpeningBalance:
        return error.message;
      case DomainErrorCode.repaymentSplitMismatch:
        return 'Cash paid must equal Principal + Interest + Fees.';
      case DomainErrorCode.overRepayment:
        return 'Principal repayment cannot exceed outstanding debt.';
      case DomainErrorCode.overApplication:
        return 'Applied payment cannot exceed the unpaid bill amount or cash paid.';
      case DomainErrorCode.scheduleCollision:
        return 'Those twice-monthly dates collide in shorter months (such as February). Choose earlier dates.';
      case DomainErrorCode.backupDecryptionFailed:
        return 'Could not unlock backup archive. Check your passphrase or archive integrity.';
      case DomainErrorCode.invalidBackupArchive:
      case DomainErrorCode.restoreValidationFailed:
        return 'Backup archive failed validation. Your current data was not modified.';
      case DomainErrorCode.eventAlreadyReversed:
        return 'This event has already been reversed.';
      case DomainErrorCode.idempotencyConflict:
        return 'A conflicting request was detected for the same command key.';
      case DomainErrorCode.invalidDate:
      case DomainErrorCode.invalidDateRange:
      case DomainErrorCode.invalidTimezone:
      case DomainErrorCode.invalidInput:
      case DomainErrorCode.accountNotFound:
      case DomainErrorCode.accountAlreadyExists:
      case DomainErrorCode.accountArchived:
      case DomainErrorCode.sameAccountTransfer:
      case DomainErrorCode.eventNotFound:
      case DomainErrorCode.eventNotCorrectable:
      case DomainErrorCode.categoryNotFound:
      case DomainErrorCode.incomeSourceNotFound:
      case DomainErrorCode.revisionMismatch:
      case DomainErrorCode.liabilityNotFound:
      case DomainErrorCode.liabilityAlreadyExists:
      case DomainErrorCode.liabilityArchived:
      case DomainErrorCode.obligationNotFound:
      case DomainErrorCode.obligationAlreadyExists:
      case DomainErrorCode.occurrenceNotFound:
      case DomainErrorCode.invalidSchedule:
      case DomainErrorCode.fundNotFound:
      case DomainErrorCode.fundAlreadyExists:
      case DomainErrorCode.fundArchived:
      case DomainErrorCode.sameFundMove:
      case DomainErrorCode.sameAccountReassign:
        return error.message;
    }
  }

  Future<void> disposeDatabase() async {
    await _handle.database.close();
  }

  @override
  void dispose() {
    _paperStyleNotifier.dispose();
    _requestedShellTab.dispose();
    super.dispose();
  }
}
