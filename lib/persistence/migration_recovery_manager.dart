import 'dart:io';

import 'package:crypto/crypto.dart' as dart_crypto;
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../domain/domain.dart';
import '../engines/engines.dart';
import 'badyet_database.dart';
import 'database_connection.dart';

/// Custom migration callback executed when an existing database upgrades from
/// [fromVersion] to [toVersion].
typedef SchemaUpgradeStep = Future<void> Function(
  BadyetDatabase db,
  int fromVersion,
  int toVersion,
);

/// Managed database handle returned by [MigrationRecoveryManager.openWithRecovery].
class ManagedDatabaseHandle {
  const ManagedDatabaseHandle({
    required this.database,
    required this.accessMode,
    this.preMigrationSnapshotPath,
    this.preMigrationSnapshotSha256,
    this.recoveryReason,
  });

  final BadyetDatabase database;
  final DatabaseAccessMode accessMode;
  final String? preMigrationSnapshotPath;
  final String? preMigrationSnapshotSha256;
  final String? recoveryReason;

  bool get isReadOnlyRecovery =>
      accessMode == DatabaseAccessMode.readOnlyRecovery;
}

/// Non-destructive schema migration and read-only recovery manager (AN-05).
///
/// Before executing any schema upgrade (`from < to`), writes a verified consistent
/// pre-migration snapshot via SQLite `VACUUM INTO`. If the upgrade or post-migration
/// integrity/FK/replay verification fails, preserves the untouched pre-migration
/// snapshot, restores the source DB from that snapshot, and opens the database in
/// [DatabaseAccessMode.readOnlyRecovery] (`PRAGMA query_only = ON`).
class MigrationRecoveryManager {
  MigrationRecoveryManager({
    DateTime Function()? clock,
  }) : _clock = clock ?? _defaultUtcClock;

  final DateTime Function() _clock;

  static DateTime _defaultUtcClock() => DateTime.now().toUtc();

  /// Opens [dbPath] with pre-migration snapshot protection and automatic fallback
  /// into [DatabaseAccessMode.readOnlyRecovery] on migration or integrity failure.
  Future<ManagedDatabaseHandle> openWithRecovery({
    required String dbPath,
    int targetSchemaVersion = BadyetDatabase.currentSchemaVersion,
    SchemaUpgradeStep? onUpgrade,
    String? snapshotDirectoryPath,
  }) async {
    final dbFile = File(dbPath);
    await dbFile.parent.create(recursive: true);

    // Fresh database creation path (no existing file on disk).
    if (!await dbFile.exists()) {
      final freshDb = BadyetDatabase(openBadyetExplicitFileExecutor(dbFile));
      await freshDb.readCommittedRevision();
      await _verifyLiveDatabaseIntegrity(freshDb);
      return ManagedDatabaseHandle(
        database: freshDb,
        accessMode: DatabaseAccessMode.readWrite,
      );
    }

    // Inspect existing database schema version without mutating it.
    final int existingVersion;
    try {
      existingVersion = _readUserVersionReadOnly(dbPath);
    } catch (e) {
      // Unopenable file: cannot open in Drift safely, throw typed failure.
      throw DomainException(
        DomainErrorCode.restoreValidationFailed,
        'Existing database at "$dbPath" could not be inspected: $e',
      );
    }

    // Newer-than-supported schema version -> never write, enter read-only recovery.
    if (existingVersion > targetSchemaVersion) {
      final roDb = BadyetDatabase(
        openBadyetExplicitFileExecutor(dbFile),
        readOnly: true,
        schemaVersionOverride: existingVersion,
      );
      return ManagedDatabaseHandle(
        database: roDb,
        accessMode: DatabaseAccessMode.readOnlyRecovery,
        recoveryReason:
            'Database schemaVersion ($existingVersion) exceeds supported version ($targetSchemaVersion).',
      );
    }

    // No upgrade needed: verify integrity/FKs and open read-write, or fall back to read-only recovery.
    if (existingVersion == targetSchemaVersion || existingVersion == 0) {
      final db = BadyetDatabase(
        openBadyetExplicitFileExecutor(dbFile),
        schemaVersionOverride: existingVersion == 0 ? targetSchemaVersion : existingVersion,
      );
      try {
        await db.readCommittedRevision();
        await _verifyLiveDatabaseIntegrity(db);
        return ManagedDatabaseHandle(
          database: db,
          accessMode: DatabaseAccessMode.readWrite,
        );
      } catch (e) {
        await _safeClose(db);
        final roDb = BadyetDatabase(
          openBadyetExplicitFileExecutor(dbFile),
          readOnly: true,
          schemaVersionOverride: existingVersion == 0 ? targetSchemaVersion : existingVersion,
        );
        return ManagedDatabaseHandle(
          database: roDb,
          accessMode: DatabaseAccessMode.readOnlyRecovery,
          recoveryReason: 'Database integrity check failed on open: $e',
        );
      }
    }

    // Upgrade path: existingVersion < targetSchemaVersion.
    // Step 1: Create verified pre-migration snapshot BEFORE touching the source DB.
    final snapshotDir = Directory(
      snapshotDirectoryPath ?? p.join(dbFile.parent.path, 'migration_snapshots'),
    );
    await snapshotDir.create(recursive: true);
    final stamp = _clock().toUtc().microsecondsSinceEpoch;
    final snapshotPath = p.join(
      snapshotDir.path,
      'pre_migration_v${existingVersion}_to_v${targetSchemaVersion}_$stamp.sqlite',
    );

    final snapshotSha256 = _createVerifiedPreMigrationSnapshot(
      sourceDbPath: dbPath,
      snapshotPath: snapshotPath,
    );

    // Step 2: Attempt migration & post-migration integrity/FK/replay verification.
    final migratingDb = BadyetDatabase(
      openBadyetExplicitFileExecutor(dbFile),
      schemaVersionOverride:
          targetSchemaVersion <= BadyetDatabase.currentSchemaVersion
              ? targetSchemaVersion
              : null,
    );
    try {
      await migratingDb.readCommittedRevision();
      if (onUpgrade != null) {
        await onUpgrade(migratingDb, existingVersion, targetSchemaVersion);
      }
      await _verifyLiveDatabaseIntegrity(migratingDb);
      await _verifyCleanReplay(migratingDb);

      return ManagedDatabaseHandle(
        database: migratingDb,
        accessMode: DatabaseAccessMode.readWrite,
        preMigrationSnapshotPath: snapshotPath,
        preMigrationSnapshotSha256: snapshotSha256,
      );
    } catch (migrationError) {
      // Step 3 (AN-05): Abort, close failed handle, preserve pre-migration snapshot
      // untouched, restore source DB from snapshot, and enter read-only recovery mode.
      await _safeClose(migratingDb);

      await _restoreSourceFromSnapshot(
        liveDbPath: dbPath,
        snapshotPath: snapshotPath,
        expectedSha256: snapshotSha256,
      );

      final recoveryDb = BadyetDatabase(
        openBadyetExplicitFileExecutor(File(dbPath)),
        readOnly: true,
        schemaVersionOverride: existingVersion,
      );
      // Force beforeOpen so PRAGMA foreign_keys = ON & PRAGMA query_only = ON activate immediately.
      await recoveryDb.readCommittedRevision();

      return ManagedDatabaseHandle(
        database: recoveryDb,
        accessMode: DatabaseAccessMode.readOnlyRecovery,
        preMigrationSnapshotPath: snapshotPath,
        preMigrationSnapshotSha256: snapshotSha256,
        recoveryReason:
            'Migration v$existingVersion -> v$targetSchemaVersion failed: $migrationError',
      );
    }
  }

  int _readUserVersionReadOnly(String dbPath) {
    final raw = sqlite.sqlite3.open(dbPath, mode: sqlite.OpenMode.readOnly);
    try {
      return raw.select('PRAGMA user_version;').single.values.first! as int;
    } finally {
      raw.close();
    }
  }

  /// Creates a consistent pre-migration snapshot via `VACUUM INTO`, verifies its
  /// `PRAGMA integrity_check`, and returns its SHA-256 digest.
  String _createVerifiedPreMigrationSnapshot({
    required String sourceDbPath,
    required String snapshotPath,
  }) {
    final escapedSnapshotPath = snapshotPath.replaceAll("'", "''");
    final raw = sqlite.sqlite3.open(sourceDbPath);
    try {
      raw.execute("VACUUM INTO '$escapedSnapshotPath';");
    } finally {
      raw.close();
    }

    final verifyRaw = sqlite.sqlite3.open(
      snapshotPath,
      mode: sqlite.OpenMode.readOnly,
    );
    try {
      final integrity = verifyRaw.select('PRAGMA integrity_check;');
      if (integrity.length != 1 || integrity.single.values.first != 'ok') {
        throw const DomainException(
          DomainErrorCode.restoreValidationFailed,
          'Pre-migration snapshot failed PRAGMA integrity_check.',
        );
      }
    } finally {
      verifyRaw.close();
    }

    final bytes = File(snapshotPath).readAsBytesSync();
    return dart_crypto.sha256.convert(bytes).toString();
  }

  Future<void> _verifyLiveDatabaseIntegrity(BadyetDatabase db) async {
    final integrityRows = await db.customSelect('PRAGMA integrity_check;').get();
    if (integrityRows.length != 1 ||
        integrityRows.single.data.values.first != 'ok') {
      throw const DomainException(
        DomainErrorCode.restoreValidationFailed,
        'Post-migration PRAGMA integrity_check failed.',
      );
    }

    final fkRows = await db.customSelect('PRAGMA foreign_key_check;').get();
    if (fkRows.isNotEmpty) {
      throw DomainException(
        DomainErrorCode.restoreValidationFailed,
        'Post-migration PRAGMA foreign_key_check found ${fkRows.length} violation(s).',
      );
    }
  }

  Future<void> _verifyCleanReplay(BadyetDatabase db) async {
    final snapshot = await db.readSnapshot();
    final now = _clock().toUtc();
    final evalDate = LocalDate(now.year, now.month, now.day);
    final context = ProjectionContext(
      evaluationDate: evalDate,
      timezone: 'UTC',
      window: LocalDateWindow(
        startInclusive: evalDate,
        endInclusive: evalDate,
      ),
      committedRevision: snapshot.committedRevision,
    );
    const LedgerReplayEngine().project(snapshot, context);
  }

  Future<void> _restoreSourceFromSnapshot({
    required String liveDbPath,
    required String snapshotPath,
    required String expectedSha256,
  }) async {
    final snapshotFile = File(snapshotPath);
    final snapshotBytes = await snapshotFile.readAsBytes();
    final actualSnapshotSha = dart_crypto.sha256.convert(snapshotBytes).toString();
    if (actualSnapshotSha != expectedSha256) {
      throw DomainException(
        DomainErrorCode.restoreValidationFailed,
        'Pre-migration snapshot hash changed unexpectedly.',
      );
    }

    // Remove mutated live DB and stale WAL/SHM sidecars, then copy untouched snapshot back.
    for (final path in <String>[liveDbPath, '$liveDbPath-wal', '$liveDbPath-shm']) {
      final f = File(path);
      if (await f.exists()) {
        await f.delete();
      }
    }

    final tempRestore = File('$liveDbPath.recovering.${_clock().microsecondsSinceEpoch}');
    await snapshotFile.copy(tempRestore.path);
    await tempRestore.rename(liveDbPath);
  }

  Future<void> _safeClose(BadyetDatabase db) async {
    try {
      await db.close();
    } catch (_) {}
  }
}
