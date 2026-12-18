import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:badyet/application/application.dart';
import 'package:badyet/domain/domain.dart';
import 'package:badyet/engines/engines.dart';
import 'package:badyet/persistence/persistence.dart';
import 'package:crypto/crypto.dart' as dart_crypto;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  const tzManila = 'Asia/Manila';
  const replayEngine = LedgerReplayEngine();
  const incomeEngine = IncomeProjectionEngine();
  const spendingEngine = SpendingProjectionEngine();
  DateTime fixedClock() => DateTime.utc(2026, 12, 19, 12, 0, 0);

  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('badyet_slice1b_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  /// Populates a realistic Slice 1 ledger across accounts, income, expense, transfer,
  /// and correction, returning the resulting snapshot and command receipts.
  Future<_SeededOracle> seedRepresentativeLedger(BadyetDatabase db) async {
    final service = LedgerCommandService(db, clock: fixedClock);

    await service.execute(
      OpenAccountCommand(
        commandId: 'seed-open-cash',
        accountId: 'acc-cash',
        name: 'Cash Wallet',
        accountType: AccountType.cash,
        openingBalance: Money.parsePhp('2000.00'),
        effectiveLocalDate: LocalDate(2026, 12, 1),
        timezone: tzManila,
      ),
    );
    await service.execute(
      OpenAccountCommand(
        commandId: 'seed-open-bank',
        accountId: 'acc-bank',
        name: 'BPI Savings',
        accountType: AccountType.bank,
        openingBalance: Money.parsePhp('500.00'),
        effectiveLocalDate: LocalDate(2026, 12, 1),
        timezone: tzManila,
      ),
    );
    await service.execute(
      CreateSpendingCategoryCommand(
        commandId: 'seed-cat-food',
        categoryId: 'cat-food',
        name: 'Food',
        isEssential: true,
      ),
    );
    await service.execute(
      RecordIncomeCommand(
        commandId: 'seed-inc-1',
        eventId: 'evt-inc-1',
        accountId: 'acc-bank',
        amount: Money.parsePhp('1500.00'),
        effectiveLocalDate: LocalDate(2026, 12, 5),
        timezone: tzManila,
        note: 'Freelance payment',
      ),
    );
    await service.execute(
      RecordExpenseCommand(
        commandId: 'seed-exp-1',
        eventId: 'evt-exp-1',
        accountId: 'acc-cash',
        amount: Money.parsePhp('800.00'),
        effectiveLocalDate: LocalDate(2026, 12, 6),
        timezone: tzManila,
        categoryId: 'cat-food',
      ),
    );
    await service.execute(
      TransferCashCommand(
        commandId: 'seed-xfer-1',
        eventId: 'evt-xfer-1',
        fromAccountId: 'acc-cash',
        toAccountId: 'acc-bank',
        amount: Money.parsePhp('750.00'),
        effectiveLocalDate: LocalDate(2026, 12, 7),
        timezone: tzManila,
      ),
    );
    await service.execute(
      CorrectEventCommand(
        commandId: 'seed-corr-1',
        targetEventId: 'evt-exp-1',
        reversalEventId: 'evt-rev-1',
        replacementEventId: 'evt-rep-1',
        correctionGroupId: 'grp-corr-1',
        replacement: EventReplacement(
          amount: Money.parsePhp('80.00'),
        ),
        note: 'Correct ₱800 typo to ₱80',
      ),
    );

    final snapshot = await db.readSnapshot();
    final receipts = await db.select(db.commandReceipts).get();

    // Independent expected balances:
    // Cash: 2000 - 800 - 750 + 800 - 80 = 1170.00 (117000 centavos)
    // Bank: 500 + 1500 + 750 = 2750.00 (275000 centavos)
    // Received income in Dec: 1500.00 (150000 centavos)
    // Effective spending in Dec: 80.00 (8000 centavos)
    return _SeededOracle(
      snapshot: snapshot,
      receiptIdsAndFingerprints: <String, String>{
        for (final r in receipts) r.commandId: r.payloadFingerprint,
      },
      expectedCashCentavos: 117000,
      expectedBankCentavos: 275000,
      expectedDecIncomeCentavos: 150000,
      expectedDecSpendingCentavos: 8000,
    );
  }

  void assertMatchesOracle(
    LedgerSnapshot actual,
    List<CommandReceipt> actualReceipts,
    _SeededOracle oracle,
  ) {
    expect(actual.committedRevision, oracle.snapshot.committedRevision);
    expect(
      actual.accounts.map((a) => a.id).toList(),
      oracle.snapshot.accounts.map((a) => a.id).toList(),
    );
    expect(
      actual.openingCheckpoints
          .map((c) => '${c.id}:${c.accountId}:${c.amount.centavos}')
          .toSet(),
      oracle.snapshot.openingCheckpoints
          .map((c) => '${c.id}:${c.accountId}:${c.amount.centavos}')
          .toSet(),
    );
    expect(
      actual.events
          .map(
            (e) =>
                '${e.id}:${e.eventType.dbValue}:${e.effectiveLocalDate}:'
                '${e.correctionGroupId}:${e.reversesEventId}',
          )
          .toList(),
      oracle.snapshot.events
          .map(
            (e) =>
                '${e.id}:${e.eventType.dbValue}:${e.effectiveLocalDate}:'
                '${e.correctionGroupId}:${e.reversesEventId}',
          )
          .toList(),
    );
    expect(
      actual.cashEffects
          .map((c) => '${c.id}:${c.eventId}:${c.accountId}:${c.signedAmount.centavos}')
          .toList(),
      oracle.snapshot.cashEffects
          .map((c) => '${c.id}:${c.eventId}:${c.accountId}:${c.signedAmount.centavos}')
          .toList(),
    );
    expect(
      <String, String>{
        for (final r in actualReceipts) r.commandId: r.payloadFingerprint,
      },
      oracle.receiptIdsAndFingerprints,
    );

    final ctx = ProjectionContext(
      evaluationDate: LocalDate(2026, 12, 19),
      timezone: tzManila,
      window: LocalDateWindow(
        startInclusive: LocalDate(2026, 12, 1),
        endInclusive: LocalDate(2026, 12, 31),
      ),
      committedRevision: actual.committedRevision,
    );
    final replay = replayEngine.project(actual, ctx);
    final income = incomeEngine.project(actual, ctx);
    final spending = spendingEngine.project(actual, ctx);

    expect(replay.balanceOf('acc-cash').centavos, oracle.expectedCashCentavos);
    expect(replay.balanceOf('acc-bank').centavos, oracle.expectedBankCentavos);
    expect(
      income.totalReceivedIncome.centavos,
      oracle.expectedDecIncomeCentavos,
    );
    expect(
      spending.totalExpenditure.centavos,
      oracle.expectedDecSpendingCentavos,
    );
  }

  group('Restart Durability', () {
    test('closing and reopening file-backed DB preserves all IDs, centavos, effects, correction links, receipts, and revision', () async {
      final dbPath = p.join(tempDir.path, 'restart_test.sqlite');
      final db1 = BadyetDatabase(openBadyetExplicitFileExecutor(File(dbPath)));
      final oracle = await seedRepresentativeLedger(db1);
      expect(db1.schemaVersion, BadyetDatabase.currentSchemaVersion);
      await db1.close();

      // Reopen completely fresh DB handle from disk.
      final db2 = BadyetDatabase(openBadyetExplicitFileExecutor(File(dbPath)));
      try {
        final reopenedSnapshot = await db2.readSnapshot();
        final reopenedReceipts = await db2.select(db2.commandReceipts).get();
        assertMatchesOracle(reopenedSnapshot, reopenedReceipts, oracle);
      } finally {
        await db2.close();
      }
    });
  });

  group('AT-13: Encrypted Backup & Staged Restore', () {
    test('valid encrypted backup round-trip restores exact IDs, centavos, effects, links, receipts, and revision', () async {
      final liveDbPath = p.join(tempDir.path, 'live.sqlite');
      final backupPath = p.join(tempDir.path, 'badyet_backup.enc.json');
      const passphrase = 'correct-horse-battery-staple-₱2026';

      var db = BadyetDatabase(openBadyetExplicitFileExecutor(File(liveDbPath)));
      final backupService = BackupRestoreService(clock: fixedClock);

      try {
        final oracle = await seedRepresentativeLedger(db);

        // Export consistent encrypted backup.
        final manifest = await backupService.exportEncryptedBackup(
          db: db,
          outputPath: backupPath,
          passphrase: passphrase,
        );
        expect(manifest.formatVersion, 1);
        expect(manifest.schemaVersion, BadyetDatabase.currentSchemaVersion);
        expect(manifest.committedRevision, oracle.snapshot.committedRevision);

        // Confirm archive is encrypted and leaks no plaintext SQLite header or account names.
        final archiveText = await File(backupPath).readAsString();
        expect(archiveText.contains('Cash Wallet'), isFalse);
        expect(archiveText.contains('BPI Savings'), isFalse);
        expect(archiveText.contains('SQLite format 3'), isFalse);

        // Mutate live DB significantly after backup.
        final service = LedgerCommandService(db, clock: fixedClock);
        await service.execute(
          OpenAccountCommand(
            commandId: 'post-backup-open',
            accountId: 'acc-extra',
            name: 'Extra E-Wallet',
            accountType: AccountType.eWallet,
            openingBalance: Money.parsePhp('9999.00'),
            effectiveLocalDate: LocalDate(2026, 12, 10),
            timezone: tzManila,
          ),
        );
        await service.execute(
          RecordExpenseCommand(
            commandId: 'post-backup-exp',
            accountId: 'acc-cash',
            amount: Money.parsePhp('500.00'),
            effectiveLocalDate: LocalDate(2026, 12, 11),
            timezone: tzManila,
          ),
        );
        expect(await db.readCommittedRevision(), oracle.snapshot.committedRevision + 2);

        // Perform staged restore back to the exported backup.
        final restoreResult = await backupService.restoreEncryptedBackup(
          archivePath: backupPath,
          liveDbPath: liveDbPath,
          passphrase: passphrase,
          closeLiveDb: () => db.close(),
          openDb: (String path) async =>
              BadyetDatabase(openBadyetExplicitFileExecutor(File(path))),
        );
        db = restoreResult.database;

        expect(restoreResult.replayedAccountCount, 2);
        expect(
          restoreResult.manifest.committedRevision,
          oracle.snapshot.committedRevision,
        );

        final restoredSnapshot = await db.readSnapshot();
        final restoredReceipts = await db.select(db.commandReceipts).get();
        assertMatchesOracle(restoredSnapshot, restoredReceipts, oracle);

        // Restored DB must remain writable and enforce append-only triggers.
        final postRestoreService = LedgerCommandService(db, clock: fixedClock);
        final nextCmd = await postRestoreService.execute(
          RecordIncomeCommand(
            commandId: 'after-restore-inc',
            accountId: 'acc-cash',
            amount: Money.parsePhp('100.00'),
            effectiveLocalDate: LocalDate(2026, 12, 19),
            timezone: tzManila,
          ),
        );
        expect(nextCmd.committedRevision, oracle.snapshot.committedRevision + 1);
        await expectLater(
          db.customStatement("DELETE FROM ledger_events WHERE id = 'evt-inc-1';"),
          throwsA(anything),
        );
      } finally {
        await db.close();
      }
    });

    test('wrong passphrase, tampered ciphertext/AAD, corrupt archive, or broken SQLite/FK fails cleanly without touching live DB', () async {
      final liveDbPath = p.join(tempDir.path, 'live_protected.sqlite');
      final validBackupPath = p.join(tempDir.path, 'valid.enc.json');
      const passphrase = 'super-secret-passphrase';

      final db = BadyetDatabase(openBadyetExplicitFileExecutor(File(liveDbPath)));
      final backupService = BackupRestoreService(clock: fixedClock);

      try {
        final oracle = await seedRepresentativeLedger(db);
        await backupService.exportEncryptedBackup(
          db: db,
          outputPath: validBackupPath,
          passphrase: passphrase,
        );

        var closeCalled = false;
        Future<void> guardedClose() async {
          closeCalled = true;
          await db.close();
        }

        Future<BadyetDatabase> guardedOpen(String path) async =>
            BadyetDatabase(openBadyetExplicitFileExecutor(File(path)));

        // 1. Wrong passphrase -> backupDecryptionFailed.
        await expectLater(
          backupService.restoreEncryptedBackup(
            archivePath: validBackupPath,
            liveDbPath: liveDbPath,
            passphrase: 'wrong-passphrase',
            closeLiveDb: guardedClose,
            openDb: guardedOpen,
          ),
          throwsA(
            isA<DomainException>().having(
              (e) => e.code,
              'code',
              DomainErrorCode.backupDecryptionFailed,
            ),
          ),
        );
        expect(closeCalled, isFalse);

        // 2a. Tampered ciphertext byte -> backupDecryptionFailed.
        final tamperedCipherPath = p.join(tempDir.path, 'tampered_cipher.enc.json');
        final envelopeMap =
            jsonDecode(await File(validBackupPath).readAsString())
                as Map<String, Object?>;
        final ctBytes = base64Decode(envelopeMap['ciphertextBase64']! as String);
        ctBytes[0] ^= 0xFF;
        envelopeMap['ciphertextBase64'] = base64Encode(ctBytes);
        await File(tamperedCipherPath).writeAsString(jsonEncode(envelopeMap));

        await expectLater(
          backupService.restoreEncryptedBackup(
            archivePath: tamperedCipherPath,
            liveDbPath: liveDbPath,
            passphrase: passphrase,
            closeLiveDb: guardedClose,
            openDb: guardedOpen,
          ),
          throwsA(
            isA<DomainException>().having(
              (e) => e.code,
              'code',
              DomainErrorCode.backupDecryptionFailed,
            ),
          ),
        );
        expect(closeCalled, isFalse);

        // 2b. Corrupted/truncated JSON archive -> invalidBackupArchive.
        final truncatedPath = p.join(tempDir.path, 'truncated.enc.json');
        await File(truncatedPath).writeAsString('{not-valid-json');
        await expectLater(
          backupService.restoreEncryptedBackup(
            archivePath: truncatedPath,
            liveDbPath: liveDbPath,
            passphrase: passphrase,
            closeLiveDb: guardedClose,
            openDb: guardedOpen,
          ),
          throwsA(
            isA<DomainException>().having(
              (e) => e.code,
              'code',
              DomainErrorCode.invalidBackupArchive,
            ),
          ),
        );
        expect(closeCalled, isFalse);

        // 3a. Validly encrypted archive containing non-SQLite garbage bytes -> restoreValidationFailed.
        final corruptSqliteArchivePath =
            p.join(tempDir.path, 'corrupt_sqlite.enc.json');
        await backupService.packEncryptedDatabaseBytes(
          dbBytes: Uint8List.fromList(utf8.encode('NOT A VALID SQLITE DATABASE FILE')),
          schemaVersion: 1,
          committedRevision: 1,
          outputPath: corruptSqliteArchivePath,
          passphrase: passphrase,
        );
        await expectLater(
          backupService.restoreEncryptedBackup(
            archivePath: corruptSqliteArchivePath,
            liveDbPath: liveDbPath,
            passphrase: passphrase,
            closeLiveDb: guardedClose,
            openDb: guardedOpen,
          ),
          throwsA(
            isA<DomainException>().having(
              (e) => e.code,
              'code',
              DomainErrorCode.restoreValidationFailed,
            ),
          ),
        );
        expect(closeCalled, isFalse);

        // 3b. Validly encrypted archive containing SQLite DB with broken foreign key -> restoreValidationFailed.
        final brokenFkDbPath = p.join(tempDir.path, 'broken_fk.sqlite');
        final brokenDb =
            BadyetDatabase(openBadyetExplicitFileExecutor(File(brokenFkDbPath)));
        await seedRepresentativeLedger(brokenDb);
        await brokenDb.close();

        // Inject an orphan foreign-key row directly with foreign_keys OFF.
        final rawBroken = sqlite.sqlite3.open(brokenFkDbPath);
        try {
          rawBroken.execute('PRAGMA foreign_keys = OFF;');
          rawBroken.execute(
            "INSERT INTO cash_effects (id, event_id, account_id, signed_amount_centavos, currency) "
            "VALUES ('ce-orphan', 'evt-inc-1', 'nonexistent-account', 500, 'PHP');",
          );
        } finally {
          rawBroken.close();
        }

        final brokenFkArchivePath = p.join(tempDir.path, 'broken_fk.enc.json');
        await backupService.packEncryptedDatabaseBytes(
          dbBytes: await File(brokenFkDbPath).readAsBytes(),
          schemaVersion: BadyetDatabase.currentSchemaVersion,
          committedRevision: oracle.snapshot.committedRevision,
          outputPath: brokenFkArchivePath,
          passphrase: passphrase,
        );

        await expectLater(
          backupService.restoreEncryptedBackup(
            archivePath: brokenFkArchivePath,
            liveDbPath: liveDbPath,
            passphrase: passphrase,
            closeLiveDb: guardedClose,
            openDb: guardedOpen,
          ),
          throwsA(
            isA<DomainException>().having(
              (e) => e.code,
              'code',
              DomainErrorCode.restoreValidationFailed,
            ),
          ),
        );
        expect(closeCalled, isFalse);

        // Verify live DB remained completely intact and unmodified across all failures.
        final liveSnapshot = await db.readSnapshot();
        final liveReceipts = await db.select(db.commandReceipts).get();
        assertMatchesOracle(liveSnapshot, liveReceipts, oracle);
      } finally {
        await db.close();
      }
    });
  });

  group('AN-05: Failed Migration Preserves Source DB and Enters Read-Only Recovery', () {
    test('failed schema upgrade restores untouched pre-migration snapshot, allows replay reads, and rejects all mutations', () async {
      final dbPath = p.join(tempDir.path, 'an05_live.sqlite');
      final snapshotDir = p.join(tempDir.path, 'an05_snapshots');

      // Seed a populated schema v1 database and close cleanly.
      final initialDb = BadyetDatabase(openBadyetExplicitFileExecutor(File(dbPath)));
      final oracle = await seedRepresentativeLedger(initialDb);
      await initialDb.close();

      final nextSchemaVersion = BadyetDatabase.currentSchemaVersion + 1;
      final manager = MigrationRecoveryManager(clock: fixedClock);
      final handle = await manager.openWithRecovery(
        dbPath: dbPath,
        targetSchemaVersion: nextSchemaVersion,
        snapshotDirectoryPath: snapshotDir,
        onUpgrade: (BadyetDatabase migratingDb, int from, int to) async {
          expect(from, BadyetDatabase.currentSchemaVersion);
          expect(to, nextSchemaVersion);
          // Simulate destructive partial migration step followed by fatal failure.
          await migratingDb.customStatement(
            'CREATE TABLE partial_failed_v2_table (id TEXT PRIMARY KEY);',
          );
          throw StateError('Simulated migration v$from -> v$to crash');
        },
      );

      try {
        // 1. Entered read-only recovery mode with clear reason.
        expect(handle.accessMode, DatabaseAccessMode.readOnlyRecovery);
        expect(handle.isReadOnlyRecovery, isTrue);
        expect(
          handle.recoveryReason,
          contains(
            'Simulated migration v${BadyetDatabase.currentSchemaVersion} -> v$nextSchemaVersion crash',
          ),
        );
        expect(handle.database.readOnly, isTrue);
        expect(handle.database.schemaVersion, BadyetDatabase.currentSchemaVersion);

        // 2. Pre-migration snapshot exists on disk and matches recorded SHA-256.
        expect(handle.preMigrationSnapshotPath, isNotNull);
        final snapshotFile = File(handle.preMigrationSnapshotPath!);
        expect(await snapshotFile.exists(), isTrue);
        final snapshotBytes = await snapshotFile.readAsBytes();
        final snapshotSha = dart_crypto.sha256.convert(snapshotBytes).toString();
        expect(snapshotSha, handle.preMigrationSnapshotSha256);

        // 3. Partial failed migration table was rolled back; live DB matches snapshot.
        final tables = await handle.database
            .customSelect("SELECT name FROM sqlite_master WHERE type = 'table';")
            .get();
        final tableNames = tables.map((r) => r.read<String>('name')).toSet();
        expect(tableNames.contains('partial_failed_v2_table'), isFalse);

        // 4. Read and LedgerReplayEngine inspection works cleanly in recovery mode.
        final recoveredSnapshot = await handle.database.readSnapshot();
        final recoveredReceipts =
            await handle.database.select(handle.database.commandReceipts).get();
        assertMatchesOracle(recoveredSnapshot, recoveredReceipts, oracle);

        // 5. All mutating commands MUST fail fast with DomainErrorCode.readOnlyRecovery.
        final guardedService = LedgerCommandService(
          handle.database,
          accessMode: handle.accessMode,
          clock: fixedClock,
        );

        await expectLater(
          guardedService.execute(
            RecordExpenseCommand(
              commandId: 'an05-blocked-exp',
              accountId: 'acc-cash',
              amount: Money.parsePhp('10.00'),
              effectiveLocalDate: LocalDate(2026, 12, 19),
              timezone: tzManila,
            ),
          ),
          throwsA(
            isA<DomainException>().having(
              (e) => e.code,
              'code',
              DomainErrorCode.readOnlyRecovery,
            ),
          ),
        );

        await expectLater(
          guardedService.execute(
            RecordIncomeCommand(
              commandId: 'an05-blocked-inc',
              accountId: 'acc-cash',
              amount: Money.parsePhp('10.00'),
              effectiveLocalDate: LocalDate(2026, 12, 19),
              timezone: tzManila,
            ),
          ),
          throwsA(
            isA<DomainException>().having(
              (e) => e.code,
              'code',
              DomainErrorCode.readOnlyRecovery,
            ),
          ),
        );

        // 6. Direct SQL write is ALSO blocked by SQLite PRAGMA query_only = ON.
        await expectLater(
          handle.database.customStatement(
            "INSERT INTO spending_categories (id, name, is_essential, created_at_utc) "
            "VALUES ('cat-illegal', 'Illegal', 0, '2026-12-19T00:00:00Z');",
          ),
          throwsA(anything),
        );
      } finally {
        await handle.database.close();
      }
    });

    test('migration leaving a foreign-key violation triggers post-migration check failure and read-only recovery', () async {
      final dbPath = p.join(tempDir.path, 'an05_fk_fail.sqlite');
      final initialDb = BadyetDatabase(openBadyetExplicitFileExecutor(File(dbPath)));
      final oracle = await seedRepresentativeLedger(initialDb);
      await initialDb.close();

      final manager = MigrationRecoveryManager(clock: fixedClock);
      final handle = await manager.openWithRecovery(
        dbPath: dbPath,
        targetSchemaVersion: BadyetDatabase.currentSchemaVersion + 1,
        onUpgrade: (BadyetDatabase migratingDb, int from, int to) async {
          // Simulate a buggy migration script that disables FKs and inserts an orphan row.
          await migratingDb.customStatement('PRAGMA foreign_keys = OFF;');
          await migratingDb.customStatement(
            "INSERT INTO cash_effects (id, event_id, account_id, signed_amount_centavos, currency) "
            "VALUES ('ce-bad-mig', 'evt-inc-1', 'missing-account', 100, 'PHP');",
          );
          await migratingDb.customStatement('PRAGMA foreign_keys = ON;');
        },
      );

      try {
        expect(handle.accessMode, DatabaseAccessMode.readOnlyRecovery);
        expect(handle.recoveryReason, contains('foreign_key_check'));

        final recoveredSnapshot = await handle.database.readSnapshot();
        final recoveredReceipts =
            await handle.database.select(handle.database.commandReceipts).get();
        assertMatchesOracle(recoveredSnapshot, recoveredReceipts, oracle);
      } finally {
        await handle.database.close();
      }
    });
  });
}

class _SeededOracle {
  const _SeededOracle({
    required this.snapshot,
    required this.receiptIdsAndFingerprints,
    required this.expectedCashCentavos,
    required this.expectedBankCentavos,
    required this.expectedDecIncomeCentavos,
    required this.expectedDecSpendingCentavos,
  });

  final LedgerSnapshot snapshot;
  final Map<String, String> receiptIdsAndFingerprints;
  final int expectedCashCentavos;
  final int expectedBankCentavos;
  final int expectedDecIncomeCentavos;
  final int expectedDecSpendingCentavos;
}
