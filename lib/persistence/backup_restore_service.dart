import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as dart_crypto;
import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart' as sqlite;

import '../domain/domain.dart';
import '../engines/engines.dart';
import 'badyet_database.dart';
import 'database_connection.dart';

/// Required Slice 1 tables that every valid Bádyet backup snapshot must contain.
const List<String> kRequiredSlice1Tables = <String>[
  'ledger_revisions',
  'command_receipts',
  'financial_accounts',
  'opening_checkpoints',
  'spending_categories',
  'income_sources',
  'ledger_events',
  'cash_effects',
];

/// Additional Slice 2 tables required when `schemaVersion >= 2`.
const List<String> kRequiredSlice2Tables = <String>[
  'liabilities',
  'debt_effects',
  'obligation_templates',
  'obligation_occurrences',
  'payment_applications',
  'reservation_movements',
  'financial_rhythms',
];

/// Additional Slice 3 tables required when `schemaVersion >= 3`.
const List<String> kRequiredSlice3Tables = <String>[
  'savings_funds',
  'savings_targets',
  'funding_movements',
  'account_eligibility_audits',
];

/// Authenticated metadata embedded inside an encrypted Bádyet backup archive.
class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.schemaVersion,
    required this.committedRevision,
    required this.dbSha256,
    required this.createdAtUtc,
  });

  factory BackupManifest.fromJson(Map<String, Object?> json) {
    final formatVersion = json['formatVersion'];
    final schemaVersion = json['schemaVersion'];
    final committedRevision = json['committedRevision'];
    final dbSha256 = json['dbSha256'];
    final createdAtUtc = json['createdAtUtc'];

    if (formatVersion is! int ||
        schemaVersion is! int ||
        committedRevision is! int ||
        dbSha256 is! String ||
        createdAtUtc is! String ||
        dbSha256.isEmpty ||
        createdAtUtc.isEmpty ||
        committedRevision < 0) {
      throw const DomainException(
        DomainErrorCode.invalidBackupArchive,
        'Backup manifest is missing required fields or has invalid types.',
      );
    }

    return BackupManifest(
      formatVersion: formatVersion,
      schemaVersion: schemaVersion,
      committedRevision: committedRevision,
      dbSha256: dbSha256,
      createdAtUtc: createdAtUtc,
    );
  }

  final int formatVersion;
  final int schemaVersion;
  final int committedRevision;
  final String dbSha256;
  final String createdAtUtc;

  Map<String, Object?> toJson() => <String, Object?>{
        'formatVersion': formatVersion,
        'schemaVersion': schemaVersion,
        'committedRevision': committedRevision,
        'dbSha256': dbSha256,
        'createdAtUtc': createdAtUtc,
      };
}

/// Outcome returned after a validated staged restore swaps in the restored database.
class RestoreResult {
  const RestoreResult({
    required this.database,
    required this.manifest,
    required this.replayedAccountCount,
  });

  final BadyetDatabase database;
  final BackupManifest manifest;
  final int replayedAccountCount;
}

/// Consistent encrypted backup and staged validation restore service (AT-13).
///
/// Uses SQLite `VACUUM INTO` for a consistent committed snapshot, `PBKDF2-HMAC-SHA256`
/// key derivation with random 128-bit salt, and `AES-256-GCM` authenticated encryption
/// with random 96-bit nonce and header AAD.
class BackupRestoreService {
  BackupRestoreService({
    this.kdfIterations = defaultKdfIterations,
    this.maxSupportedSchemaVersion = BadyetDatabase.currentSchemaVersion,
    DateTime Function()? clock,
    Random? random,
  })  : _clock = clock ?? _defaultUtcClock,
        _random = random ?? Random.secure() {
    if (kdfIterations < minKdfIterations) {
      throw DomainException(
        DomainErrorCode.invalidInput,
        'kdfIterations ($kdfIterations) must be at least $minKdfIterations.',
      );
    }
  }

  static const String archiveMagic = 'BADYET_BACKUP';
  static const int currentFormatVersion = 1;
  static const String kdfAlgorithmName = 'PBKDF2-HMAC-SHA256';
  static const String cipherAlgorithmName = 'AES-256-GCM';
  static const int defaultKdfIterations = 100000;
  static const int minKdfIterations = 10000;
  static const int _saltBytes = 16;
  static const int _nonceBytes = 12;
  static const int _macBytes = 16;

  final int kdfIterations;
  final int maxSupportedSchemaVersion;
  final DateTime Function() _clock;
  final Random _random;

  static DateTime _defaultUtcClock() => DateTime.now().toUtc();

  /// Exports a consistent committed snapshot of [db] encrypted to [outputPath].
  Future<BackupManifest> exportEncryptedBackup({
    required BadyetDatabase db,
    required String outputPath,
    required String passphrase,
  }) async {
    _validatePassphrase(passphrase);
    if (outputPath.trim().isEmpty) {
      throw const DomainException(
        DomainErrorCode.invalidInput,
        'Backup outputPath cannot be empty.',
      );
    }

    final stagingDir = await Directory.systemTemp.createTemp('badyet_export_');
    try {
      final snapshotPath = p.join(stagingDir.path, 'snapshot.sqlite');
      final escapedPath = snapshotPath.replaceAll("'", "''");

      // Capture a consistent committed snapshot (including all WAL frames).
      await db.customStatement("VACUUM INTO '$escapedPath';");

      // Read schemaVersion and committedRevision directly from the exported snapshot
      // so the manifest matches the exact snapshot bytes atomically.
      late int schemaVersion;
      late int committedRevision;
      final rawDb = sqlite.sqlite3.open(
        snapshotPath,
        mode: sqlite.OpenMode.readOnly,
      );
      try {
        schemaVersion = rawDb.select('PRAGMA user_version;').single.values.first! as int;
        final revRows = rawDb.select(
          'SELECT committed_revision FROM ledger_revisions WHERE id = 1;',
        );
        committedRevision = revRows.single['committed_revision'] as int;
      } finally {
        rawDb.close();
      }

      final dbBytes = await File(snapshotPath).readAsBytes();
      return await packEncryptedDatabaseBytes(
        dbBytes: dbBytes,
        schemaVersion: schemaVersion,
        committedRevision: committedRevision,
        outputPath: outputPath,
        passphrase: passphrase,
      );
    } finally {
      if (await stagingDir.exists()) {
        await stagingDir.delete(recursive: true);
      }
    }
  }

  /// Encrypts raw SQLite snapshot bytes and manifest into the authenticated archive format.
  ///
  /// Used internally by [exportEncryptedBackup] and directly in tests to construct
  /// validly-encrypted archives carrying corrupted or invalid SQLite payloads.
  Future<BackupManifest> packEncryptedDatabaseBytes({
    required Uint8List dbBytes,
    required int schemaVersion,
    required int committedRevision,
    required String outputPath,
    required String passphrase,
    String? overrideDbSha256,
  }) async {
    _validatePassphrase(passphrase);
    final computedSha = dart_crypto.sha256.convert(dbBytes).toString();
    final manifest = BackupManifest(
      formatVersion: currentFormatVersion,
      schemaVersion: schemaVersion,
      committedRevision: committedRevision,
      dbSha256: overrideDbSha256 ?? computedSha,
      createdAtUtc: _clock().toUtc().toIso8601String(),
    );

    final payloadBytes = utf8.encode(
      jsonEncode(<String, Object?>{
        'manifest': manifest.toJson(),
        'dbBase64': base64Encode(dbBytes),
      }),
    );

    final salt = _nextRandomBytes(_saltBytes);
    final nonce = _nextRandomBytes(_nonceBytes);
    final header = _buildAuthenticatedHeader(
      formatVersion: currentFormatVersion,
      kdfIterations: kdfIterations,
      saltBase64: base64Encode(salt),
    );
    final aad = utf8.encode(jsonEncode(header));

    final key = await _deriveKey(
      passphrase: passphrase,
      salt: salt,
      iterations: kdfIterations,
    );
    final cipher = AesGcm.with256bits();
    final secretBox = await cipher.encrypt(
      payloadBytes,
      secretKey: key,
      nonce: nonce,
      aad: aad,
    );

    final envelope = <String, Object?>{
      ...header,
      'cipher': <String, Object?>{
        'algorithm': cipherAlgorithmName,
        'nonceBase64': base64Encode(secretBox.nonce),
        'macBase64': base64Encode(secretBox.mac.bytes),
      },
      'ciphertextBase64': base64Encode(secretBox.cipherText),
    };

    final outputFile = File(outputPath);
    await outputFile.parent.create(recursive: true);
    final tempOut = File(
      '${outputFile.path}.tmp.${_clock().microsecondsSinceEpoch}',
    );
    await tempOut.writeAsString(jsonEncode(envelope), flush: true);
    if (await outputFile.exists()) {
      await outputFile.delete();
    }
    await tempOut.rename(outputFile.path);

    return manifest;
  }

  /// Decrypts, validates in isolation, and atomically swaps a backup into [liveDbPath] (AT-13).
  ///
  /// Any decryption, manifest, hash, SQLite integrity, foreign-key, schema, or replay
  /// failure aborts BEFORE closing or mutating the live database.
  Future<RestoreResult> restoreEncryptedBackup({
    required String archivePath,
    required String liveDbPath,
    required String passphrase,
    required Future<void> Function() closeLiveDb,
    required Future<BadyetDatabase> Function(String path) openDb,
  }) async {
    _validatePassphrase(passphrase);

    final archiveFile = File(archivePath);
    if (!await archiveFile.exists()) {
      throw DomainException(
        DomainErrorCode.invalidBackupArchive,
        'Backup archive not found at "$archivePath".',
      );
    }

    // 1. Parse and validate outer envelope.
    final _ParsedEnvelope envelope;
    try {
      final rawText = await archiveFile.readAsString();
      envelope = _parseEnvelope(rawText);
    } on DomainException {
      rethrow;
    } catch (e) {
      throw DomainException(
        DomainErrorCode.invalidBackupArchive,
        'Backup archive is malformed: $e',
      );
    }

    // 2. Derive key and decrypt with AES-256-GCM + AAD verification.
    final List<int> decryptedBytes;
    try {
      final key = await _deriveKey(
        passphrase: passphrase,
        salt: envelope.salt,
        iterations: envelope.iterations,
      );
      final cipher = AesGcm.with256bits();
      decryptedBytes = await cipher.decrypt(
        SecretBox(
          envelope.ciphertext,
          nonce: envelope.nonce,
          mac: Mac(envelope.mac),
        ),
        secretKey: key,
        aad: envelope.aad,
      );
    } on SecretBoxAuthenticationError {
      throw const DomainException(
        DomainErrorCode.backupDecryptionFailed,
        'Backup decryption failed: wrong passphrase or tampered archive.',
      );
    } catch (e) {
      throw DomainException(
        DomainErrorCode.backupDecryptionFailed,
        'Backup decryption failed: $e',
      );
    }

    // 3. Parse inner payload & verify manifest + raw DB SHA-256.
    final BackupManifest manifest;
    final Uint8List dbBytes;
    try {
      final decoded = jsonDecode(utf8.decode(decryptedBytes));
      if (decoded is! Map<String, Object?>) {
        throw const DomainException(
          DomainErrorCode.invalidBackupArchive,
          'Decrypted backup payload is not a JSON object.',
        );
      }
      final manifestRaw = decoded['manifest'];
      final dbBase64 = decoded['dbBase64'];
      if (manifestRaw is! Map<String, Object?> || dbBase64 is! String) {
        throw const DomainException(
          DomainErrorCode.invalidBackupArchive,
          'Decrypted backup payload is missing manifest or database bytes.',
        );
      }
      manifest = BackupManifest.fromJson(manifestRaw);
      if (manifest.formatVersion != currentFormatVersion) {
        throw DomainException(
          DomainErrorCode.invalidBackupArchive,
          'Unsupported backup manifest formatVersion ${manifest.formatVersion}.',
        );
      }
      dbBytes = Uint8List.fromList(base64Decode(dbBase64));
    } on DomainException {
      rethrow;
    } catch (e) {
      throw DomainException(
        DomainErrorCode.invalidBackupArchive,
        'Decrypted backup payload is corrupted: $e',
      );
    }

    final actualSha = dart_crypto.sha256.convert(dbBytes).toString();
    if (actualSha != manifest.dbSha256) {
      throw DomainException(
        DomainErrorCode.restoreValidationFailed,
        'Backup DB SHA-256 mismatch: expected ${manifest.dbSha256}, got $actualSha.',
      );
    }

    // 4. Stage into isolated temp directory and run full SQLite + replay validation.
    final stageDir = await Directory.systemTemp.createTemp('badyet_restore_');
    try {
      final stagedCleanPath = p.join(stageDir.path, 'staged_clean.sqlite');
      final stagedVerifyPath = p.join(stageDir.path, 'staged_verify.sqlite');
      await File(stagedCleanPath).writeAsBytes(dbBytes, flush: true);

      final replayedAccountCount = await _validateStagedDatabase(
        cleanSnapshotPath: stagedCleanPath,
        verifyCopyPath: stagedVerifyPath,
        manifest: manifest,
      );

      // 5. All staging checks passed! Close live DB and perform rollback-safe swap.
      await closeLiveDb();

      final liveFile = File(liveDbPath);
      await liveFile.parent.create(recursive: true);
      final stamp = _clock().microsecondsSinceEpoch;
      final rollbackMain = File('$liveDbPath.rollback.$stamp');
      final rollbackWal = File('$liveDbPath-wal.rollback.$stamp');
      final rollbackShm = File('$liveDbPath-shm.rollback.$stamp');
      final liveWal = File('$liveDbPath-wal');
      final liveShm = File('$liveDbPath-shm');
      final incomingFile = File('$liveDbPath.incoming.$stamp');

      final hadOriginalMain = await liveFile.exists();
      final hadOriginalWal = await liveWal.exists();
      final hadOriginalShm = await liveShm.exists();

      BadyetDatabase? reopenedDb;
      try {
        // Preserve original live DB and sidecars in rollback paths.
        if (hadOriginalMain) {
          await liveFile.rename(rollbackMain.path);
        }
        if (hadOriginalWal) {
          await liveWal.rename(rollbackWal.path);
        }
        if (hadOriginalShm) {
          await liveShm.rename(rollbackShm.path);
        }

        // Copy clean validated snapshot onto same filesystem and rename into place.
        await File(stagedCleanPath).copy(incomingFile.path);
        await incomingFile.rename(liveFile.path);

        // Reopen and verify live DB reads the restored revision cleanly.
        reopenedDb = await openDb(liveFile.path);
        final reopenedRev = await reopenedDb.readCommittedRevision();
        if (reopenedRev != manifest.committedRevision) {
          throw DomainException(
            DomainErrorCode.restoreValidationFailed,
            'Reopened database revision ($reopenedRev) does not match '
            'restored manifest revision (${manifest.committedRevision}).',
          );
        }

        // Swap succeeded — remove rollback copies.
        await _deleteIfExists(rollbackMain);
        await _deleteIfExists(rollbackWal);
        await _deleteIfExists(rollbackShm);

        return RestoreResult(
          database: reopenedDb,
          manifest: manifest,
          replayedAccountCount: replayedAccountCount,
        );
      } catch (e) {
        // Roll back to untouched original live DB if swap or reopen failed.
        if (reopenedDb != null) {
          try {
            await reopenedDb.close();
          } catch (_) {}
        }
        await _deleteIfExists(incomingFile);
        await _deleteIfExists(liveFile);
        await _deleteIfExists(liveWal);
        await _deleteIfExists(liveShm);

        if (hadOriginalMain && await rollbackMain.exists()) {
          await rollbackMain.rename(liveFile.path);
        }
        if (hadOriginalWal && await rollbackWal.exists()) {
          await rollbackWal.rename(liveWal.path);
        }
        if (hadOriginalShm && await rollbackShm.exists()) {
          await rollbackShm.rename(liveShm.path);
        }

        if (e is DomainException) rethrow;
        throw DomainException(
          DomainErrorCode.restoreValidationFailed,
          'Atomic swap failed and original database was restored: $e',
        );
      }
    } finally {
      if (await stageDir.exists()) {
        await stageDir.delete(recursive: true);
      }
    }
  }

  /// Validates a staged SQLite file for integrity, foreign keys, schema compatibility,
  /// and clean [LedgerReplayEngine] execution.
  Future<int> _validateStagedDatabase({
    required String cleanSnapshotPath,
    required String verifyCopyPath,
    required BackupManifest manifest,
  }) async {
    // Low-level SQLite checks on the clean staged file in read-only mode.
    sqlite.Database? rawDb;
    try {
      rawDb = sqlite.sqlite3.open(
        cleanSnapshotPath,
        mode: sqlite.OpenMode.readOnly,
      );

      final integrityRows = rawDb.select('PRAGMA integrity_check;');
      if (integrityRows.length != 1 ||
          integrityRows.single.values.first != 'ok') {
        throw const DomainException(
          DomainErrorCode.restoreValidationFailed,
          'Staged database failed PRAGMA integrity_check.',
        );
      }

      rawDb.execute('PRAGMA foreign_keys = ON;');
      final fkViolations = rawDb.select('PRAGMA foreign_key_check;');
      if (fkViolations.isNotEmpty) {
        throw DomainException(
          DomainErrorCode.restoreValidationFailed,
          'Staged database has ${fkViolations.length} foreign key violation(s).',
        );
      }

      final userVersion =
          rawDb.select('PRAGMA user_version;').single.values.first! as int;
      if (userVersion <= 0 ||
          userVersion != manifest.schemaVersion ||
          userVersion > maxSupportedSchemaVersion) {
        throw DomainException(
          DomainErrorCode.restoreValidationFailed,
          'Incompatible schema version in staged backup: DB user_version=$userVersion, '
          'manifest=${manifest.schemaVersion}, maxSupported=$maxSupportedSchemaVersion.',
        );
      }

      final tableRows = rawDb.select(
        "SELECT name FROM sqlite_master WHERE type = 'table';",
      );
      final existingTables = tableRows.map((r) => r['name'] as String).toSet();
      for (final requiredTable in kRequiredSlice1Tables) {
        if (!existingTables.contains(requiredTable)) {
          throw DomainException(
            DomainErrorCode.restoreValidationFailed,
            'Staged database is missing required table "$requiredTable".',
          );
        }
      }
      if (userVersion >= 2) {
        for (final requiredTable in kRequiredSlice2Tables) {
          if (!existingTables.contains(requiredTable)) {
            throw DomainException(
              DomainErrorCode.restoreValidationFailed,
              'Staged v2 database is missing required table "$requiredTable".',
            );
          }
        }
      }
      if (userVersion >= 3) {
        for (final requiredTable in kRequiredSlice3Tables) {
          if (!existingTables.contains(requiredTable)) {
            throw DomainException(
              DomainErrorCode.restoreValidationFailed,
              'Staged v3 database is missing required table "$requiredTable".',
            );
          }
        }
      }
    } on DomainException {
      rethrow;
    } catch (e) {
      throw DomainException(
        DomainErrorCode.restoreValidationFailed,
        'Staged SQLite validation failed: $e',
      );
    } finally {
      rawDb?.close();
    }

    // High-level Drift + LedgerReplayEngine verification on a throwaway copy so
    // cleanSnapshotPath bytes remain untouched.
    await File(cleanSnapshotPath).copy(verifyCopyPath);
    final verifyDb = BadyetDatabase(
      openBadyetExplicitFileExecutor(File(verifyCopyPath)),
      readOnly: true,
      schemaVersionOverride: manifest.schemaVersion,
    );
    try {
      final snapshot = await verifyDb.readSnapshot();
      if (snapshot.committedRevision != manifest.committedRevision) {
        throw DomainException(
          DomainErrorCode.restoreValidationFailed,
          'Staged DB revision (${snapshot.committedRevision}) does not match '
          'manifest revision (${manifest.committedRevision}).',
        );
      }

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
      final report = const LedgerReplayEngine().project(snapshot, context);
      return report.accountsById.length;
    } on DomainException catch (e) {
      if (e.code == DomainErrorCode.restoreValidationFailed) rethrow;
      throw DomainException(
        DomainErrorCode.restoreValidationFailed,
        'Staged replay validation failed: ${e.message}',
      );
    } catch (e) {
      throw DomainException(
        DomainErrorCode.restoreValidationFailed,
        'Staged replay validation failed: $e',
      );
    } finally {
      await verifyDb.close();
    }
  }

  Map<String, Object?> _buildAuthenticatedHeader({
    required int formatVersion,
    required int kdfIterations,
    required String saltBase64,
  }) {
    return <String, Object?>{
      'magic': archiveMagic,
      'formatVersion': formatVersion,
      'kdf': <String, Object?>{
        'algorithm': kdfAlgorithmName,
        'iterations': kdfIterations,
        'saltBase64': saltBase64,
      },
      'cipherAlgorithm': cipherAlgorithmName,
    };
  }

  _ParsedEnvelope _parseEnvelope(String rawText) {
    final decoded = jsonDecode(rawText);
    if (decoded is! Map<String, Object?>) {
      throw const DomainException(
        DomainErrorCode.invalidBackupArchive,
        'Backup archive root must be a JSON object.',
      );
    }

    final magic = decoded['magic'];
    final formatVersion = decoded['formatVersion'];
    final kdf = decoded['kdf'];
    final cipherAlgorithm = decoded['cipherAlgorithm'];
    final cipher = decoded['cipher'];
    final ciphertextBase64 = decoded['ciphertextBase64'];

    if (magic != archiveMagic) {
      throw const DomainException(
        DomainErrorCode.invalidBackupArchive,
        'Invalid backup archive magic header.',
      );
    }
    if (formatVersion != currentFormatVersion) {
      throw DomainException(
        DomainErrorCode.invalidBackupArchive,
        'Unsupported backup archive formatVersion: $formatVersion.',
      );
    }
    if (kdf is! Map<String, Object?> ||
        cipher is! Map<String, Object?> ||
        cipherAlgorithm != cipherAlgorithmName ||
        ciphertextBase64 is! String) {
      throw const DomainException(
        DomainErrorCode.invalidBackupArchive,
        'Backup archive envelope is missing cryptographic metadata.',
      );
    }

    final kdfAlgo = kdf['algorithm'];
    final iterations = kdf['iterations'];
    final saltBase64 = kdf['saltBase64'];
    final cipherAlgo = cipher['algorithm'];
    final nonceBase64 = cipher['nonceBase64'];
    final macBase64 = cipher['macBase64'];

    if (kdfAlgo != kdfAlgorithmName ||
        iterations is! int ||
        iterations < minKdfIterations ||
        saltBase64 is! String ||
        cipherAlgo != cipherAlgorithmName ||
        nonceBase64 is! String ||
        macBase64 is! String) {
      throw const DomainException(
        DomainErrorCode.invalidBackupArchive,
        'Unsupported or invalid KDF/cipher parameters in backup archive.',
      );
    }

    final salt = base64Decode(saltBase64);
    final nonce = base64Decode(nonceBase64);
    final mac = base64Decode(macBase64);
    final ciphertext = base64Decode(ciphertextBase64);

    if (salt.length != _saltBytes ||
        nonce.length != _nonceBytes ||
        mac.length != _macBytes ||
        ciphertext.isEmpty) {
      throw const DomainException(
        DomainErrorCode.invalidBackupArchive,
        'Invalid salt, nonce, MAC, or ciphertext length in backup archive.',
      );
    }

    final header = _buildAuthenticatedHeader(
      formatVersion: formatVersion as int,
      kdfIterations: iterations,
      saltBase64: saltBase64,
    );
    final aad = utf8.encode(jsonEncode(header));

    return _ParsedEnvelope(
      iterations: iterations,
      salt: salt,
      nonce: nonce,
      mac: mac,
      ciphertext: ciphertext,
      aad: aad,
    );
  }

  Future<SecretKey> _deriveKey({
    required String passphrase,
    required List<int> salt,
    required int iterations,
  }) {
    final kdf = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    return kdf.deriveKeyFromPassword(
      password: passphrase,
      nonce: salt,
    );
  }

  Uint8List _nextRandomBytes(int length) {
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = _random.nextInt(256);
    }
    return bytes;
  }

  void _validatePassphrase(String passphrase) {
    if (passphrase.isEmpty) {
      throw const DomainException(
        DomainErrorCode.invalidInput,
        'Backup passphrase cannot be empty.',
      );
    }
  }

  Future<void> _deleteIfExists(File file) async {
    if (await file.exists()) {
      await file.delete();
    }
  }
}

class _ParsedEnvelope {
  const _ParsedEnvelope({
    required this.iterations,
    required this.salt,
    required this.nonce,
    required this.mac,
    required this.ciphertext,
    required this.aad,
  });

  final int iterations;
  final List<int> salt;
  final List<int> nonce;
  final List<int> mac;
  final List<int> ciphertext;
  final List<int> aad;
}
