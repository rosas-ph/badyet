// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'badyet_database.dart';

// ignore_for_file: type=lint
class $LedgerRevisionsTable extends LedgerRevisions
    with TableInfo<$LedgerRevisionsTable, LedgerRevision> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerRevisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _committedRevisionMeta = const VerificationMeta(
    'committedRevision',
  );
  @override
  late final GeneratedColumn<int> committedRevision = GeneratedColumn<int>(
    'committed_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<String> updatedAtUtc = GeneratedColumn<String>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, committedRevision, updatedAtUtc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerRevision> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('committed_revision')) {
      context.handle(
        _committedRevisionMeta,
        committedRevision.isAcceptableOrUnknown(
          data['committed_revision']!,
          _committedRevisionMeta,
        ),
      );
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerRevision map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerRevision(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      committedRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}committed_revision'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_at_utc'],
      )!,
    );
  }

  @override
  $LedgerRevisionsTable createAlias(String alias) {
    return $LedgerRevisionsTable(attachedDatabase, alias);
  }
}

class LedgerRevision extends DataClass implements Insertable<LedgerRevision> {
  final int id;
  final int committedRevision;
  final String updatedAtUtc;
  const LedgerRevision({
    required this.id,
    required this.committedRevision,
    required this.updatedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['committed_revision'] = Variable<int>(committedRevision);
    map['updated_at_utc'] = Variable<String>(updatedAtUtc);
    return map;
  }

  LedgerRevisionsCompanion toCompanion(bool nullToAbsent) {
    return LedgerRevisionsCompanion(
      id: Value(id),
      committedRevision: Value(committedRevision),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory LedgerRevision.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerRevision(
      id: serializer.fromJson<int>(json['id']),
      committedRevision: serializer.fromJson<int>(json['committedRevision']),
      updatedAtUtc: serializer.fromJson<String>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'committedRevision': serializer.toJson<int>(committedRevision),
      'updatedAtUtc': serializer.toJson<String>(updatedAtUtc),
    };
  }

  LedgerRevision copyWith({
    int? id,
    int? committedRevision,
    String? updatedAtUtc,
  }) => LedgerRevision(
    id: id ?? this.id,
    committedRevision: committedRevision ?? this.committedRevision,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
  );
  LedgerRevision copyWithCompanion(LedgerRevisionsCompanion data) {
    return LedgerRevision(
      id: data.id.present ? data.id.value : this.id,
      committedRevision: data.committedRevision.present
          ? data.committedRevision.value
          : this.committedRevision,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerRevision(')
          ..write('id: $id, ')
          ..write('committedRevision: $committedRevision, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, committedRevision, updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerRevision &&
          other.id == this.id &&
          other.committedRevision == this.committedRevision &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class LedgerRevisionsCompanion extends UpdateCompanion<LedgerRevision> {
  final Value<int> id;
  final Value<int> committedRevision;
  final Value<String> updatedAtUtc;
  const LedgerRevisionsCompanion({
    this.id = const Value.absent(),
    this.committedRevision = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
  });
  LedgerRevisionsCompanion.insert({
    this.id = const Value.absent(),
    this.committedRevision = const Value.absent(),
    required String updatedAtUtc,
  }) : updatedAtUtc = Value(updatedAtUtc);
  static Insertable<LedgerRevision> custom({
    Expression<int>? id,
    Expression<int>? committedRevision,
    Expression<String>? updatedAtUtc,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (committedRevision != null) 'committed_revision': committedRevision,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
    });
  }

  LedgerRevisionsCompanion copyWith({
    Value<int>? id,
    Value<int>? committedRevision,
    Value<String>? updatedAtUtc,
  }) {
    return LedgerRevisionsCompanion(
      id: id ?? this.id,
      committedRevision: committedRevision ?? this.committedRevision,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (committedRevision.present) {
      map['committed_revision'] = Variable<int>(committedRevision.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<String>(updatedAtUtc.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('committedRevision: $committedRevision, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }
}

class $CommandReceiptsTable extends CommandReceipts
    with TableInfo<$CommandReceiptsTable, CommandReceipt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommandReceiptsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _commandIdMeta = const VerificationMeta(
    'commandId',
  );
  @override
  late final GeneratedColumn<String> commandId = GeneratedColumn<String>(
    'command_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commandTypeMeta = const VerificationMeta(
    'commandType',
  );
  @override
  late final GeneratedColumn<String> commandType = GeneratedColumn<String>(
    'command_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadFingerprintMeta =
      const VerificationMeta('payloadFingerprint');
  @override
  late final GeneratedColumn<String> payloadFingerprint =
      GeneratedColumn<String>(
        'payload_fingerprint',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _resultJsonMeta = const VerificationMeta(
    'resultJson',
  );
  @override
  late final GeneratedColumn<String> resultJson = GeneratedColumn<String>(
    'result_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _committedRevisionMeta = const VerificationMeta(
    'committedRevision',
  );
  @override
  late final GeneratedColumn<int> committedRevision = GeneratedColumn<int>(
    'committed_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    commandId,
    commandType,
    payloadFingerprint,
    resultJson,
    committedRevision,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'command_receipts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommandReceipt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('command_id')) {
      context.handle(
        _commandIdMeta,
        commandId.isAcceptableOrUnknown(data['command_id']!, _commandIdMeta),
      );
    } else if (isInserting) {
      context.missing(_commandIdMeta);
    }
    if (data.containsKey('command_type')) {
      context.handle(
        _commandTypeMeta,
        commandType.isAcceptableOrUnknown(
          data['command_type']!,
          _commandTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_commandTypeMeta);
    }
    if (data.containsKey('payload_fingerprint')) {
      context.handle(
        _payloadFingerprintMeta,
        payloadFingerprint.isAcceptableOrUnknown(
          data['payload_fingerprint']!,
          _payloadFingerprintMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadFingerprintMeta);
    }
    if (data.containsKey('result_json')) {
      context.handle(
        _resultJsonMeta,
        resultJson.isAcceptableOrUnknown(data['result_json']!, _resultJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_resultJsonMeta);
    }
    if (data.containsKey('committed_revision')) {
      context.handle(
        _committedRevisionMeta,
        committedRevision.isAcceptableOrUnknown(
          data['committed_revision']!,
          _committedRevisionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_committedRevisionMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {commandId};
  @override
  CommandReceipt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommandReceipt(
      commandId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}command_id'],
      )!,
      commandType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}command_type'],
      )!,
      payloadFingerprint: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_fingerprint'],
      )!,
      resultJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}result_json'],
      )!,
      committedRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}committed_revision'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $CommandReceiptsTable createAlias(String alias) {
    return $CommandReceiptsTable(attachedDatabase, alias);
  }
}

class CommandReceipt extends DataClass implements Insertable<CommandReceipt> {
  final String commandId;
  final String commandType;
  final String payloadFingerprint;
  final String resultJson;
  final int committedRevision;
  final String createdAtUtc;
  const CommandReceipt({
    required this.commandId,
    required this.commandType,
    required this.payloadFingerprint,
    required this.resultJson,
    required this.committedRevision,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['command_id'] = Variable<String>(commandId);
    map['command_type'] = Variable<String>(commandType);
    map['payload_fingerprint'] = Variable<String>(payloadFingerprint);
    map['result_json'] = Variable<String>(resultJson);
    map['committed_revision'] = Variable<int>(committedRevision);
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  CommandReceiptsCompanion toCompanion(bool nullToAbsent) {
    return CommandReceiptsCompanion(
      commandId: Value(commandId),
      commandType: Value(commandType),
      payloadFingerprint: Value(payloadFingerprint),
      resultJson: Value(resultJson),
      committedRevision: Value(committedRevision),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory CommandReceipt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommandReceipt(
      commandId: serializer.fromJson<String>(json['commandId']),
      commandType: serializer.fromJson<String>(json['commandType']),
      payloadFingerprint: serializer.fromJson<String>(
        json['payloadFingerprint'],
      ),
      resultJson: serializer.fromJson<String>(json['resultJson']),
      committedRevision: serializer.fromJson<int>(json['committedRevision']),
      createdAtUtc: serializer.fromJson<String>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'commandId': serializer.toJson<String>(commandId),
      'commandType': serializer.toJson<String>(commandType),
      'payloadFingerprint': serializer.toJson<String>(payloadFingerprint),
      'resultJson': serializer.toJson<String>(resultJson),
      'committedRevision': serializer.toJson<int>(committedRevision),
      'createdAtUtc': serializer.toJson<String>(createdAtUtc),
    };
  }

  CommandReceipt copyWith({
    String? commandId,
    String? commandType,
    String? payloadFingerprint,
    String? resultJson,
    int? committedRevision,
    String? createdAtUtc,
  }) => CommandReceipt(
    commandId: commandId ?? this.commandId,
    commandType: commandType ?? this.commandType,
    payloadFingerprint: payloadFingerprint ?? this.payloadFingerprint,
    resultJson: resultJson ?? this.resultJson,
    committedRevision: committedRevision ?? this.committedRevision,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  CommandReceipt copyWithCompanion(CommandReceiptsCompanion data) {
    return CommandReceipt(
      commandId: data.commandId.present ? data.commandId.value : this.commandId,
      commandType: data.commandType.present
          ? data.commandType.value
          : this.commandType,
      payloadFingerprint: data.payloadFingerprint.present
          ? data.payloadFingerprint.value
          : this.payloadFingerprint,
      resultJson: data.resultJson.present
          ? data.resultJson.value
          : this.resultJson,
      committedRevision: data.committedRevision.present
          ? data.committedRevision.value
          : this.committedRevision,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommandReceipt(')
          ..write('commandId: $commandId, ')
          ..write('commandType: $commandType, ')
          ..write('payloadFingerprint: $payloadFingerprint, ')
          ..write('resultJson: $resultJson, ')
          ..write('committedRevision: $committedRevision, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    commandId,
    commandType,
    payloadFingerprint,
    resultJson,
    committedRevision,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommandReceipt &&
          other.commandId == this.commandId &&
          other.commandType == this.commandType &&
          other.payloadFingerprint == this.payloadFingerprint &&
          other.resultJson == this.resultJson &&
          other.committedRevision == this.committedRevision &&
          other.createdAtUtc == this.createdAtUtc);
}

class CommandReceiptsCompanion extends UpdateCompanion<CommandReceipt> {
  final Value<String> commandId;
  final Value<String> commandType;
  final Value<String> payloadFingerprint;
  final Value<String> resultJson;
  final Value<int> committedRevision;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const CommandReceiptsCompanion({
    this.commandId = const Value.absent(),
    this.commandType = const Value.absent(),
    this.payloadFingerprint = const Value.absent(),
    this.resultJson = const Value.absent(),
    this.committedRevision = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CommandReceiptsCompanion.insert({
    required String commandId,
    required String commandType,
    required String payloadFingerprint,
    required String resultJson,
    required int committedRevision,
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : commandId = Value(commandId),
       commandType = Value(commandType),
       payloadFingerprint = Value(payloadFingerprint),
       resultJson = Value(resultJson),
       committedRevision = Value(committedRevision),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<CommandReceipt> custom({
    Expression<String>? commandId,
    Expression<String>? commandType,
    Expression<String>? payloadFingerprint,
    Expression<String>? resultJson,
    Expression<int>? committedRevision,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (commandId != null) 'command_id': commandId,
      if (commandType != null) 'command_type': commandType,
      if (payloadFingerprint != null) 'payload_fingerprint': payloadFingerprint,
      if (resultJson != null) 'result_json': resultJson,
      if (committedRevision != null) 'committed_revision': committedRevision,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CommandReceiptsCompanion copyWith({
    Value<String>? commandId,
    Value<String>? commandType,
    Value<String>? payloadFingerprint,
    Value<String>? resultJson,
    Value<int>? committedRevision,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return CommandReceiptsCompanion(
      commandId: commandId ?? this.commandId,
      commandType: commandType ?? this.commandType,
      payloadFingerprint: payloadFingerprint ?? this.payloadFingerprint,
      resultJson: resultJson ?? this.resultJson,
      committedRevision: committedRevision ?? this.committedRevision,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (commandId.present) {
      map['command_id'] = Variable<String>(commandId.value);
    }
    if (commandType.present) {
      map['command_type'] = Variable<String>(commandType.value);
    }
    if (payloadFingerprint.present) {
      map['payload_fingerprint'] = Variable<String>(payloadFingerprint.value);
    }
    if (resultJson.present) {
      map['result_json'] = Variable<String>(resultJson.value);
    }
    if (committedRevision.present) {
      map['committed_revision'] = Variable<int>(committedRevision.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommandReceiptsCompanion(')
          ..write('commandId: $commandId, ')
          ..write('commandType: $commandType, ')
          ..write('payloadFingerprint: $payloadFingerprint, ')
          ..write('resultJson: $resultJson, ')
          ..write('committedRevision: $committedRevision, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FinancialAccountsTable extends FinancialAccounts
    with TableInfo<$FinancialAccountsTable, FinancialAccount> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FinancialAccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountTypeMeta = const VerificationMeta(
    'accountType',
  );
  @override
  late final GeneratedColumn<String> accountType = GeneratedColumn<String>(
    'account_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isEligibleMeta = const VerificationMeta(
    'isEligible',
  );
  @override
  late final GeneratedColumn<bool> isEligible = GeneratedColumn<bool>(
    'is_eligible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_eligible" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _archivedAtUtcMeta = const VerificationMeta(
    'archivedAtUtc',
  );
  @override
  late final GeneratedColumn<String> archivedAtUtc = GeneratedColumn<String>(
    'archived_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    accountType,
    isEligible,
    archivedAtUtc,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'financial_accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<FinancialAccount> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('account_type')) {
      context.handle(
        _accountTypeMeta,
        accountType.isAcceptableOrUnknown(
          data['account_type']!,
          _accountTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountTypeMeta);
    }
    if (data.containsKey('is_eligible')) {
      context.handle(
        _isEligibleMeta,
        isEligible.isAcceptableOrUnknown(data['is_eligible']!, _isEligibleMeta),
      );
    }
    if (data.containsKey('archived_at_utc')) {
      context.handle(
        _archivedAtUtcMeta,
        archivedAtUtc.isAcceptableOrUnknown(
          data['archived_at_utc']!,
          _archivedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FinancialAccount map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinancialAccount(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      accountType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_type'],
      )!,
      isEligible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_eligible'],
      )!,
      archivedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at_utc'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $FinancialAccountsTable createAlias(String alias) {
    return $FinancialAccountsTable(attachedDatabase, alias);
  }
}

class FinancialAccount extends DataClass
    implements Insertable<FinancialAccount> {
  final String id;
  final String name;
  final String accountType;
  final bool isEligible;
  final String? archivedAtUtc;
  final String createdAtUtc;
  const FinancialAccount({
    required this.id,
    required this.name,
    required this.accountType,
    required this.isEligible,
    this.archivedAtUtc,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['account_type'] = Variable<String>(accountType);
    map['is_eligible'] = Variable<bool>(isEligible);
    if (!nullToAbsent || archivedAtUtc != null) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc);
    }
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  FinancialAccountsCompanion toCompanion(bool nullToAbsent) {
    return FinancialAccountsCompanion(
      id: Value(id),
      name: Value(name),
      accountType: Value(accountType),
      isEligible: Value(isEligible),
      archivedAtUtc: archivedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAtUtc),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory FinancialAccount.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinancialAccount(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      accountType: serializer.fromJson<String>(json['accountType']),
      isEligible: serializer.fromJson<bool>(json['isEligible']),
      archivedAtUtc: serializer.fromJson<String?>(json['archivedAtUtc']),
      createdAtUtc: serializer.fromJson<String>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'accountType': serializer.toJson<String>(accountType),
      'isEligible': serializer.toJson<bool>(isEligible),
      'archivedAtUtc': serializer.toJson<String?>(archivedAtUtc),
      'createdAtUtc': serializer.toJson<String>(createdAtUtc),
    };
  }

  FinancialAccount copyWith({
    String? id,
    String? name,
    String? accountType,
    bool? isEligible,
    Value<String?> archivedAtUtc = const Value.absent(),
    String? createdAtUtc,
  }) => FinancialAccount(
    id: id ?? this.id,
    name: name ?? this.name,
    accountType: accountType ?? this.accountType,
    isEligible: isEligible ?? this.isEligible,
    archivedAtUtc: archivedAtUtc.present
        ? archivedAtUtc.value
        : this.archivedAtUtc,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  FinancialAccount copyWithCompanion(FinancialAccountsCompanion data) {
    return FinancialAccount(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      accountType: data.accountType.present
          ? data.accountType.value
          : this.accountType,
      isEligible: data.isEligible.present
          ? data.isEligible.value
          : this.isEligible,
      archivedAtUtc: data.archivedAtUtc.present
          ? data.archivedAtUtc.value
          : this.archivedAtUtc,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinancialAccount(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('accountType: $accountType, ')
          ..write('isEligible: $isEligible, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    accountType,
    isEligible,
    archivedAtUtc,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinancialAccount &&
          other.id == this.id &&
          other.name == this.name &&
          other.accountType == this.accountType &&
          other.isEligible == this.isEligible &&
          other.archivedAtUtc == this.archivedAtUtc &&
          other.createdAtUtc == this.createdAtUtc);
}

class FinancialAccountsCompanion extends UpdateCompanion<FinancialAccount> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> accountType;
  final Value<bool> isEligible;
  final Value<String?> archivedAtUtc;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const FinancialAccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.accountType = const Value.absent(),
    this.isEligible = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FinancialAccountsCompanion.insert({
    required String id,
    required String name,
    required String accountType,
    this.isEligible = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       accountType = Value(accountType),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<FinancialAccount> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? accountType,
    Expression<bool>? isEligible,
    Expression<String>? archivedAtUtc,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (accountType != null) 'account_type': accountType,
      if (isEligible != null) 'is_eligible': isEligible,
      if (archivedAtUtc != null) 'archived_at_utc': archivedAtUtc,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FinancialAccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? accountType,
    Value<bool>? isEligible,
    Value<String?>? archivedAtUtc,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return FinancialAccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      accountType: accountType ?? this.accountType,
      isEligible: isEligible ?? this.isEligible,
      archivedAtUtc: archivedAtUtc ?? this.archivedAtUtc,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (accountType.present) {
      map['account_type'] = Variable<String>(accountType.value);
    }
    if (isEligible.present) {
      map['is_eligible'] = Variable<bool>(isEligible.value);
    }
    if (archivedAtUtc.present) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinancialAccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('accountType: $accountType, ')
          ..write('isEligible: $isEligible, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OpeningCheckpointsTable extends OpeningCheckpoints
    with TableInfo<$OpeningCheckpointsTable, OpeningCheckpoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OpeningCheckpointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES financial_accounts (id)',
    ),
  );
  static const VerificationMeta _amountCentavosMeta = const VerificationMeta(
    'amountCentavos',
  );
  @override
  late final GeneratedColumn<int> amountCentavos = GeneratedColumn<int>(
    'amount_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PHP'),
  );
  static const VerificationMeta _effectiveLocalDateMeta =
      const VerificationMeta('effectiveLocalDate');
  @override
  late final GeneratedColumn<String> effectiveLocalDate =
      GeneratedColumn<String>(
        'effective_local_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commandIdMeta = const VerificationMeta(
    'commandId',
  );
  @override
  late final GeneratedColumn<String> commandId = GeneratedColumn<String>(
    'command_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES command_receipts (command_id)',
    ),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    amountCentavos,
    currency,
    effectiveLocalDate,
    timezone,
    commandId,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'opening_checkpoints';
  @override
  VerificationContext validateIntegrity(
    Insertable<OpeningCheckpoint> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('amount_centavos')) {
      context.handle(
        _amountCentavosMeta,
        amountCentavos.isAcceptableOrUnknown(
          data['amount_centavos']!,
          _amountCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentavosMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('effective_local_date')) {
      context.handle(
        _effectiveLocalDateMeta,
        effectiveLocalDate.isAcceptableOrUnknown(
          data['effective_local_date']!,
          _effectiveLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveLocalDateMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('command_id')) {
      context.handle(
        _commandIdMeta,
        commandId.isAcceptableOrUnknown(data['command_id']!, _commandIdMeta),
      );
    } else if (isInserting) {
      context.missing(_commandIdMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OpeningCheckpoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OpeningCheckpoint(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      amountCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_centavos'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      effectiveLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_local_date'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      commandId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}command_id'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $OpeningCheckpointsTable createAlias(String alias) {
    return $OpeningCheckpointsTable(attachedDatabase, alias);
  }
}

class OpeningCheckpoint extends DataClass
    implements Insertable<OpeningCheckpoint> {
  final String id;
  final String accountId;
  final int amountCentavos;
  final String currency;
  final String effectiveLocalDate;
  final String timezone;
  final String commandId;
  final String createdAtUtc;
  const OpeningCheckpoint({
    required this.id,
    required this.accountId,
    required this.amountCentavos,
    required this.currency,
    required this.effectiveLocalDate,
    required this.timezone,
    required this.commandId,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['amount_centavos'] = Variable<int>(amountCentavos);
    map['currency'] = Variable<String>(currency);
    map['effective_local_date'] = Variable<String>(effectiveLocalDate);
    map['timezone'] = Variable<String>(timezone);
    map['command_id'] = Variable<String>(commandId);
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  OpeningCheckpointsCompanion toCompanion(bool nullToAbsent) {
    return OpeningCheckpointsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      amountCentavos: Value(amountCentavos),
      currency: Value(currency),
      effectiveLocalDate: Value(effectiveLocalDate),
      timezone: Value(timezone),
      commandId: Value(commandId),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory OpeningCheckpoint.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OpeningCheckpoint(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      amountCentavos: serializer.fromJson<int>(json['amountCentavos']),
      currency: serializer.fromJson<String>(json['currency']),
      effectiveLocalDate: serializer.fromJson<String>(
        json['effectiveLocalDate'],
      ),
      timezone: serializer.fromJson<String>(json['timezone']),
      commandId: serializer.fromJson<String>(json['commandId']),
      createdAtUtc: serializer.fromJson<String>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'amountCentavos': serializer.toJson<int>(amountCentavos),
      'currency': serializer.toJson<String>(currency),
      'effectiveLocalDate': serializer.toJson<String>(effectiveLocalDate),
      'timezone': serializer.toJson<String>(timezone),
      'commandId': serializer.toJson<String>(commandId),
      'createdAtUtc': serializer.toJson<String>(createdAtUtc),
    };
  }

  OpeningCheckpoint copyWith({
    String? id,
    String? accountId,
    int? amountCentavos,
    String? currency,
    String? effectiveLocalDate,
    String? timezone,
    String? commandId,
    String? createdAtUtc,
  }) => OpeningCheckpoint(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    amountCentavos: amountCentavos ?? this.amountCentavos,
    currency: currency ?? this.currency,
    effectiveLocalDate: effectiveLocalDate ?? this.effectiveLocalDate,
    timezone: timezone ?? this.timezone,
    commandId: commandId ?? this.commandId,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  OpeningCheckpoint copyWithCompanion(OpeningCheckpointsCompanion data) {
    return OpeningCheckpoint(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      amountCentavos: data.amountCentavos.present
          ? data.amountCentavos.value
          : this.amountCentavos,
      currency: data.currency.present ? data.currency.value : this.currency,
      effectiveLocalDate: data.effectiveLocalDate.present
          ? data.effectiveLocalDate.value
          : this.effectiveLocalDate,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      commandId: data.commandId.present ? data.commandId.value : this.commandId,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OpeningCheckpoint(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('amountCentavos: $amountCentavos, ')
          ..write('currency: $currency, ')
          ..write('effectiveLocalDate: $effectiveLocalDate, ')
          ..write('timezone: $timezone, ')
          ..write('commandId: $commandId, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    amountCentavos,
    currency,
    effectiveLocalDate,
    timezone,
    commandId,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OpeningCheckpoint &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.amountCentavos == this.amountCentavos &&
          other.currency == this.currency &&
          other.effectiveLocalDate == this.effectiveLocalDate &&
          other.timezone == this.timezone &&
          other.commandId == this.commandId &&
          other.createdAtUtc == this.createdAtUtc);
}

class OpeningCheckpointsCompanion extends UpdateCompanion<OpeningCheckpoint> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<int> amountCentavos;
  final Value<String> currency;
  final Value<String> effectiveLocalDate;
  final Value<String> timezone;
  final Value<String> commandId;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const OpeningCheckpointsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.amountCentavos = const Value.absent(),
    this.currency = const Value.absent(),
    this.effectiveLocalDate = const Value.absent(),
    this.timezone = const Value.absent(),
    this.commandId = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OpeningCheckpointsCompanion.insert({
    required String id,
    required String accountId,
    required int amountCentavos,
    this.currency = const Value.absent(),
    required String effectiveLocalDate,
    required String timezone,
    required String commandId,
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       amountCentavos = Value(amountCentavos),
       effectiveLocalDate = Value(effectiveLocalDate),
       timezone = Value(timezone),
       commandId = Value(commandId),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<OpeningCheckpoint> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<int>? amountCentavos,
    Expression<String>? currency,
    Expression<String>? effectiveLocalDate,
    Expression<String>? timezone,
    Expression<String>? commandId,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (amountCentavos != null) 'amount_centavos': amountCentavos,
      if (currency != null) 'currency': currency,
      if (effectiveLocalDate != null)
        'effective_local_date': effectiveLocalDate,
      if (timezone != null) 'timezone': timezone,
      if (commandId != null) 'command_id': commandId,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OpeningCheckpointsCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<int>? amountCentavos,
    Value<String>? currency,
    Value<String>? effectiveLocalDate,
    Value<String>? timezone,
    Value<String>? commandId,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return OpeningCheckpointsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      amountCentavos: amountCentavos ?? this.amountCentavos,
      currency: currency ?? this.currency,
      effectiveLocalDate: effectiveLocalDate ?? this.effectiveLocalDate,
      timezone: timezone ?? this.timezone,
      commandId: commandId ?? this.commandId,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (amountCentavos.present) {
      map['amount_centavos'] = Variable<int>(amountCentavos.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (effectiveLocalDate.present) {
      map['effective_local_date'] = Variable<String>(effectiveLocalDate.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (commandId.present) {
      map['command_id'] = Variable<String>(commandId.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OpeningCheckpointsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('amountCentavos: $amountCentavos, ')
          ..write('currency: $currency, ')
          ..write('effectiveLocalDate: $effectiveLocalDate, ')
          ..write('timezone: $timezone, ')
          ..write('commandId: $commandId, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SpendingCategoriesTable extends SpendingCategories
    with TableInfo<$SpendingCategoriesTable, SpendingCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpendingCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isEssentialMeta = const VerificationMeta(
    'isEssential',
  );
  @override
  late final GeneratedColumn<bool> isEssential = GeneratedColumn<bool>(
    'is_essential',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_essential" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _archivedAtUtcMeta = const VerificationMeta(
    'archivedAtUtc',
  );
  @override
  late final GeneratedColumn<String> archivedAtUtc = GeneratedColumn<String>(
    'archived_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    isEssential,
    archivedAtUtc,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'spending_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpendingCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('is_essential')) {
      context.handle(
        _isEssentialMeta,
        isEssential.isAcceptableOrUnknown(
          data['is_essential']!,
          _isEssentialMeta,
        ),
      );
    }
    if (data.containsKey('archived_at_utc')) {
      context.handle(
        _archivedAtUtcMeta,
        archivedAtUtc.isAcceptableOrUnknown(
          data['archived_at_utc']!,
          _archivedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpendingCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpendingCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      isEssential: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_essential'],
      )!,
      archivedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at_utc'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $SpendingCategoriesTable createAlias(String alias) {
    return $SpendingCategoriesTable(attachedDatabase, alias);
  }
}

class SpendingCategory extends DataClass
    implements Insertable<SpendingCategory> {
  final String id;
  final String name;
  final bool isEssential;
  final String? archivedAtUtc;
  final String createdAtUtc;
  const SpendingCategory({
    required this.id,
    required this.name,
    required this.isEssential,
    this.archivedAtUtc,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['is_essential'] = Variable<bool>(isEssential);
    if (!nullToAbsent || archivedAtUtc != null) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc);
    }
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  SpendingCategoriesCompanion toCompanion(bool nullToAbsent) {
    return SpendingCategoriesCompanion(
      id: Value(id),
      name: Value(name),
      isEssential: Value(isEssential),
      archivedAtUtc: archivedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAtUtc),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory SpendingCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpendingCategory(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      isEssential: serializer.fromJson<bool>(json['isEssential']),
      archivedAtUtc: serializer.fromJson<String?>(json['archivedAtUtc']),
      createdAtUtc: serializer.fromJson<String>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'isEssential': serializer.toJson<bool>(isEssential),
      'archivedAtUtc': serializer.toJson<String?>(archivedAtUtc),
      'createdAtUtc': serializer.toJson<String>(createdAtUtc),
    };
  }

  SpendingCategory copyWith({
    String? id,
    String? name,
    bool? isEssential,
    Value<String?> archivedAtUtc = const Value.absent(),
    String? createdAtUtc,
  }) => SpendingCategory(
    id: id ?? this.id,
    name: name ?? this.name,
    isEssential: isEssential ?? this.isEssential,
    archivedAtUtc: archivedAtUtc.present
        ? archivedAtUtc.value
        : this.archivedAtUtc,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  SpendingCategory copyWithCompanion(SpendingCategoriesCompanion data) {
    return SpendingCategory(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      isEssential: data.isEssential.present
          ? data.isEssential.value
          : this.isEssential,
      archivedAtUtc: data.archivedAtUtc.present
          ? data.archivedAtUtc.value
          : this.archivedAtUtc,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpendingCategory(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isEssential: $isEssential, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, isEssential, archivedAtUtc, createdAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpendingCategory &&
          other.id == this.id &&
          other.name == this.name &&
          other.isEssential == this.isEssential &&
          other.archivedAtUtc == this.archivedAtUtc &&
          other.createdAtUtc == this.createdAtUtc);
}

class SpendingCategoriesCompanion extends UpdateCompanion<SpendingCategory> {
  final Value<String> id;
  final Value<String> name;
  final Value<bool> isEssential;
  final Value<String?> archivedAtUtc;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const SpendingCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.isEssential = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SpendingCategoriesCompanion.insert({
    required String id,
    required String name,
    this.isEssential = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<SpendingCategory> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<bool>? isEssential,
    Expression<String>? archivedAtUtc,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (isEssential != null) 'is_essential': isEssential,
      if (archivedAtUtc != null) 'archived_at_utc': archivedAtUtc,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SpendingCategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<bool>? isEssential,
    Value<String?>? archivedAtUtc,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return SpendingCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      isEssential: isEssential ?? this.isEssential,
      archivedAtUtc: archivedAtUtc ?? this.archivedAtUtc,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (isEssential.present) {
      map['is_essential'] = Variable<bool>(isEssential.value);
    }
    if (archivedAtUtc.present) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpendingCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('isEssential: $isEssential, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $IncomeSourcesTable extends IncomeSources
    with TableInfo<$IncomeSourcesTable, IncomeSource> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $IncomeSourcesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expectedFrequencyMeta = const VerificationMeta(
    'expectedFrequency',
  );
  @override
  late final GeneratedColumn<String> expectedFrequency =
      GeneratedColumn<String>(
        'expected_frequency',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _expectedAmountCentavosMeta =
      const VerificationMeta('expectedAmountCentavos');
  @override
  late final GeneratedColumn<int> expectedAmountCentavos = GeneratedColumn<int>(
    'expected_amount_centavos',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _expectedCurrencyMeta = const VerificationMeta(
    'expectedCurrency',
  );
  @override
  late final GeneratedColumn<String> expectedCurrency = GeneratedColumn<String>(
    'expected_currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PHP'),
  );
  static const VerificationMeta _archivedAtUtcMeta = const VerificationMeta(
    'archivedAtUtc',
  );
  @override
  late final GeneratedColumn<String> archivedAtUtc = GeneratedColumn<String>(
    'archived_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    expectedFrequency,
    expectedAmountCentavos,
    expectedCurrency,
    archivedAtUtc,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'income_sources';
  @override
  VerificationContext validateIntegrity(
    Insertable<IncomeSource> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('expected_frequency')) {
      context.handle(
        _expectedFrequencyMeta,
        expectedFrequency.isAcceptableOrUnknown(
          data['expected_frequency']!,
          _expectedFrequencyMeta,
        ),
      );
    }
    if (data.containsKey('expected_amount_centavos')) {
      context.handle(
        _expectedAmountCentavosMeta,
        expectedAmountCentavos.isAcceptableOrUnknown(
          data['expected_amount_centavos']!,
          _expectedAmountCentavosMeta,
        ),
      );
    }
    if (data.containsKey('expected_currency')) {
      context.handle(
        _expectedCurrencyMeta,
        expectedCurrency.isAcceptableOrUnknown(
          data['expected_currency']!,
          _expectedCurrencyMeta,
        ),
      );
    }
    if (data.containsKey('archived_at_utc')) {
      context.handle(
        _archivedAtUtcMeta,
        archivedAtUtc.isAcceptableOrUnknown(
          data['archived_at_utc']!,
          _archivedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  IncomeSource map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return IncomeSource(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      expectedFrequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expected_frequency'],
      ),
      expectedAmountCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}expected_amount_centavos'],
      ),
      expectedCurrency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}expected_currency'],
      )!,
      archivedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at_utc'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $IncomeSourcesTable createAlias(String alias) {
    return $IncomeSourcesTable(attachedDatabase, alias);
  }
}

class IncomeSource extends DataClass implements Insertable<IncomeSource> {
  final String id;
  final String name;
  final String? expectedFrequency;
  final int? expectedAmountCentavos;
  final String expectedCurrency;
  final String? archivedAtUtc;
  final String createdAtUtc;
  const IncomeSource({
    required this.id,
    required this.name,
    this.expectedFrequency,
    this.expectedAmountCentavos,
    required this.expectedCurrency,
    this.archivedAtUtc,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || expectedFrequency != null) {
      map['expected_frequency'] = Variable<String>(expectedFrequency);
    }
    if (!nullToAbsent || expectedAmountCentavos != null) {
      map['expected_amount_centavos'] = Variable<int>(expectedAmountCentavos);
    }
    map['expected_currency'] = Variable<String>(expectedCurrency);
    if (!nullToAbsent || archivedAtUtc != null) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc);
    }
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  IncomeSourcesCompanion toCompanion(bool nullToAbsent) {
    return IncomeSourcesCompanion(
      id: Value(id),
      name: Value(name),
      expectedFrequency: expectedFrequency == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedFrequency),
      expectedAmountCentavos: expectedAmountCentavos == null && nullToAbsent
          ? const Value.absent()
          : Value(expectedAmountCentavos),
      expectedCurrency: Value(expectedCurrency),
      archivedAtUtc: archivedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAtUtc),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory IncomeSource.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return IncomeSource(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      expectedFrequency: serializer.fromJson<String?>(
        json['expectedFrequency'],
      ),
      expectedAmountCentavos: serializer.fromJson<int?>(
        json['expectedAmountCentavos'],
      ),
      expectedCurrency: serializer.fromJson<String>(json['expectedCurrency']),
      archivedAtUtc: serializer.fromJson<String?>(json['archivedAtUtc']),
      createdAtUtc: serializer.fromJson<String>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'expectedFrequency': serializer.toJson<String?>(expectedFrequency),
      'expectedAmountCentavos': serializer.toJson<int?>(expectedAmountCentavos),
      'expectedCurrency': serializer.toJson<String>(expectedCurrency),
      'archivedAtUtc': serializer.toJson<String?>(archivedAtUtc),
      'createdAtUtc': serializer.toJson<String>(createdAtUtc),
    };
  }

  IncomeSource copyWith({
    String? id,
    String? name,
    Value<String?> expectedFrequency = const Value.absent(),
    Value<int?> expectedAmountCentavos = const Value.absent(),
    String? expectedCurrency,
    Value<String?> archivedAtUtc = const Value.absent(),
    String? createdAtUtc,
  }) => IncomeSource(
    id: id ?? this.id,
    name: name ?? this.name,
    expectedFrequency: expectedFrequency.present
        ? expectedFrequency.value
        : this.expectedFrequency,
    expectedAmountCentavos: expectedAmountCentavos.present
        ? expectedAmountCentavos.value
        : this.expectedAmountCentavos,
    expectedCurrency: expectedCurrency ?? this.expectedCurrency,
    archivedAtUtc: archivedAtUtc.present
        ? archivedAtUtc.value
        : this.archivedAtUtc,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  IncomeSource copyWithCompanion(IncomeSourcesCompanion data) {
    return IncomeSource(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      expectedFrequency: data.expectedFrequency.present
          ? data.expectedFrequency.value
          : this.expectedFrequency,
      expectedAmountCentavos: data.expectedAmountCentavos.present
          ? data.expectedAmountCentavos.value
          : this.expectedAmountCentavos,
      expectedCurrency: data.expectedCurrency.present
          ? data.expectedCurrency.value
          : this.expectedCurrency,
      archivedAtUtc: data.archivedAtUtc.present
          ? data.archivedAtUtc.value
          : this.archivedAtUtc,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('IncomeSource(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('expectedFrequency: $expectedFrequency, ')
          ..write('expectedAmountCentavos: $expectedAmountCentavos, ')
          ..write('expectedCurrency: $expectedCurrency, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    expectedFrequency,
    expectedAmountCentavos,
    expectedCurrency,
    archivedAtUtc,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is IncomeSource &&
          other.id == this.id &&
          other.name == this.name &&
          other.expectedFrequency == this.expectedFrequency &&
          other.expectedAmountCentavos == this.expectedAmountCentavos &&
          other.expectedCurrency == this.expectedCurrency &&
          other.archivedAtUtc == this.archivedAtUtc &&
          other.createdAtUtc == this.createdAtUtc);
}

class IncomeSourcesCompanion extends UpdateCompanion<IncomeSource> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> expectedFrequency;
  final Value<int?> expectedAmountCentavos;
  final Value<String> expectedCurrency;
  final Value<String?> archivedAtUtc;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const IncomeSourcesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.expectedFrequency = const Value.absent(),
    this.expectedAmountCentavos = const Value.absent(),
    this.expectedCurrency = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  IncomeSourcesCompanion.insert({
    required String id,
    required String name,
    this.expectedFrequency = const Value.absent(),
    this.expectedAmountCentavos = const Value.absent(),
    this.expectedCurrency = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<IncomeSource> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? expectedFrequency,
    Expression<int>? expectedAmountCentavos,
    Expression<String>? expectedCurrency,
    Expression<String>? archivedAtUtc,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (expectedFrequency != null) 'expected_frequency': expectedFrequency,
      if (expectedAmountCentavos != null)
        'expected_amount_centavos': expectedAmountCentavos,
      if (expectedCurrency != null) 'expected_currency': expectedCurrency,
      if (archivedAtUtc != null) 'archived_at_utc': archivedAtUtc,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  IncomeSourcesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? expectedFrequency,
    Value<int?>? expectedAmountCentavos,
    Value<String>? expectedCurrency,
    Value<String?>? archivedAtUtc,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return IncomeSourcesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      expectedFrequency: expectedFrequency ?? this.expectedFrequency,
      expectedAmountCentavos:
          expectedAmountCentavos ?? this.expectedAmountCentavos,
      expectedCurrency: expectedCurrency ?? this.expectedCurrency,
      archivedAtUtc: archivedAtUtc ?? this.archivedAtUtc,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (expectedFrequency.present) {
      map['expected_frequency'] = Variable<String>(expectedFrequency.value);
    }
    if (expectedAmountCentavos.present) {
      map['expected_amount_centavos'] = Variable<int>(
        expectedAmountCentavos.value,
      );
    }
    if (expectedCurrency.present) {
      map['expected_currency'] = Variable<String>(expectedCurrency.value);
    }
    if (archivedAtUtc.present) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('IncomeSourcesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('expectedFrequency: $expectedFrequency, ')
          ..write('expectedAmountCentavos: $expectedAmountCentavos, ')
          ..write('expectedCurrency: $expectedCurrency, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LedgerEventsTable extends LedgerEvents
    with TableInfo<$LedgerEventsTable, LedgerEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effectiveLocalDateMeta =
      const VerificationMeta('effectiveLocalDate');
  @override
  late final GeneratedColumn<String> effectiveLocalDate =
      GeneratedColumn<String>(
        'effective_local_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _postedAtUtcMeta = const VerificationMeta(
    'postedAtUtc',
  );
  @override
  late final GeneratedColumn<String> postedAtUtc = GeneratedColumn<String>(
    'posted_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commandIdMeta = const VerificationMeta(
    'commandId',
  );
  @override
  late final GeneratedColumn<String> commandId = GeneratedColumn<String>(
    'command_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES command_receipts (command_id)',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES spending_categories (id)',
    ),
  );
  static const VerificationMeta _incomeSourceIdMeta = const VerificationMeta(
    'incomeSourceId',
  );
  @override
  late final GeneratedColumn<String> incomeSourceId = GeneratedColumn<String>(
    'income_source_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES income_sources (id)',
    ),
  );
  static const VerificationMeta _correctionGroupIdMeta = const VerificationMeta(
    'correctionGroupId',
  );
  @override
  late final GeneratedColumn<String> correctionGroupId =
      GeneratedColumn<String>(
        'correction_group_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _reversesEventIdMeta = const VerificationMeta(
    'reversesEventId',
  );
  @override
  late final GeneratedColumn<String> reversesEventId = GeneratedColumn<String>(
    'reverses_event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventType,
    effectiveLocalDate,
    timezone,
    postedAtUtc,
    commandId,
    categoryId,
    incomeSourceId,
    correctionGroupId,
    reversesEventId,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<LedgerEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('effective_local_date')) {
      context.handle(
        _effectiveLocalDateMeta,
        effectiveLocalDate.isAcceptableOrUnknown(
          data['effective_local_date']!,
          _effectiveLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveLocalDateMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('posted_at_utc')) {
      context.handle(
        _postedAtUtcMeta,
        postedAtUtc.isAcceptableOrUnknown(
          data['posted_at_utc']!,
          _postedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_postedAtUtcMeta);
    }
    if (data.containsKey('command_id')) {
      context.handle(
        _commandIdMeta,
        commandId.isAcceptableOrUnknown(data['command_id']!, _commandIdMeta),
      );
    } else if (isInserting) {
      context.missing(_commandIdMeta);
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('income_source_id')) {
      context.handle(
        _incomeSourceIdMeta,
        incomeSourceId.isAcceptableOrUnknown(
          data['income_source_id']!,
          _incomeSourceIdMeta,
        ),
      );
    }
    if (data.containsKey('correction_group_id')) {
      context.handle(
        _correctionGroupIdMeta,
        correctionGroupId.isAcceptableOrUnknown(
          data['correction_group_id']!,
          _correctionGroupIdMeta,
        ),
      );
    }
    if (data.containsKey('reverses_event_id')) {
      context.handle(
        _reversesEventIdMeta,
        reversesEventId.isAcceptableOrUnknown(
          data['reverses_event_id']!,
          _reversesEventIdMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      effectiveLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_local_date'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      postedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posted_at_utc'],
      )!,
      commandId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}command_id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      incomeSourceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}income_source_id'],
      ),
      correctionGroupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correction_group_id'],
      ),
      reversesEventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reverses_event_id'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $LedgerEventsTable createAlias(String alias) {
    return $LedgerEventsTable(attachedDatabase, alias);
  }
}

class LedgerEvent extends DataClass implements Insertable<LedgerEvent> {
  final String id;
  final String eventType;
  final String effectiveLocalDate;
  final String timezone;
  final String postedAtUtc;
  final String commandId;
  final String? categoryId;
  final String? incomeSourceId;
  final String? correctionGroupId;
  final String? reversesEventId;
  final String? note;
  const LedgerEvent({
    required this.id,
    required this.eventType,
    required this.effectiveLocalDate,
    required this.timezone,
    required this.postedAtUtc,
    required this.commandId,
    this.categoryId,
    this.incomeSourceId,
    this.correctionGroupId,
    this.reversesEventId,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_type'] = Variable<String>(eventType);
    map['effective_local_date'] = Variable<String>(effectiveLocalDate);
    map['timezone'] = Variable<String>(timezone);
    map['posted_at_utc'] = Variable<String>(postedAtUtc);
    map['command_id'] = Variable<String>(commandId);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || incomeSourceId != null) {
      map['income_source_id'] = Variable<String>(incomeSourceId);
    }
    if (!nullToAbsent || correctionGroupId != null) {
      map['correction_group_id'] = Variable<String>(correctionGroupId);
    }
    if (!nullToAbsent || reversesEventId != null) {
      map['reverses_event_id'] = Variable<String>(reversesEventId);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  LedgerEventsCompanion toCompanion(bool nullToAbsent) {
    return LedgerEventsCompanion(
      id: Value(id),
      eventType: Value(eventType),
      effectiveLocalDate: Value(effectiveLocalDate),
      timezone: Value(timezone),
      postedAtUtc: Value(postedAtUtc),
      commandId: Value(commandId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      incomeSourceId: incomeSourceId == null && nullToAbsent
          ? const Value.absent()
          : Value(incomeSourceId),
      correctionGroupId: correctionGroupId == null && nullToAbsent
          ? const Value.absent()
          : Value(correctionGroupId),
      reversesEventId: reversesEventId == null && nullToAbsent
          ? const Value.absent()
          : Value(reversesEventId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory LedgerEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerEvent(
      id: serializer.fromJson<String>(json['id']),
      eventType: serializer.fromJson<String>(json['eventType']),
      effectiveLocalDate: serializer.fromJson<String>(
        json['effectiveLocalDate'],
      ),
      timezone: serializer.fromJson<String>(json['timezone']),
      postedAtUtc: serializer.fromJson<String>(json['postedAtUtc']),
      commandId: serializer.fromJson<String>(json['commandId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      incomeSourceId: serializer.fromJson<String?>(json['incomeSourceId']),
      correctionGroupId: serializer.fromJson<String?>(
        json['correctionGroupId'],
      ),
      reversesEventId: serializer.fromJson<String?>(json['reversesEventId']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventType': serializer.toJson<String>(eventType),
      'effectiveLocalDate': serializer.toJson<String>(effectiveLocalDate),
      'timezone': serializer.toJson<String>(timezone),
      'postedAtUtc': serializer.toJson<String>(postedAtUtc),
      'commandId': serializer.toJson<String>(commandId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'incomeSourceId': serializer.toJson<String?>(incomeSourceId),
      'correctionGroupId': serializer.toJson<String?>(correctionGroupId),
      'reversesEventId': serializer.toJson<String?>(reversesEventId),
      'note': serializer.toJson<String?>(note),
    };
  }

  LedgerEvent copyWith({
    String? id,
    String? eventType,
    String? effectiveLocalDate,
    String? timezone,
    String? postedAtUtc,
    String? commandId,
    Value<String?> categoryId = const Value.absent(),
    Value<String?> incomeSourceId = const Value.absent(),
    Value<String?> correctionGroupId = const Value.absent(),
    Value<String?> reversesEventId = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) => LedgerEvent(
    id: id ?? this.id,
    eventType: eventType ?? this.eventType,
    effectiveLocalDate: effectiveLocalDate ?? this.effectiveLocalDate,
    timezone: timezone ?? this.timezone,
    postedAtUtc: postedAtUtc ?? this.postedAtUtc,
    commandId: commandId ?? this.commandId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    incomeSourceId: incomeSourceId.present
        ? incomeSourceId.value
        : this.incomeSourceId,
    correctionGroupId: correctionGroupId.present
        ? correctionGroupId.value
        : this.correctionGroupId,
    reversesEventId: reversesEventId.present
        ? reversesEventId.value
        : this.reversesEventId,
    note: note.present ? note.value : this.note,
  );
  LedgerEvent copyWithCompanion(LedgerEventsCompanion data) {
    return LedgerEvent(
      id: data.id.present ? data.id.value : this.id,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      effectiveLocalDate: data.effectiveLocalDate.present
          ? data.effectiveLocalDate.value
          : this.effectiveLocalDate,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      postedAtUtc: data.postedAtUtc.present
          ? data.postedAtUtc.value
          : this.postedAtUtc,
      commandId: data.commandId.present ? data.commandId.value : this.commandId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      incomeSourceId: data.incomeSourceId.present
          ? data.incomeSourceId.value
          : this.incomeSourceId,
      correctionGroupId: data.correctionGroupId.present
          ? data.correctionGroupId.value
          : this.correctionGroupId,
      reversesEventId: data.reversesEventId.present
          ? data.reversesEventId.value
          : this.reversesEventId,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEvent(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('effectiveLocalDate: $effectiveLocalDate, ')
          ..write('timezone: $timezone, ')
          ..write('postedAtUtc: $postedAtUtc, ')
          ..write('commandId: $commandId, ')
          ..write('categoryId: $categoryId, ')
          ..write('incomeSourceId: $incomeSourceId, ')
          ..write('correctionGroupId: $correctionGroupId, ')
          ..write('reversesEventId: $reversesEventId, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    eventType,
    effectiveLocalDate,
    timezone,
    postedAtUtc,
    commandId,
    categoryId,
    incomeSourceId,
    correctionGroupId,
    reversesEventId,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerEvent &&
          other.id == this.id &&
          other.eventType == this.eventType &&
          other.effectiveLocalDate == this.effectiveLocalDate &&
          other.timezone == this.timezone &&
          other.postedAtUtc == this.postedAtUtc &&
          other.commandId == this.commandId &&
          other.categoryId == this.categoryId &&
          other.incomeSourceId == this.incomeSourceId &&
          other.correctionGroupId == this.correctionGroupId &&
          other.reversesEventId == this.reversesEventId &&
          other.note == this.note);
}

class LedgerEventsCompanion extends UpdateCompanion<LedgerEvent> {
  final Value<String> id;
  final Value<String> eventType;
  final Value<String> effectiveLocalDate;
  final Value<String> timezone;
  final Value<String> postedAtUtc;
  final Value<String> commandId;
  final Value<String?> categoryId;
  final Value<String?> incomeSourceId;
  final Value<String?> correctionGroupId;
  final Value<String?> reversesEventId;
  final Value<String?> note;
  final Value<int> rowid;
  const LedgerEventsCompanion({
    this.id = const Value.absent(),
    this.eventType = const Value.absent(),
    this.effectiveLocalDate = const Value.absent(),
    this.timezone = const Value.absent(),
    this.postedAtUtc = const Value.absent(),
    this.commandId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.incomeSourceId = const Value.absent(),
    this.correctionGroupId = const Value.absent(),
    this.reversesEventId = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerEventsCompanion.insert({
    required String id,
    required String eventType,
    required String effectiveLocalDate,
    required String timezone,
    required String postedAtUtc,
    required String commandId,
    this.categoryId = const Value.absent(),
    this.incomeSourceId = const Value.absent(),
    this.correctionGroupId = const Value.absent(),
    this.reversesEventId = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       eventType = Value(eventType),
       effectiveLocalDate = Value(effectiveLocalDate),
       timezone = Value(timezone),
       postedAtUtc = Value(postedAtUtc),
       commandId = Value(commandId);
  static Insertable<LedgerEvent> custom({
    Expression<String>? id,
    Expression<String>? eventType,
    Expression<String>? effectiveLocalDate,
    Expression<String>? timezone,
    Expression<String>? postedAtUtc,
    Expression<String>? commandId,
    Expression<String>? categoryId,
    Expression<String>? incomeSourceId,
    Expression<String>? correctionGroupId,
    Expression<String>? reversesEventId,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventType != null) 'event_type': eventType,
      if (effectiveLocalDate != null)
        'effective_local_date': effectiveLocalDate,
      if (timezone != null) 'timezone': timezone,
      if (postedAtUtc != null) 'posted_at_utc': postedAtUtc,
      if (commandId != null) 'command_id': commandId,
      if (categoryId != null) 'category_id': categoryId,
      if (incomeSourceId != null) 'income_source_id': incomeSourceId,
      if (correctionGroupId != null) 'correction_group_id': correctionGroupId,
      if (reversesEventId != null) 'reverses_event_id': reversesEventId,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? eventType,
    Value<String>? effectiveLocalDate,
    Value<String>? timezone,
    Value<String>? postedAtUtc,
    Value<String>? commandId,
    Value<String?>? categoryId,
    Value<String?>? incomeSourceId,
    Value<String?>? correctionGroupId,
    Value<String?>? reversesEventId,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return LedgerEventsCompanion(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      effectiveLocalDate: effectiveLocalDate ?? this.effectiveLocalDate,
      timezone: timezone ?? this.timezone,
      postedAtUtc: postedAtUtc ?? this.postedAtUtc,
      commandId: commandId ?? this.commandId,
      categoryId: categoryId ?? this.categoryId,
      incomeSourceId: incomeSourceId ?? this.incomeSourceId,
      correctionGroupId: correctionGroupId ?? this.correctionGroupId,
      reversesEventId: reversesEventId ?? this.reversesEventId,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (effectiveLocalDate.present) {
      map['effective_local_date'] = Variable<String>(effectiveLocalDate.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (postedAtUtc.present) {
      map['posted_at_utc'] = Variable<String>(postedAtUtc.value);
    }
    if (commandId.present) {
      map['command_id'] = Variable<String>(commandId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (incomeSourceId.present) {
      map['income_source_id'] = Variable<String>(incomeSourceId.value);
    }
    if (correctionGroupId.present) {
      map['correction_group_id'] = Variable<String>(correctionGroupId.value);
    }
    if (reversesEventId.present) {
      map['reverses_event_id'] = Variable<String>(reversesEventId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerEventsCompanion(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('effectiveLocalDate: $effectiveLocalDate, ')
          ..write('timezone: $timezone, ')
          ..write('postedAtUtc: $postedAtUtc, ')
          ..write('commandId: $commandId, ')
          ..write('categoryId: $categoryId, ')
          ..write('incomeSourceId: $incomeSourceId, ')
          ..write('correctionGroupId: $correctionGroupId, ')
          ..write('reversesEventId: $reversesEventId, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CashEffectsTable extends CashEffects
    with TableInfo<$CashEffectsTable, CashEffect> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CashEffectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ledger_events (id)',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES financial_accounts (id)',
    ),
  );
  static const VerificationMeta _signedAmountCentavosMeta =
      const VerificationMeta('signedAmountCentavos');
  @override
  late final GeneratedColumn<int> signedAmountCentavos = GeneratedColumn<int>(
    'signed_amount_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PHP'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventId,
    accountId,
    signedAmountCentavos,
    currency,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cash_effects';
  @override
  VerificationContext validateIntegrity(
    Insertable<CashEffect> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('signed_amount_centavos')) {
      context.handle(
        _signedAmountCentavosMeta,
        signedAmountCentavos.isAcceptableOrUnknown(
          data['signed_amount_centavos']!,
          _signedAmountCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_signedAmountCentavosMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CashEffect map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CashEffect(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      signedAmountCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}signed_amount_centavos'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
    );
  }

  @override
  $CashEffectsTable createAlias(String alias) {
    return $CashEffectsTable(attachedDatabase, alias);
  }
}

class CashEffect extends DataClass implements Insertable<CashEffect> {
  final String id;
  final String eventId;
  final String accountId;
  final int signedAmountCentavos;
  final String currency;
  const CashEffect({
    required this.id,
    required this.eventId,
    required this.accountId,
    required this.signedAmountCentavos,
    required this.currency,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_id'] = Variable<String>(eventId);
    map['account_id'] = Variable<String>(accountId);
    map['signed_amount_centavos'] = Variable<int>(signedAmountCentavos);
    map['currency'] = Variable<String>(currency);
    return map;
  }

  CashEffectsCompanion toCompanion(bool nullToAbsent) {
    return CashEffectsCompanion(
      id: Value(id),
      eventId: Value(eventId),
      accountId: Value(accountId),
      signedAmountCentavos: Value(signedAmountCentavos),
      currency: Value(currency),
    );
  }

  factory CashEffect.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CashEffect(
      id: serializer.fromJson<String>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      accountId: serializer.fromJson<String>(json['accountId']),
      signedAmountCentavos: serializer.fromJson<int>(
        json['signedAmountCentavos'],
      ),
      currency: serializer.fromJson<String>(json['currency']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventId': serializer.toJson<String>(eventId),
      'accountId': serializer.toJson<String>(accountId),
      'signedAmountCentavos': serializer.toJson<int>(signedAmountCentavos),
      'currency': serializer.toJson<String>(currency),
    };
  }

  CashEffect copyWith({
    String? id,
    String? eventId,
    String? accountId,
    int? signedAmountCentavos,
    String? currency,
  }) => CashEffect(
    id: id ?? this.id,
    eventId: eventId ?? this.eventId,
    accountId: accountId ?? this.accountId,
    signedAmountCentavos: signedAmountCentavos ?? this.signedAmountCentavos,
    currency: currency ?? this.currency,
  );
  CashEffect copyWithCompanion(CashEffectsCompanion data) {
    return CashEffect(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      signedAmountCentavos: data.signedAmountCentavos.present
          ? data.signedAmountCentavos.value
          : this.signedAmountCentavos,
      currency: data.currency.present ? data.currency.value : this.currency,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CashEffect(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('accountId: $accountId, ')
          ..write('signedAmountCentavos: $signedAmountCentavos, ')
          ..write('currency: $currency')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, eventId, accountId, signedAmountCentavos, currency);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CashEffect &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.accountId == this.accountId &&
          other.signedAmountCentavos == this.signedAmountCentavos &&
          other.currency == this.currency);
}

class CashEffectsCompanion extends UpdateCompanion<CashEffect> {
  final Value<String> id;
  final Value<String> eventId;
  final Value<String> accountId;
  final Value<int> signedAmountCentavos;
  final Value<String> currency;
  final Value<int> rowid;
  const CashEffectsCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.signedAmountCentavos = const Value.absent(),
    this.currency = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CashEffectsCompanion.insert({
    required String id,
    required String eventId,
    required String accountId,
    required int signedAmountCentavos,
    this.currency = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       eventId = Value(eventId),
       accountId = Value(accountId),
       signedAmountCentavos = Value(signedAmountCentavos);
  static Insertable<CashEffect> custom({
    Expression<String>? id,
    Expression<String>? eventId,
    Expression<String>? accountId,
    Expression<int>? signedAmountCentavos,
    Expression<String>? currency,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (accountId != null) 'account_id': accountId,
      if (signedAmountCentavos != null)
        'signed_amount_centavos': signedAmountCentavos,
      if (currency != null) 'currency': currency,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CashEffectsCompanion copyWith({
    Value<String>? id,
    Value<String>? eventId,
    Value<String>? accountId,
    Value<int>? signedAmountCentavos,
    Value<String>? currency,
    Value<int>? rowid,
  }) {
    return CashEffectsCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      accountId: accountId ?? this.accountId,
      signedAmountCentavos: signedAmountCentavos ?? this.signedAmountCentavos,
      currency: currency ?? this.currency,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (signedAmountCentavos.present) {
      map['signed_amount_centavos'] = Variable<int>(signedAmountCentavos.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CashEffectsCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('accountId: $accountId, ')
          ..write('signedAmountCentavos: $signedAmountCentavos, ')
          ..write('currency: $currency, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LiabilitiesTable extends Liabilities
    with TableInfo<$LiabilitiesTable, Liability> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LiabilitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lenderNameMeta = const VerificationMeta(
    'lenderName',
  );
  @override
  late final GeneratedColumn<String> lenderName = GeneratedColumn<String>(
    'lender_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _archivedAtUtcMeta = const VerificationMeta(
    'archivedAtUtc',
  );
  @override
  late final GeneratedColumn<String> archivedAtUtc = GeneratedColumn<String>(
    'archived_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    lenderName,
    archivedAtUtc,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'liabilities';
  @override
  VerificationContext validateIntegrity(
    Insertable<Liability> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('lender_name')) {
      context.handle(
        _lenderNameMeta,
        lenderName.isAcceptableOrUnknown(data['lender_name']!, _lenderNameMeta),
      );
    }
    if (data.containsKey('archived_at_utc')) {
      context.handle(
        _archivedAtUtcMeta,
        archivedAtUtc.isAcceptableOrUnknown(
          data['archived_at_utc']!,
          _archivedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Liability map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Liability(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      lenderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lender_name'],
      ),
      archivedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at_utc'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $LiabilitiesTable createAlias(String alias) {
    return $LiabilitiesTable(attachedDatabase, alias);
  }
}

class Liability extends DataClass implements Insertable<Liability> {
  final String id;
  final String name;
  final String? lenderName;
  final String? archivedAtUtc;
  final String createdAtUtc;
  const Liability({
    required this.id,
    required this.name,
    this.lenderName,
    this.archivedAtUtc,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || lenderName != null) {
      map['lender_name'] = Variable<String>(lenderName);
    }
    if (!nullToAbsent || archivedAtUtc != null) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc);
    }
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  LiabilitiesCompanion toCompanion(bool nullToAbsent) {
    return LiabilitiesCompanion(
      id: Value(id),
      name: Value(name),
      lenderName: lenderName == null && nullToAbsent
          ? const Value.absent()
          : Value(lenderName),
      archivedAtUtc: archivedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAtUtc),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory Liability.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Liability(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      lenderName: serializer.fromJson<String?>(json['lenderName']),
      archivedAtUtc: serializer.fromJson<String?>(json['archivedAtUtc']),
      createdAtUtc: serializer.fromJson<String>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'lenderName': serializer.toJson<String?>(lenderName),
      'archivedAtUtc': serializer.toJson<String?>(archivedAtUtc),
      'createdAtUtc': serializer.toJson<String>(createdAtUtc),
    };
  }

  Liability copyWith({
    String? id,
    String? name,
    Value<String?> lenderName = const Value.absent(),
    Value<String?> archivedAtUtc = const Value.absent(),
    String? createdAtUtc,
  }) => Liability(
    id: id ?? this.id,
    name: name ?? this.name,
    lenderName: lenderName.present ? lenderName.value : this.lenderName,
    archivedAtUtc: archivedAtUtc.present
        ? archivedAtUtc.value
        : this.archivedAtUtc,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  Liability copyWithCompanion(LiabilitiesCompanion data) {
    return Liability(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      lenderName: data.lenderName.present
          ? data.lenderName.value
          : this.lenderName,
      archivedAtUtc: data.archivedAtUtc.present
          ? data.archivedAtUtc.value
          : this.archivedAtUtc,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Liability(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lenderName: $lenderName, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, lenderName, archivedAtUtc, createdAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Liability &&
          other.id == this.id &&
          other.name == this.name &&
          other.lenderName == this.lenderName &&
          other.archivedAtUtc == this.archivedAtUtc &&
          other.createdAtUtc == this.createdAtUtc);
}

class LiabilitiesCompanion extends UpdateCompanion<Liability> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> lenderName;
  final Value<String?> archivedAtUtc;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const LiabilitiesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.lenderName = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LiabilitiesCompanion.insert({
    required String id,
    required String name,
    this.lenderName = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<Liability> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? lenderName,
    Expression<String>? archivedAtUtc,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (lenderName != null) 'lender_name': lenderName,
      if (archivedAtUtc != null) 'archived_at_utc': archivedAtUtc,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LiabilitiesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? lenderName,
    Value<String?>? archivedAtUtc,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return LiabilitiesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      lenderName: lenderName ?? this.lenderName,
      archivedAtUtc: archivedAtUtc ?? this.archivedAtUtc,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (lenderName.present) {
      map['lender_name'] = Variable<String>(lenderName.value);
    }
    if (archivedAtUtc.present) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LiabilitiesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('lenderName: $lenderName, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DebtEffectsTable extends DebtEffects
    with TableInfo<$DebtEffectsTable, DebtEffect> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DebtEffectsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ledger_events (id)',
    ),
  );
  static const VerificationMeta _liabilityIdMeta = const VerificationMeta(
    'liabilityId',
  );
  @override
  late final GeneratedColumn<String> liabilityId = GeneratedColumn<String>(
    'liability_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES liabilities (id)',
    ),
  );
  static const VerificationMeta _signedPrincipalCentavosMeta =
      const VerificationMeta('signedPrincipalCentavos');
  @override
  late final GeneratedColumn<int> signedPrincipalCentavos =
      GeneratedColumn<int>(
        'signed_principal_centavos',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _interestCentavosMeta = const VerificationMeta(
    'interestCentavos',
  );
  @override
  late final GeneratedColumn<int> interestCentavos = GeneratedColumn<int>(
    'interest_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _feesCentavosMeta = const VerificationMeta(
    'feesCentavos',
  );
  @override
  late final GeneratedColumn<int> feesCentavos = GeneratedColumn<int>(
    'fees_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PHP'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventId,
    liabilityId,
    signedPrincipalCentavos,
    interestCentavos,
    feesCentavos,
    currency,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'debt_effects';
  @override
  VerificationContext validateIntegrity(
    Insertable<DebtEffect> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('liability_id')) {
      context.handle(
        _liabilityIdMeta,
        liabilityId.isAcceptableOrUnknown(
          data['liability_id']!,
          _liabilityIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_liabilityIdMeta);
    }
    if (data.containsKey('signed_principal_centavos')) {
      context.handle(
        _signedPrincipalCentavosMeta,
        signedPrincipalCentavos.isAcceptableOrUnknown(
          data['signed_principal_centavos']!,
          _signedPrincipalCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_signedPrincipalCentavosMeta);
    }
    if (data.containsKey('interest_centavos')) {
      context.handle(
        _interestCentavosMeta,
        interestCentavos.isAcceptableOrUnknown(
          data['interest_centavos']!,
          _interestCentavosMeta,
        ),
      );
    }
    if (data.containsKey('fees_centavos')) {
      context.handle(
        _feesCentavosMeta,
        feesCentavos.isAcceptableOrUnknown(
          data['fees_centavos']!,
          _feesCentavosMeta,
        ),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DebtEffect map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DebtEffect(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      liabilityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}liability_id'],
      )!,
      signedPrincipalCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}signed_principal_centavos'],
      )!,
      interestCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interest_centavos'],
      )!,
      feesCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fees_centavos'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
    );
  }

  @override
  $DebtEffectsTable createAlias(String alias) {
    return $DebtEffectsTable(attachedDatabase, alias);
  }
}

class DebtEffect extends DataClass implements Insertable<DebtEffect> {
  final String id;
  final String eventId;
  final String liabilityId;
  final int signedPrincipalCentavos;
  final int interestCentavos;
  final int feesCentavos;
  final String currency;
  const DebtEffect({
    required this.id,
    required this.eventId,
    required this.liabilityId,
    required this.signedPrincipalCentavos,
    required this.interestCentavos,
    required this.feesCentavos,
    required this.currency,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_id'] = Variable<String>(eventId);
    map['liability_id'] = Variable<String>(liabilityId);
    map['signed_principal_centavos'] = Variable<int>(signedPrincipalCentavos);
    map['interest_centavos'] = Variable<int>(interestCentavos);
    map['fees_centavos'] = Variable<int>(feesCentavos);
    map['currency'] = Variable<String>(currency);
    return map;
  }

  DebtEffectsCompanion toCompanion(bool nullToAbsent) {
    return DebtEffectsCompanion(
      id: Value(id),
      eventId: Value(eventId),
      liabilityId: Value(liabilityId),
      signedPrincipalCentavos: Value(signedPrincipalCentavos),
      interestCentavos: Value(interestCentavos),
      feesCentavos: Value(feesCentavos),
      currency: Value(currency),
    );
  }

  factory DebtEffect.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DebtEffect(
      id: serializer.fromJson<String>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      liabilityId: serializer.fromJson<String>(json['liabilityId']),
      signedPrincipalCentavos: serializer.fromJson<int>(
        json['signedPrincipalCentavos'],
      ),
      interestCentavos: serializer.fromJson<int>(json['interestCentavos']),
      feesCentavos: serializer.fromJson<int>(json['feesCentavos']),
      currency: serializer.fromJson<String>(json['currency']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventId': serializer.toJson<String>(eventId),
      'liabilityId': serializer.toJson<String>(liabilityId),
      'signedPrincipalCentavos': serializer.toJson<int>(
        signedPrincipalCentavos,
      ),
      'interestCentavos': serializer.toJson<int>(interestCentavos),
      'feesCentavos': serializer.toJson<int>(feesCentavos),
      'currency': serializer.toJson<String>(currency),
    };
  }

  DebtEffect copyWith({
    String? id,
    String? eventId,
    String? liabilityId,
    int? signedPrincipalCentavos,
    int? interestCentavos,
    int? feesCentavos,
    String? currency,
  }) => DebtEffect(
    id: id ?? this.id,
    eventId: eventId ?? this.eventId,
    liabilityId: liabilityId ?? this.liabilityId,
    signedPrincipalCentavos:
        signedPrincipalCentavos ?? this.signedPrincipalCentavos,
    interestCentavos: interestCentavos ?? this.interestCentavos,
    feesCentavos: feesCentavos ?? this.feesCentavos,
    currency: currency ?? this.currency,
  );
  DebtEffect copyWithCompanion(DebtEffectsCompanion data) {
    return DebtEffect(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      liabilityId: data.liabilityId.present
          ? data.liabilityId.value
          : this.liabilityId,
      signedPrincipalCentavos: data.signedPrincipalCentavos.present
          ? data.signedPrincipalCentavos.value
          : this.signedPrincipalCentavos,
      interestCentavos: data.interestCentavos.present
          ? data.interestCentavos.value
          : this.interestCentavos,
      feesCentavos: data.feesCentavos.present
          ? data.feesCentavos.value
          : this.feesCentavos,
      currency: data.currency.present ? data.currency.value : this.currency,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DebtEffect(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('liabilityId: $liabilityId, ')
          ..write('signedPrincipalCentavos: $signedPrincipalCentavos, ')
          ..write('interestCentavos: $interestCentavos, ')
          ..write('feesCentavos: $feesCentavos, ')
          ..write('currency: $currency')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    eventId,
    liabilityId,
    signedPrincipalCentavos,
    interestCentavos,
    feesCentavos,
    currency,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DebtEffect &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.liabilityId == this.liabilityId &&
          other.signedPrincipalCentavos == this.signedPrincipalCentavos &&
          other.interestCentavos == this.interestCentavos &&
          other.feesCentavos == this.feesCentavos &&
          other.currency == this.currency);
}

class DebtEffectsCompanion extends UpdateCompanion<DebtEffect> {
  final Value<String> id;
  final Value<String> eventId;
  final Value<String> liabilityId;
  final Value<int> signedPrincipalCentavos;
  final Value<int> interestCentavos;
  final Value<int> feesCentavos;
  final Value<String> currency;
  final Value<int> rowid;
  const DebtEffectsCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.liabilityId = const Value.absent(),
    this.signedPrincipalCentavos = const Value.absent(),
    this.interestCentavos = const Value.absent(),
    this.feesCentavos = const Value.absent(),
    this.currency = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DebtEffectsCompanion.insert({
    required String id,
    required String eventId,
    required String liabilityId,
    required int signedPrincipalCentavos,
    this.interestCentavos = const Value.absent(),
    this.feesCentavos = const Value.absent(),
    this.currency = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       eventId = Value(eventId),
       liabilityId = Value(liabilityId),
       signedPrincipalCentavos = Value(signedPrincipalCentavos);
  static Insertable<DebtEffect> custom({
    Expression<String>? id,
    Expression<String>? eventId,
    Expression<String>? liabilityId,
    Expression<int>? signedPrincipalCentavos,
    Expression<int>? interestCentavos,
    Expression<int>? feesCentavos,
    Expression<String>? currency,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (liabilityId != null) 'liability_id': liabilityId,
      if (signedPrincipalCentavos != null)
        'signed_principal_centavos': signedPrincipalCentavos,
      if (interestCentavos != null) 'interest_centavos': interestCentavos,
      if (feesCentavos != null) 'fees_centavos': feesCentavos,
      if (currency != null) 'currency': currency,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DebtEffectsCompanion copyWith({
    Value<String>? id,
    Value<String>? eventId,
    Value<String>? liabilityId,
    Value<int>? signedPrincipalCentavos,
    Value<int>? interestCentavos,
    Value<int>? feesCentavos,
    Value<String>? currency,
    Value<int>? rowid,
  }) {
    return DebtEffectsCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      liabilityId: liabilityId ?? this.liabilityId,
      signedPrincipalCentavos:
          signedPrincipalCentavos ?? this.signedPrincipalCentavos,
      interestCentavos: interestCentavos ?? this.interestCentavos,
      feesCentavos: feesCentavos ?? this.feesCentavos,
      currency: currency ?? this.currency,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (liabilityId.present) {
      map['liability_id'] = Variable<String>(liabilityId.value);
    }
    if (signedPrincipalCentavos.present) {
      map['signed_principal_centavos'] = Variable<int>(
        signedPrincipalCentavos.value,
      );
    }
    if (interestCentavos.present) {
      map['interest_centavos'] = Variable<int>(interestCentavos.value);
    }
    if (feesCentavos.present) {
      map['fees_centavos'] = Variable<int>(feesCentavos.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DebtEffectsCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('liabilityId: $liabilityId, ')
          ..write('signedPrincipalCentavos: $signedPrincipalCentavos, ')
          ..write('interestCentavos: $interestCentavos, ')
          ..write('feesCentavos: $feesCentavos, ')
          ..write('currency: $currency, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObligationTemplatesTable extends ObligationTemplates
    with TableInfo<$ObligationTemplatesTable, ObligationTemplate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObligationTemplatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('bill'),
  );
  static const VerificationMeta _amountCentavosMeta = const VerificationMeta(
    'amountCentavos',
  );
  @override
  late final GeneratedColumn<int> amountCentavos = GeneratedColumn<int>(
    'amount_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PHP'),
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta(
    'frequency',
  );
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anchorLocalDateMeta = const VerificationMeta(
    'anchorLocalDate',
  );
  @override
  late final GeneratedColumn<String> anchorLocalDate = GeneratedColumn<String>(
    'anchor_local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nominalDay1Meta = const VerificationMeta(
    'nominalDay1',
  );
  @override
  late final GeneratedColumn<int> nominalDay1 = GeneratedColumn<int>(
    'nominal_day1',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nominalDay2Meta = const VerificationMeta(
    'nominalDay2',
  );
  @override
  late final GeneratedColumn<int> nominalDay2 = GeneratedColumn<int>(
    'nominal_day2',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _scheduleRevisionMeta = const VerificationMeta(
    'scheduleRevision',
  );
  @override
  late final GeneratedColumn<int> scheduleRevision = GeneratedColumn<int>(
    'schedule_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _liabilityIdMeta = const VerificationMeta(
    'liabilityId',
  );
  @override
  late final GeneratedColumn<String> liabilityId = GeneratedColumn<String>(
    'liability_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES liabilities (id)',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES spending_categories (id)',
    ),
  );
  static const VerificationMeta _archivedAtUtcMeta = const VerificationMeta(
    'archivedAtUtc',
  );
  @override
  late final GeneratedColumn<String> archivedAtUtc = GeneratedColumn<String>(
    'archived_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    kind,
    amountCentavos,
    currency,
    frequency,
    anchorLocalDate,
    nominalDay1,
    nominalDay2,
    scheduleRevision,
    timezone,
    liabilityId,
    categoryId,
    archivedAtUtc,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'obligation_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<ObligationTemplate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    }
    if (data.containsKey('amount_centavos')) {
      context.handle(
        _amountCentavosMeta,
        amountCentavos.isAcceptableOrUnknown(
          data['amount_centavos']!,
          _amountCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountCentavosMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('frequency')) {
      context.handle(
        _frequencyMeta,
        frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta),
      );
    } else if (isInserting) {
      context.missing(_frequencyMeta);
    }
    if (data.containsKey('anchor_local_date')) {
      context.handle(
        _anchorLocalDateMeta,
        anchorLocalDate.isAcceptableOrUnknown(
          data['anchor_local_date']!,
          _anchorLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_anchorLocalDateMeta);
    }
    if (data.containsKey('nominal_day1')) {
      context.handle(
        _nominalDay1Meta,
        nominalDay1.isAcceptableOrUnknown(
          data['nominal_day1']!,
          _nominalDay1Meta,
        ),
      );
    }
    if (data.containsKey('nominal_day2')) {
      context.handle(
        _nominalDay2Meta,
        nominalDay2.isAcceptableOrUnknown(
          data['nominal_day2']!,
          _nominalDay2Meta,
        ),
      );
    }
    if (data.containsKey('schedule_revision')) {
      context.handle(
        _scheduleRevisionMeta,
        scheduleRevision.isAcceptableOrUnknown(
          data['schedule_revision']!,
          _scheduleRevisionMeta,
        ),
      );
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('liability_id')) {
      context.handle(
        _liabilityIdMeta,
        liabilityId.isAcceptableOrUnknown(
          data['liability_id']!,
          _liabilityIdMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('archived_at_utc')) {
      context.handle(
        _archivedAtUtcMeta,
        archivedAtUtc.isAcceptableOrUnknown(
          data['archived_at_utc']!,
          _archivedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ObligationTemplate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ObligationTemplate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      amountCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_centavos'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      frequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency'],
      )!,
      anchorLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor_local_date'],
      )!,
      nominalDay1: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nominal_day1'],
      ),
      nominalDay2: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nominal_day2'],
      ),
      scheduleRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schedule_revision'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      liabilityId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}liability_id'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      archivedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at_utc'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $ObligationTemplatesTable createAlias(String alias) {
    return $ObligationTemplatesTable(attachedDatabase, alias);
  }
}

class ObligationTemplate extends DataClass
    implements Insertable<ObligationTemplate> {
  final String id;
  final String name;
  final String kind;
  final int amountCentavos;
  final String currency;
  final String frequency;
  final String anchorLocalDate;
  final int? nominalDay1;
  final int? nominalDay2;
  final int scheduleRevision;
  final String timezone;
  final String? liabilityId;
  final String? categoryId;
  final String? archivedAtUtc;
  final String createdAtUtc;
  const ObligationTemplate({
    required this.id,
    required this.name,
    required this.kind,
    required this.amountCentavos,
    required this.currency,
    required this.frequency,
    required this.anchorLocalDate,
    this.nominalDay1,
    this.nominalDay2,
    required this.scheduleRevision,
    required this.timezone,
    this.liabilityId,
    this.categoryId,
    this.archivedAtUtc,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['amount_centavos'] = Variable<int>(amountCentavos);
    map['currency'] = Variable<String>(currency);
    map['frequency'] = Variable<String>(frequency);
    map['anchor_local_date'] = Variable<String>(anchorLocalDate);
    if (!nullToAbsent || nominalDay1 != null) {
      map['nominal_day1'] = Variable<int>(nominalDay1);
    }
    if (!nullToAbsent || nominalDay2 != null) {
      map['nominal_day2'] = Variable<int>(nominalDay2);
    }
    map['schedule_revision'] = Variable<int>(scheduleRevision);
    map['timezone'] = Variable<String>(timezone);
    if (!nullToAbsent || liabilityId != null) {
      map['liability_id'] = Variable<String>(liabilityId);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || archivedAtUtc != null) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc);
    }
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  ObligationTemplatesCompanion toCompanion(bool nullToAbsent) {
    return ObligationTemplatesCompanion(
      id: Value(id),
      name: Value(name),
      kind: Value(kind),
      amountCentavos: Value(amountCentavos),
      currency: Value(currency),
      frequency: Value(frequency),
      anchorLocalDate: Value(anchorLocalDate),
      nominalDay1: nominalDay1 == null && nullToAbsent
          ? const Value.absent()
          : Value(nominalDay1),
      nominalDay2: nominalDay2 == null && nullToAbsent
          ? const Value.absent()
          : Value(nominalDay2),
      scheduleRevision: Value(scheduleRevision),
      timezone: Value(timezone),
      liabilityId: liabilityId == null && nullToAbsent
          ? const Value.absent()
          : Value(liabilityId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      archivedAtUtc: archivedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAtUtc),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory ObligationTemplate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ObligationTemplate(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      amountCentavos: serializer.fromJson<int>(json['amountCentavos']),
      currency: serializer.fromJson<String>(json['currency']),
      frequency: serializer.fromJson<String>(json['frequency']),
      anchorLocalDate: serializer.fromJson<String>(json['anchorLocalDate']),
      nominalDay1: serializer.fromJson<int?>(json['nominalDay1']),
      nominalDay2: serializer.fromJson<int?>(json['nominalDay2']),
      scheduleRevision: serializer.fromJson<int>(json['scheduleRevision']),
      timezone: serializer.fromJson<String>(json['timezone']),
      liabilityId: serializer.fromJson<String?>(json['liabilityId']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      archivedAtUtc: serializer.fromJson<String?>(json['archivedAtUtc']),
      createdAtUtc: serializer.fromJson<String>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'amountCentavos': serializer.toJson<int>(amountCentavos),
      'currency': serializer.toJson<String>(currency),
      'frequency': serializer.toJson<String>(frequency),
      'anchorLocalDate': serializer.toJson<String>(anchorLocalDate),
      'nominalDay1': serializer.toJson<int?>(nominalDay1),
      'nominalDay2': serializer.toJson<int?>(nominalDay2),
      'scheduleRevision': serializer.toJson<int>(scheduleRevision),
      'timezone': serializer.toJson<String>(timezone),
      'liabilityId': serializer.toJson<String?>(liabilityId),
      'categoryId': serializer.toJson<String?>(categoryId),
      'archivedAtUtc': serializer.toJson<String?>(archivedAtUtc),
      'createdAtUtc': serializer.toJson<String>(createdAtUtc),
    };
  }

  ObligationTemplate copyWith({
    String? id,
    String? name,
    String? kind,
    int? amountCentavos,
    String? currency,
    String? frequency,
    String? anchorLocalDate,
    Value<int?> nominalDay1 = const Value.absent(),
    Value<int?> nominalDay2 = const Value.absent(),
    int? scheduleRevision,
    String? timezone,
    Value<String?> liabilityId = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    Value<String?> archivedAtUtc = const Value.absent(),
    String? createdAtUtc,
  }) => ObligationTemplate(
    id: id ?? this.id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    amountCentavos: amountCentavos ?? this.amountCentavos,
    currency: currency ?? this.currency,
    frequency: frequency ?? this.frequency,
    anchorLocalDate: anchorLocalDate ?? this.anchorLocalDate,
    nominalDay1: nominalDay1.present ? nominalDay1.value : this.nominalDay1,
    nominalDay2: nominalDay2.present ? nominalDay2.value : this.nominalDay2,
    scheduleRevision: scheduleRevision ?? this.scheduleRevision,
    timezone: timezone ?? this.timezone,
    liabilityId: liabilityId.present ? liabilityId.value : this.liabilityId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    archivedAtUtc: archivedAtUtc.present
        ? archivedAtUtc.value
        : this.archivedAtUtc,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  ObligationTemplate copyWithCompanion(ObligationTemplatesCompanion data) {
    return ObligationTemplate(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      amountCentavos: data.amountCentavos.present
          ? data.amountCentavos.value
          : this.amountCentavos,
      currency: data.currency.present ? data.currency.value : this.currency,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      anchorLocalDate: data.anchorLocalDate.present
          ? data.anchorLocalDate.value
          : this.anchorLocalDate,
      nominalDay1: data.nominalDay1.present
          ? data.nominalDay1.value
          : this.nominalDay1,
      nominalDay2: data.nominalDay2.present
          ? data.nominalDay2.value
          : this.nominalDay2,
      scheduleRevision: data.scheduleRevision.present
          ? data.scheduleRevision.value
          : this.scheduleRevision,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      liabilityId: data.liabilityId.present
          ? data.liabilityId.value
          : this.liabilityId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      archivedAtUtc: data.archivedAtUtc.present
          ? data.archivedAtUtc.value
          : this.archivedAtUtc,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ObligationTemplate(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('amountCentavos: $amountCentavos, ')
          ..write('currency: $currency, ')
          ..write('frequency: $frequency, ')
          ..write('anchorLocalDate: $anchorLocalDate, ')
          ..write('nominalDay1: $nominalDay1, ')
          ..write('nominalDay2: $nominalDay2, ')
          ..write('scheduleRevision: $scheduleRevision, ')
          ..write('timezone: $timezone, ')
          ..write('liabilityId: $liabilityId, ')
          ..write('categoryId: $categoryId, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    kind,
    amountCentavos,
    currency,
    frequency,
    anchorLocalDate,
    nominalDay1,
    nominalDay2,
    scheduleRevision,
    timezone,
    liabilityId,
    categoryId,
    archivedAtUtc,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ObligationTemplate &&
          other.id == this.id &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.amountCentavos == this.amountCentavos &&
          other.currency == this.currency &&
          other.frequency == this.frequency &&
          other.anchorLocalDate == this.anchorLocalDate &&
          other.nominalDay1 == this.nominalDay1 &&
          other.nominalDay2 == this.nominalDay2 &&
          other.scheduleRevision == this.scheduleRevision &&
          other.timezone == this.timezone &&
          other.liabilityId == this.liabilityId &&
          other.categoryId == this.categoryId &&
          other.archivedAtUtc == this.archivedAtUtc &&
          other.createdAtUtc == this.createdAtUtc);
}

class ObligationTemplatesCompanion extends UpdateCompanion<ObligationTemplate> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> kind;
  final Value<int> amountCentavos;
  final Value<String> currency;
  final Value<String> frequency;
  final Value<String> anchorLocalDate;
  final Value<int?> nominalDay1;
  final Value<int?> nominalDay2;
  final Value<int> scheduleRevision;
  final Value<String> timezone;
  final Value<String?> liabilityId;
  final Value<String?> categoryId;
  final Value<String?> archivedAtUtc;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const ObligationTemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.amountCentavos = const Value.absent(),
    this.currency = const Value.absent(),
    this.frequency = const Value.absent(),
    this.anchorLocalDate = const Value.absent(),
    this.nominalDay1 = const Value.absent(),
    this.nominalDay2 = const Value.absent(),
    this.scheduleRevision = const Value.absent(),
    this.timezone = const Value.absent(),
    this.liabilityId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObligationTemplatesCompanion.insert({
    required String id,
    required String name,
    this.kind = const Value.absent(),
    required int amountCentavos,
    this.currency = const Value.absent(),
    required String frequency,
    required String anchorLocalDate,
    this.nominalDay1 = const Value.absent(),
    this.nominalDay2 = const Value.absent(),
    this.scheduleRevision = const Value.absent(),
    required String timezone,
    this.liabilityId = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       amountCentavos = Value(amountCentavos),
       frequency = Value(frequency),
       anchorLocalDate = Value(anchorLocalDate),
       timezone = Value(timezone),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<ObligationTemplate> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<int>? amountCentavos,
    Expression<String>? currency,
    Expression<String>? frequency,
    Expression<String>? anchorLocalDate,
    Expression<int>? nominalDay1,
    Expression<int>? nominalDay2,
    Expression<int>? scheduleRevision,
    Expression<String>? timezone,
    Expression<String>? liabilityId,
    Expression<String>? categoryId,
    Expression<String>? archivedAtUtc,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (amountCentavos != null) 'amount_centavos': amountCentavos,
      if (currency != null) 'currency': currency,
      if (frequency != null) 'frequency': frequency,
      if (anchorLocalDate != null) 'anchor_local_date': anchorLocalDate,
      if (nominalDay1 != null) 'nominal_day1': nominalDay1,
      if (nominalDay2 != null) 'nominal_day2': nominalDay2,
      if (scheduleRevision != null) 'schedule_revision': scheduleRevision,
      if (timezone != null) 'timezone': timezone,
      if (liabilityId != null) 'liability_id': liabilityId,
      if (categoryId != null) 'category_id': categoryId,
      if (archivedAtUtc != null) 'archived_at_utc': archivedAtUtc,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObligationTemplatesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? kind,
    Value<int>? amountCentavos,
    Value<String>? currency,
    Value<String>? frequency,
    Value<String>? anchorLocalDate,
    Value<int?>? nominalDay1,
    Value<int?>? nominalDay2,
    Value<int>? scheduleRevision,
    Value<String>? timezone,
    Value<String?>? liabilityId,
    Value<String?>? categoryId,
    Value<String?>? archivedAtUtc,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return ObligationTemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      amountCentavos: amountCentavos ?? this.amountCentavos,
      currency: currency ?? this.currency,
      frequency: frequency ?? this.frequency,
      anchorLocalDate: anchorLocalDate ?? this.anchorLocalDate,
      nominalDay1: nominalDay1 ?? this.nominalDay1,
      nominalDay2: nominalDay2 ?? this.nominalDay2,
      scheduleRevision: scheduleRevision ?? this.scheduleRevision,
      timezone: timezone ?? this.timezone,
      liabilityId: liabilityId ?? this.liabilityId,
      categoryId: categoryId ?? this.categoryId,
      archivedAtUtc: archivedAtUtc ?? this.archivedAtUtc,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (amountCentavos.present) {
      map['amount_centavos'] = Variable<int>(amountCentavos.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (anchorLocalDate.present) {
      map['anchor_local_date'] = Variable<String>(anchorLocalDate.value);
    }
    if (nominalDay1.present) {
      map['nominal_day1'] = Variable<int>(nominalDay1.value);
    }
    if (nominalDay2.present) {
      map['nominal_day2'] = Variable<int>(nominalDay2.value);
    }
    if (scheduleRevision.present) {
      map['schedule_revision'] = Variable<int>(scheduleRevision.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (liabilityId.present) {
      map['liability_id'] = Variable<String>(liabilityId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (archivedAtUtc.present) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObligationTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('amountCentavos: $amountCentavos, ')
          ..write('currency: $currency, ')
          ..write('frequency: $frequency, ')
          ..write('anchorLocalDate: $anchorLocalDate, ')
          ..write('nominalDay1: $nominalDay1, ')
          ..write('nominalDay2: $nominalDay2, ')
          ..write('scheduleRevision: $scheduleRevision, ')
          ..write('timezone: $timezone, ')
          ..write('liabilityId: $liabilityId, ')
          ..write('categoryId: $categoryId, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ObligationOccurrencesTable extends ObligationOccurrences
    with TableInfo<$ObligationOccurrencesTable, ObligationOccurrence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ObligationOccurrencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<String> templateId = GeneratedColumn<String>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES obligation_templates (id)',
    ),
  );
  static const VerificationMeta _occurrenceKeyMeta = const VerificationMeta(
    'occurrenceKey',
  );
  @override
  late final GeneratedColumn<String> occurrenceKey = GeneratedColumn<String>(
    'occurrence_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleRevisionMeta = const VerificationMeta(
    'scheduleRevision',
  );
  @override
  late final GeneratedColumn<int> scheduleRevision = GeneratedColumn<int>(
    'schedule_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueLocalDateMeta = const VerificationMeta(
    'dueLocalDate',
  );
  @override
  late final GeneratedColumn<String> dueLocalDate = GeneratedColumn<String>(
    'due_local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueAmountCentavosMeta = const VerificationMeta(
    'dueAmountCentavos',
  );
  @override
  late final GeneratedColumn<int> dueAmountCentavos = GeneratedColumn<int>(
    'due_amount_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PHP'),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    templateId,
    occurrenceKey,
    scheduleRevision,
    dueLocalDate,
    dueAmountCentavos,
    currency,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'obligation_occurrences';
  @override
  VerificationContext validateIntegrity(
    Insertable<ObligationOccurrence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('occurrence_key')) {
      context.handle(
        _occurrenceKeyMeta,
        occurrenceKey.isAcceptableOrUnknown(
          data['occurrence_key']!,
          _occurrenceKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceKeyMeta);
    }
    if (data.containsKey('schedule_revision')) {
      context.handle(
        _scheduleRevisionMeta,
        scheduleRevision.isAcceptableOrUnknown(
          data['schedule_revision']!,
          _scheduleRevisionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduleRevisionMeta);
    }
    if (data.containsKey('due_local_date')) {
      context.handle(
        _dueLocalDateMeta,
        dueLocalDate.isAcceptableOrUnknown(
          data['due_local_date']!,
          _dueLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dueLocalDateMeta);
    }
    if (data.containsKey('due_amount_centavos')) {
      context.handle(
        _dueAmountCentavosMeta,
        dueAmountCentavos.isAcceptableOrUnknown(
          data['due_amount_centavos']!,
          _dueAmountCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dueAmountCentavosMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ObligationOccurrence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ObligationOccurrence(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}template_id'],
      )!,
      occurrenceKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_key'],
      )!,
      scheduleRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schedule_revision'],
      )!,
      dueLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}due_local_date'],
      )!,
      dueAmountCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_amount_centavos'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $ObligationOccurrencesTable createAlias(String alias) {
    return $ObligationOccurrencesTable(attachedDatabase, alias);
  }
}

class ObligationOccurrence extends DataClass
    implements Insertable<ObligationOccurrence> {
  final String id;
  final String templateId;
  final String occurrenceKey;
  final int scheduleRevision;
  final String dueLocalDate;
  final int dueAmountCentavos;
  final String currency;
  final String createdAtUtc;
  const ObligationOccurrence({
    required this.id,
    required this.templateId,
    required this.occurrenceKey,
    required this.scheduleRevision,
    required this.dueLocalDate,
    required this.dueAmountCentavos,
    required this.currency,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['template_id'] = Variable<String>(templateId);
    map['occurrence_key'] = Variable<String>(occurrenceKey);
    map['schedule_revision'] = Variable<int>(scheduleRevision);
    map['due_local_date'] = Variable<String>(dueLocalDate);
    map['due_amount_centavos'] = Variable<int>(dueAmountCentavos);
    map['currency'] = Variable<String>(currency);
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  ObligationOccurrencesCompanion toCompanion(bool nullToAbsent) {
    return ObligationOccurrencesCompanion(
      id: Value(id),
      templateId: Value(templateId),
      occurrenceKey: Value(occurrenceKey),
      scheduleRevision: Value(scheduleRevision),
      dueLocalDate: Value(dueLocalDate),
      dueAmountCentavos: Value(dueAmountCentavos),
      currency: Value(currency),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory ObligationOccurrence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ObligationOccurrence(
      id: serializer.fromJson<String>(json['id']),
      templateId: serializer.fromJson<String>(json['templateId']),
      occurrenceKey: serializer.fromJson<String>(json['occurrenceKey']),
      scheduleRevision: serializer.fromJson<int>(json['scheduleRevision']),
      dueLocalDate: serializer.fromJson<String>(json['dueLocalDate']),
      dueAmountCentavos: serializer.fromJson<int>(json['dueAmountCentavos']),
      currency: serializer.fromJson<String>(json['currency']),
      createdAtUtc: serializer.fromJson<String>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'templateId': serializer.toJson<String>(templateId),
      'occurrenceKey': serializer.toJson<String>(occurrenceKey),
      'scheduleRevision': serializer.toJson<int>(scheduleRevision),
      'dueLocalDate': serializer.toJson<String>(dueLocalDate),
      'dueAmountCentavos': serializer.toJson<int>(dueAmountCentavos),
      'currency': serializer.toJson<String>(currency),
      'createdAtUtc': serializer.toJson<String>(createdAtUtc),
    };
  }

  ObligationOccurrence copyWith({
    String? id,
    String? templateId,
    String? occurrenceKey,
    int? scheduleRevision,
    String? dueLocalDate,
    int? dueAmountCentavos,
    String? currency,
    String? createdAtUtc,
  }) => ObligationOccurrence(
    id: id ?? this.id,
    templateId: templateId ?? this.templateId,
    occurrenceKey: occurrenceKey ?? this.occurrenceKey,
    scheduleRevision: scheduleRevision ?? this.scheduleRevision,
    dueLocalDate: dueLocalDate ?? this.dueLocalDate,
    dueAmountCentavos: dueAmountCentavos ?? this.dueAmountCentavos,
    currency: currency ?? this.currency,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  ObligationOccurrence copyWithCompanion(ObligationOccurrencesCompanion data) {
    return ObligationOccurrence(
      id: data.id.present ? data.id.value : this.id,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      occurrenceKey: data.occurrenceKey.present
          ? data.occurrenceKey.value
          : this.occurrenceKey,
      scheduleRevision: data.scheduleRevision.present
          ? data.scheduleRevision.value
          : this.scheduleRevision,
      dueLocalDate: data.dueLocalDate.present
          ? data.dueLocalDate.value
          : this.dueLocalDate,
      dueAmountCentavos: data.dueAmountCentavos.present
          ? data.dueAmountCentavos.value
          : this.dueAmountCentavos,
      currency: data.currency.present ? data.currency.value : this.currency,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ObligationOccurrence(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('occurrenceKey: $occurrenceKey, ')
          ..write('scheduleRevision: $scheduleRevision, ')
          ..write('dueLocalDate: $dueLocalDate, ')
          ..write('dueAmountCentavos: $dueAmountCentavos, ')
          ..write('currency: $currency, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    templateId,
    occurrenceKey,
    scheduleRevision,
    dueLocalDate,
    dueAmountCentavos,
    currency,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ObligationOccurrence &&
          other.id == this.id &&
          other.templateId == this.templateId &&
          other.occurrenceKey == this.occurrenceKey &&
          other.scheduleRevision == this.scheduleRevision &&
          other.dueLocalDate == this.dueLocalDate &&
          other.dueAmountCentavos == this.dueAmountCentavos &&
          other.currency == this.currency &&
          other.createdAtUtc == this.createdAtUtc);
}

class ObligationOccurrencesCompanion
    extends UpdateCompanion<ObligationOccurrence> {
  final Value<String> id;
  final Value<String> templateId;
  final Value<String> occurrenceKey;
  final Value<int> scheduleRevision;
  final Value<String> dueLocalDate;
  final Value<int> dueAmountCentavos;
  final Value<String> currency;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const ObligationOccurrencesCompanion({
    this.id = const Value.absent(),
    this.templateId = const Value.absent(),
    this.occurrenceKey = const Value.absent(),
    this.scheduleRevision = const Value.absent(),
    this.dueLocalDate = const Value.absent(),
    this.dueAmountCentavos = const Value.absent(),
    this.currency = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ObligationOccurrencesCompanion.insert({
    required String id,
    required String templateId,
    required String occurrenceKey,
    required int scheduleRevision,
    required String dueLocalDate,
    required int dueAmountCentavos,
    this.currency = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       templateId = Value(templateId),
       occurrenceKey = Value(occurrenceKey),
       scheduleRevision = Value(scheduleRevision),
       dueLocalDate = Value(dueLocalDate),
       dueAmountCentavos = Value(dueAmountCentavos),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<ObligationOccurrence> custom({
    Expression<String>? id,
    Expression<String>? templateId,
    Expression<String>? occurrenceKey,
    Expression<int>? scheduleRevision,
    Expression<String>? dueLocalDate,
    Expression<int>? dueAmountCentavos,
    Expression<String>? currency,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (templateId != null) 'template_id': templateId,
      if (occurrenceKey != null) 'occurrence_key': occurrenceKey,
      if (scheduleRevision != null) 'schedule_revision': scheduleRevision,
      if (dueLocalDate != null) 'due_local_date': dueLocalDate,
      if (dueAmountCentavos != null) 'due_amount_centavos': dueAmountCentavos,
      if (currency != null) 'currency': currency,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ObligationOccurrencesCompanion copyWith({
    Value<String>? id,
    Value<String>? templateId,
    Value<String>? occurrenceKey,
    Value<int>? scheduleRevision,
    Value<String>? dueLocalDate,
    Value<int>? dueAmountCentavos,
    Value<String>? currency,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return ObligationOccurrencesCompanion(
      id: id ?? this.id,
      templateId: templateId ?? this.templateId,
      occurrenceKey: occurrenceKey ?? this.occurrenceKey,
      scheduleRevision: scheduleRevision ?? this.scheduleRevision,
      dueLocalDate: dueLocalDate ?? this.dueLocalDate,
      dueAmountCentavos: dueAmountCentavos ?? this.dueAmountCentavos,
      currency: currency ?? this.currency,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<String>(templateId.value);
    }
    if (occurrenceKey.present) {
      map['occurrence_key'] = Variable<String>(occurrenceKey.value);
    }
    if (scheduleRevision.present) {
      map['schedule_revision'] = Variable<int>(scheduleRevision.value);
    }
    if (dueLocalDate.present) {
      map['due_local_date'] = Variable<String>(dueLocalDate.value);
    }
    if (dueAmountCentavos.present) {
      map['due_amount_centavos'] = Variable<int>(dueAmountCentavos.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ObligationOccurrencesCompanion(')
          ..write('id: $id, ')
          ..write('templateId: $templateId, ')
          ..write('occurrenceKey: $occurrenceKey, ')
          ..write('scheduleRevision: $scheduleRevision, ')
          ..write('dueLocalDate: $dueLocalDate, ')
          ..write('dueAmountCentavos: $dueAmountCentavos, ')
          ..write('currency: $currency, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PaymentApplicationsTable extends PaymentApplications
    with TableInfo<$PaymentApplicationsTable, PaymentApplication> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PaymentApplicationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ledger_events (id)',
    ),
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  @override
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES obligation_occurrences (id)',
    ),
  );
  static const VerificationMeta _signedAmountCentavosMeta =
      const VerificationMeta('signedAmountCentavos');
  @override
  late final GeneratedColumn<int> signedAmountCentavos = GeneratedColumn<int>(
    'signed_amount_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PHP'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventId,
    occurrenceId,
    signedAmountCentavos,
    currency,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payment_applications';
  @override
  VerificationContext validateIntegrity(
    Insertable<PaymentApplication> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceIdMeta);
    }
    if (data.containsKey('signed_amount_centavos')) {
      context.handle(
        _signedAmountCentavosMeta,
        signedAmountCentavos.isAcceptableOrUnknown(
          data['signed_amount_centavos']!,
          _signedAmountCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_signedAmountCentavosMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PaymentApplication map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PaymentApplication(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      )!,
      signedAmountCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}signed_amount_centavos'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
    );
  }

  @override
  $PaymentApplicationsTable createAlias(String alias) {
    return $PaymentApplicationsTable(attachedDatabase, alias);
  }
}

class PaymentApplication extends DataClass
    implements Insertable<PaymentApplication> {
  final String id;
  final String eventId;
  final String occurrenceId;
  final int signedAmountCentavos;
  final String currency;
  const PaymentApplication({
    required this.id,
    required this.eventId,
    required this.occurrenceId,
    required this.signedAmountCentavos,
    required this.currency,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_id'] = Variable<String>(eventId);
    map['occurrence_id'] = Variable<String>(occurrenceId);
    map['signed_amount_centavos'] = Variable<int>(signedAmountCentavos);
    map['currency'] = Variable<String>(currency);
    return map;
  }

  PaymentApplicationsCompanion toCompanion(bool nullToAbsent) {
    return PaymentApplicationsCompanion(
      id: Value(id),
      eventId: Value(eventId),
      occurrenceId: Value(occurrenceId),
      signedAmountCentavos: Value(signedAmountCentavos),
      currency: Value(currency),
    );
  }

  factory PaymentApplication.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PaymentApplication(
      id: serializer.fromJson<String>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      occurrenceId: serializer.fromJson<String>(json['occurrenceId']),
      signedAmountCentavos: serializer.fromJson<int>(
        json['signedAmountCentavos'],
      ),
      currency: serializer.fromJson<String>(json['currency']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventId': serializer.toJson<String>(eventId),
      'occurrenceId': serializer.toJson<String>(occurrenceId),
      'signedAmountCentavos': serializer.toJson<int>(signedAmountCentavos),
      'currency': serializer.toJson<String>(currency),
    };
  }

  PaymentApplication copyWith({
    String? id,
    String? eventId,
    String? occurrenceId,
    int? signedAmountCentavos,
    String? currency,
  }) => PaymentApplication(
    id: id ?? this.id,
    eventId: eventId ?? this.eventId,
    occurrenceId: occurrenceId ?? this.occurrenceId,
    signedAmountCentavos: signedAmountCentavos ?? this.signedAmountCentavos,
    currency: currency ?? this.currency,
  );
  PaymentApplication copyWithCompanion(PaymentApplicationsCompanion data) {
    return PaymentApplication(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      signedAmountCentavos: data.signedAmountCentavos.present
          ? data.signedAmountCentavos.value
          : this.signedAmountCentavos,
      currency: data.currency.present ? data.currency.value : this.currency,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PaymentApplication(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('signedAmountCentavos: $signedAmountCentavos, ')
          ..write('currency: $currency')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, eventId, occurrenceId, signedAmountCentavos, currency);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PaymentApplication &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.occurrenceId == this.occurrenceId &&
          other.signedAmountCentavos == this.signedAmountCentavos &&
          other.currency == this.currency);
}

class PaymentApplicationsCompanion extends UpdateCompanion<PaymentApplication> {
  final Value<String> id;
  final Value<String> eventId;
  final Value<String> occurrenceId;
  final Value<int> signedAmountCentavos;
  final Value<String> currency;
  final Value<int> rowid;
  const PaymentApplicationsCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.signedAmountCentavos = const Value.absent(),
    this.currency = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PaymentApplicationsCompanion.insert({
    required String id,
    required String eventId,
    required String occurrenceId,
    required int signedAmountCentavos,
    this.currency = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       eventId = Value(eventId),
       occurrenceId = Value(occurrenceId),
       signedAmountCentavos = Value(signedAmountCentavos);
  static Insertable<PaymentApplication> custom({
    Expression<String>? id,
    Expression<String>? eventId,
    Expression<String>? occurrenceId,
    Expression<int>? signedAmountCentavos,
    Expression<String>? currency,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (signedAmountCentavos != null)
        'signed_amount_centavos': signedAmountCentavos,
      if (currency != null) 'currency': currency,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PaymentApplicationsCompanion copyWith({
    Value<String>? id,
    Value<String>? eventId,
    Value<String>? occurrenceId,
    Value<int>? signedAmountCentavos,
    Value<String>? currency,
    Value<int>? rowid,
  }) {
    return PaymentApplicationsCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      signedAmountCentavos: signedAmountCentavos ?? this.signedAmountCentavos,
      currency: currency ?? this.currency,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (signedAmountCentavos.present) {
      map['signed_amount_centavos'] = Variable<int>(signedAmountCentavos.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PaymentApplicationsCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('signedAmountCentavos: $signedAmountCentavos, ')
          ..write('currency: $currency, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReservationMovementsTable extends ReservationMovements
    with TableInfo<$ReservationMovementsTable, ReservationMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReservationMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurrenceIdMeta = const VerificationMeta(
    'occurrenceId',
  );
  @override
  late final GeneratedColumn<String> occurrenceId = GeneratedColumn<String>(
    'occurrence_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES obligation_occurrences (id)',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES financial_accounts (id)',
    ),
  );
  static const VerificationMeta _signedAmountCentavosMeta =
      const VerificationMeta('signedAmountCentavos');
  @override
  late final GeneratedColumn<int> signedAmountCentavos = GeneratedColumn<int>(
    'signed_amount_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PHP'),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES ledger_events (id)',
    ),
  );
  static const VerificationMeta _commandIdMeta = const VerificationMeta(
    'commandId',
  );
  @override
  late final GeneratedColumn<String> commandId = GeneratedColumn<String>(
    'command_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES command_receipts (command_id)',
    ),
  );
  static const VerificationMeta _effectiveLocalDateMeta =
      const VerificationMeta('effectiveLocalDate');
  @override
  late final GeneratedColumn<String> effectiveLocalDate =
      GeneratedColumn<String>(
        'effective_local_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _postedAtUtcMeta = const VerificationMeta(
    'postedAtUtc',
  );
  @override
  late final GeneratedColumn<String> postedAtUtc = GeneratedColumn<String>(
    'posted_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurrenceId,
    accountId,
    signedAmountCentavos,
    currency,
    eventId,
    commandId,
    effectiveLocalDate,
    timezone,
    postedAtUtc,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reservation_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReservationMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurrence_id')) {
      context.handle(
        _occurrenceIdMeta,
        occurrenceId.isAcceptableOrUnknown(
          data['occurrence_id']!,
          _occurrenceIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurrenceIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('signed_amount_centavos')) {
      context.handle(
        _signedAmountCentavosMeta,
        signedAmountCentavos.isAcceptableOrUnknown(
          data['signed_amount_centavos']!,
          _signedAmountCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_signedAmountCentavosMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    }
    if (data.containsKey('command_id')) {
      context.handle(
        _commandIdMeta,
        commandId.isAcceptableOrUnknown(data['command_id']!, _commandIdMeta),
      );
    } else if (isInserting) {
      context.missing(_commandIdMeta);
    }
    if (data.containsKey('effective_local_date')) {
      context.handle(
        _effectiveLocalDateMeta,
        effectiveLocalDate.isAcceptableOrUnknown(
          data['effective_local_date']!,
          _effectiveLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveLocalDateMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('posted_at_utc')) {
      context.handle(
        _postedAtUtcMeta,
        postedAtUtc.isAcceptableOrUnknown(
          data['posted_at_utc']!,
          _postedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_postedAtUtcMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReservationMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReservationMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurrenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}occurrence_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      signedAmountCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}signed_amount_centavos'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      ),
      commandId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}command_id'],
      )!,
      effectiveLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_local_date'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      postedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posted_at_utc'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $ReservationMovementsTable createAlias(String alias) {
    return $ReservationMovementsTable(attachedDatabase, alias);
  }
}

class ReservationMovement extends DataClass
    implements Insertable<ReservationMovement> {
  final String id;
  final String occurrenceId;
  final String accountId;
  final int signedAmountCentavos;
  final String currency;
  final String? eventId;
  final String commandId;
  final String effectiveLocalDate;
  final String timezone;
  final String postedAtUtc;
  final String? note;
  const ReservationMovement({
    required this.id,
    required this.occurrenceId,
    required this.accountId,
    required this.signedAmountCentavos,
    required this.currency,
    this.eventId,
    required this.commandId,
    required this.effectiveLocalDate,
    required this.timezone,
    required this.postedAtUtc,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurrence_id'] = Variable<String>(occurrenceId);
    map['account_id'] = Variable<String>(accountId);
    map['signed_amount_centavos'] = Variable<int>(signedAmountCentavos);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || eventId != null) {
      map['event_id'] = Variable<String>(eventId);
    }
    map['command_id'] = Variable<String>(commandId);
    map['effective_local_date'] = Variable<String>(effectiveLocalDate);
    map['timezone'] = Variable<String>(timezone);
    map['posted_at_utc'] = Variable<String>(postedAtUtc);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  ReservationMovementsCompanion toCompanion(bool nullToAbsent) {
    return ReservationMovementsCompanion(
      id: Value(id),
      occurrenceId: Value(occurrenceId),
      accountId: Value(accountId),
      signedAmountCentavos: Value(signedAmountCentavos),
      currency: Value(currency),
      eventId: eventId == null && nullToAbsent
          ? const Value.absent()
          : Value(eventId),
      commandId: Value(commandId),
      effectiveLocalDate: Value(effectiveLocalDate),
      timezone: Value(timezone),
      postedAtUtc: Value(postedAtUtc),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory ReservationMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReservationMovement(
      id: serializer.fromJson<String>(json['id']),
      occurrenceId: serializer.fromJson<String>(json['occurrenceId']),
      accountId: serializer.fromJson<String>(json['accountId']),
      signedAmountCentavos: serializer.fromJson<int>(
        json['signedAmountCentavos'],
      ),
      currency: serializer.fromJson<String>(json['currency']),
      eventId: serializer.fromJson<String?>(json['eventId']),
      commandId: serializer.fromJson<String>(json['commandId']),
      effectiveLocalDate: serializer.fromJson<String>(
        json['effectiveLocalDate'],
      ),
      timezone: serializer.fromJson<String>(json['timezone']),
      postedAtUtc: serializer.fromJson<String>(json['postedAtUtc']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurrenceId': serializer.toJson<String>(occurrenceId),
      'accountId': serializer.toJson<String>(accountId),
      'signedAmountCentavos': serializer.toJson<int>(signedAmountCentavos),
      'currency': serializer.toJson<String>(currency),
      'eventId': serializer.toJson<String?>(eventId),
      'commandId': serializer.toJson<String>(commandId),
      'effectiveLocalDate': serializer.toJson<String>(effectiveLocalDate),
      'timezone': serializer.toJson<String>(timezone),
      'postedAtUtc': serializer.toJson<String>(postedAtUtc),
      'note': serializer.toJson<String?>(note),
    };
  }

  ReservationMovement copyWith({
    String? id,
    String? occurrenceId,
    String? accountId,
    int? signedAmountCentavos,
    String? currency,
    Value<String?> eventId = const Value.absent(),
    String? commandId,
    String? effectiveLocalDate,
    String? timezone,
    String? postedAtUtc,
    Value<String?> note = const Value.absent(),
  }) => ReservationMovement(
    id: id ?? this.id,
    occurrenceId: occurrenceId ?? this.occurrenceId,
    accountId: accountId ?? this.accountId,
    signedAmountCentavos: signedAmountCentavos ?? this.signedAmountCentavos,
    currency: currency ?? this.currency,
    eventId: eventId.present ? eventId.value : this.eventId,
    commandId: commandId ?? this.commandId,
    effectiveLocalDate: effectiveLocalDate ?? this.effectiveLocalDate,
    timezone: timezone ?? this.timezone,
    postedAtUtc: postedAtUtc ?? this.postedAtUtc,
    note: note.present ? note.value : this.note,
  );
  ReservationMovement copyWithCompanion(ReservationMovementsCompanion data) {
    return ReservationMovement(
      id: data.id.present ? data.id.value : this.id,
      occurrenceId: data.occurrenceId.present
          ? data.occurrenceId.value
          : this.occurrenceId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      signedAmountCentavos: data.signedAmountCentavos.present
          ? data.signedAmountCentavos.value
          : this.signedAmountCentavos,
      currency: data.currency.present ? data.currency.value : this.currency,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      commandId: data.commandId.present ? data.commandId.value : this.commandId,
      effectiveLocalDate: data.effectiveLocalDate.present
          ? data.effectiveLocalDate.value
          : this.effectiveLocalDate,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      postedAtUtc: data.postedAtUtc.present
          ? data.postedAtUtc.value
          : this.postedAtUtc,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReservationMovement(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('accountId: $accountId, ')
          ..write('signedAmountCentavos: $signedAmountCentavos, ')
          ..write('currency: $currency, ')
          ..write('eventId: $eventId, ')
          ..write('commandId: $commandId, ')
          ..write('effectiveLocalDate: $effectiveLocalDate, ')
          ..write('timezone: $timezone, ')
          ..write('postedAtUtc: $postedAtUtc, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurrenceId,
    accountId,
    signedAmountCentavos,
    currency,
    eventId,
    commandId,
    effectiveLocalDate,
    timezone,
    postedAtUtc,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReservationMovement &&
          other.id == this.id &&
          other.occurrenceId == this.occurrenceId &&
          other.accountId == this.accountId &&
          other.signedAmountCentavos == this.signedAmountCentavos &&
          other.currency == this.currency &&
          other.eventId == this.eventId &&
          other.commandId == this.commandId &&
          other.effectiveLocalDate == this.effectiveLocalDate &&
          other.timezone == this.timezone &&
          other.postedAtUtc == this.postedAtUtc &&
          other.note == this.note);
}

class ReservationMovementsCompanion
    extends UpdateCompanion<ReservationMovement> {
  final Value<String> id;
  final Value<String> occurrenceId;
  final Value<String> accountId;
  final Value<int> signedAmountCentavos;
  final Value<String> currency;
  final Value<String?> eventId;
  final Value<String> commandId;
  final Value<String> effectiveLocalDate;
  final Value<String> timezone;
  final Value<String> postedAtUtc;
  final Value<String?> note;
  final Value<int> rowid;
  const ReservationMovementsCompanion({
    this.id = const Value.absent(),
    this.occurrenceId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.signedAmountCentavos = const Value.absent(),
    this.currency = const Value.absent(),
    this.eventId = const Value.absent(),
    this.commandId = const Value.absent(),
    this.effectiveLocalDate = const Value.absent(),
    this.timezone = const Value.absent(),
    this.postedAtUtc = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReservationMovementsCompanion.insert({
    required String id,
    required String occurrenceId,
    required String accountId,
    required int signedAmountCentavos,
    this.currency = const Value.absent(),
    this.eventId = const Value.absent(),
    required String commandId,
    required String effectiveLocalDate,
    required String timezone,
    required String postedAtUtc,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurrenceId = Value(occurrenceId),
       accountId = Value(accountId),
       signedAmountCentavos = Value(signedAmountCentavos),
       commandId = Value(commandId),
       effectiveLocalDate = Value(effectiveLocalDate),
       timezone = Value(timezone),
       postedAtUtc = Value(postedAtUtc);
  static Insertable<ReservationMovement> custom({
    Expression<String>? id,
    Expression<String>? occurrenceId,
    Expression<String>? accountId,
    Expression<int>? signedAmountCentavos,
    Expression<String>? currency,
    Expression<String>? eventId,
    Expression<String>? commandId,
    Expression<String>? effectiveLocalDate,
    Expression<String>? timezone,
    Expression<String>? postedAtUtc,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurrenceId != null) 'occurrence_id': occurrenceId,
      if (accountId != null) 'account_id': accountId,
      if (signedAmountCentavos != null)
        'signed_amount_centavos': signedAmountCentavos,
      if (currency != null) 'currency': currency,
      if (eventId != null) 'event_id': eventId,
      if (commandId != null) 'command_id': commandId,
      if (effectiveLocalDate != null)
        'effective_local_date': effectiveLocalDate,
      if (timezone != null) 'timezone': timezone,
      if (postedAtUtc != null) 'posted_at_utc': postedAtUtc,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReservationMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? occurrenceId,
    Value<String>? accountId,
    Value<int>? signedAmountCentavos,
    Value<String>? currency,
    Value<String?>? eventId,
    Value<String>? commandId,
    Value<String>? effectiveLocalDate,
    Value<String>? timezone,
    Value<String>? postedAtUtc,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return ReservationMovementsCompanion(
      id: id ?? this.id,
      occurrenceId: occurrenceId ?? this.occurrenceId,
      accountId: accountId ?? this.accountId,
      signedAmountCentavos: signedAmountCentavos ?? this.signedAmountCentavos,
      currency: currency ?? this.currency,
      eventId: eventId ?? this.eventId,
      commandId: commandId ?? this.commandId,
      effectiveLocalDate: effectiveLocalDate ?? this.effectiveLocalDate,
      timezone: timezone ?? this.timezone,
      postedAtUtc: postedAtUtc ?? this.postedAtUtc,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurrenceId.present) {
      map['occurrence_id'] = Variable<String>(occurrenceId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (signedAmountCentavos.present) {
      map['signed_amount_centavos'] = Variable<int>(signedAmountCentavos.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (commandId.present) {
      map['command_id'] = Variable<String>(commandId.value);
    }
    if (effectiveLocalDate.present) {
      map['effective_local_date'] = Variable<String>(effectiveLocalDate.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (postedAtUtc.present) {
      map['posted_at_utc'] = Variable<String>(postedAtUtc.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReservationMovementsCompanion(')
          ..write('id: $id, ')
          ..write('occurrenceId: $occurrenceId, ')
          ..write('accountId: $accountId, ')
          ..write('signedAmountCentavos: $signedAmountCentavos, ')
          ..write('currency: $currency, ')
          ..write('eventId: $eventId, ')
          ..write('commandId: $commandId, ')
          ..write('effectiveLocalDate: $effectiveLocalDate, ')
          ..write('timezone: $timezone, ')
          ..write('postedAtUtc: $postedAtUtc, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FinancialRhythmsTable extends FinancialRhythms
    with TableInfo<$FinancialRhythmsTable, FinancialRhythm> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FinancialRhythmsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scheduleRevisionMeta = const VerificationMeta(
    'scheduleRevision',
  );
  @override
  late final GeneratedColumn<int> scheduleRevision = GeneratedColumn<int>(
    'schedule_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta(
    'frequency',
  );
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _anchorLocalDateMeta = const VerificationMeta(
    'anchorLocalDate',
  );
  @override
  late final GeneratedColumn<String> anchorLocalDate = GeneratedColumn<String>(
    'anchor_local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nominalDay1Meta = const VerificationMeta(
    'nominalDay1',
  );
  @override
  late final GeneratedColumn<int> nominalDay1 = GeneratedColumn<int>(
    'nominal_day1',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nominalDay2Meta = const VerificationMeta(
    'nominalDay2',
  );
  @override
  late final GeneratedColumn<int> nominalDay2 = GeneratedColumn<int>(
    'nominal_day2',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    scheduleRevision,
    frequency,
    anchorLocalDate,
    nominalDay1,
    nominalDay2,
    timezone,
    isActive,
    createdAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'financial_rhythms';
  @override
  VerificationContext validateIntegrity(
    Insertable<FinancialRhythm> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('schedule_revision')) {
      context.handle(
        _scheduleRevisionMeta,
        scheduleRevision.isAcceptableOrUnknown(
          data['schedule_revision']!,
          _scheduleRevisionMeta,
        ),
      );
    }
    if (data.containsKey('frequency')) {
      context.handle(
        _frequencyMeta,
        frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta),
      );
    } else if (isInserting) {
      context.missing(_frequencyMeta);
    }
    if (data.containsKey('anchor_local_date')) {
      context.handle(
        _anchorLocalDateMeta,
        anchorLocalDate.isAcceptableOrUnknown(
          data['anchor_local_date']!,
          _anchorLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_anchorLocalDateMeta);
    }
    if (data.containsKey('nominal_day1')) {
      context.handle(
        _nominalDay1Meta,
        nominalDay1.isAcceptableOrUnknown(
          data['nominal_day1']!,
          _nominalDay1Meta,
        ),
      );
    }
    if (data.containsKey('nominal_day2')) {
      context.handle(
        _nominalDay2Meta,
        nominalDay2.isAcceptableOrUnknown(
          data['nominal_day2']!,
          _nominalDay2Meta,
        ),
      );
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FinancialRhythm map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinancialRhythm(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      scheduleRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}schedule_revision'],
      )!,
      frequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency'],
      )!,
      anchorLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anchor_local_date'],
      )!,
      nominalDay1: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nominal_day1'],
      ),
      nominalDay2: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nominal_day2'],
      ),
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $FinancialRhythmsTable createAlias(String alias) {
    return $FinancialRhythmsTable(attachedDatabase, alias);
  }
}

class FinancialRhythm extends DataClass implements Insertable<FinancialRhythm> {
  final String id;
  final String name;
  final int scheduleRevision;
  final String frequency;
  final String anchorLocalDate;
  final int? nominalDay1;
  final int? nominalDay2;
  final String timezone;
  final bool isActive;
  final String createdAtUtc;
  const FinancialRhythm({
    required this.id,
    required this.name,
    required this.scheduleRevision,
    required this.frequency,
    required this.anchorLocalDate,
    this.nominalDay1,
    this.nominalDay2,
    required this.timezone,
    required this.isActive,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['schedule_revision'] = Variable<int>(scheduleRevision);
    map['frequency'] = Variable<String>(frequency);
    map['anchor_local_date'] = Variable<String>(anchorLocalDate);
    if (!nullToAbsent || nominalDay1 != null) {
      map['nominal_day1'] = Variable<int>(nominalDay1);
    }
    if (!nullToAbsent || nominalDay2 != null) {
      map['nominal_day2'] = Variable<int>(nominalDay2);
    }
    map['timezone'] = Variable<String>(timezone);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  FinancialRhythmsCompanion toCompanion(bool nullToAbsent) {
    return FinancialRhythmsCompanion(
      id: Value(id),
      name: Value(name),
      scheduleRevision: Value(scheduleRevision),
      frequency: Value(frequency),
      anchorLocalDate: Value(anchorLocalDate),
      nominalDay1: nominalDay1 == null && nullToAbsent
          ? const Value.absent()
          : Value(nominalDay1),
      nominalDay2: nominalDay2 == null && nullToAbsent
          ? const Value.absent()
          : Value(nominalDay2),
      timezone: Value(timezone),
      isActive: Value(isActive),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory FinancialRhythm.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinancialRhythm(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      scheduleRevision: serializer.fromJson<int>(json['scheduleRevision']),
      frequency: serializer.fromJson<String>(json['frequency']),
      anchorLocalDate: serializer.fromJson<String>(json['anchorLocalDate']),
      nominalDay1: serializer.fromJson<int?>(json['nominalDay1']),
      nominalDay2: serializer.fromJson<int?>(json['nominalDay2']),
      timezone: serializer.fromJson<String>(json['timezone']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAtUtc: serializer.fromJson<String>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'scheduleRevision': serializer.toJson<int>(scheduleRevision),
      'frequency': serializer.toJson<String>(frequency),
      'anchorLocalDate': serializer.toJson<String>(anchorLocalDate),
      'nominalDay1': serializer.toJson<int?>(nominalDay1),
      'nominalDay2': serializer.toJson<int?>(nominalDay2),
      'timezone': serializer.toJson<String>(timezone),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAtUtc': serializer.toJson<String>(createdAtUtc),
    };
  }

  FinancialRhythm copyWith({
    String? id,
    String? name,
    int? scheduleRevision,
    String? frequency,
    String? anchorLocalDate,
    Value<int?> nominalDay1 = const Value.absent(),
    Value<int?> nominalDay2 = const Value.absent(),
    String? timezone,
    bool? isActive,
    String? createdAtUtc,
  }) => FinancialRhythm(
    id: id ?? this.id,
    name: name ?? this.name,
    scheduleRevision: scheduleRevision ?? this.scheduleRevision,
    frequency: frequency ?? this.frequency,
    anchorLocalDate: anchorLocalDate ?? this.anchorLocalDate,
    nominalDay1: nominalDay1.present ? nominalDay1.value : this.nominalDay1,
    nominalDay2: nominalDay2.present ? nominalDay2.value : this.nominalDay2,
    timezone: timezone ?? this.timezone,
    isActive: isActive ?? this.isActive,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  FinancialRhythm copyWithCompanion(FinancialRhythmsCompanion data) {
    return FinancialRhythm(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      scheduleRevision: data.scheduleRevision.present
          ? data.scheduleRevision.value
          : this.scheduleRevision,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      anchorLocalDate: data.anchorLocalDate.present
          ? data.anchorLocalDate.value
          : this.anchorLocalDate,
      nominalDay1: data.nominalDay1.present
          ? data.nominalDay1.value
          : this.nominalDay1,
      nominalDay2: data.nominalDay2.present
          ? data.nominalDay2.value
          : this.nominalDay2,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinancialRhythm(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('scheduleRevision: $scheduleRevision, ')
          ..write('frequency: $frequency, ')
          ..write('anchorLocalDate: $anchorLocalDate, ')
          ..write('nominalDay1: $nominalDay1, ')
          ..write('nominalDay2: $nominalDay2, ')
          ..write('timezone: $timezone, ')
          ..write('isActive: $isActive, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    scheduleRevision,
    frequency,
    anchorLocalDate,
    nominalDay1,
    nominalDay2,
    timezone,
    isActive,
    createdAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinancialRhythm &&
          other.id == this.id &&
          other.name == this.name &&
          other.scheduleRevision == this.scheduleRevision &&
          other.frequency == this.frequency &&
          other.anchorLocalDate == this.anchorLocalDate &&
          other.nominalDay1 == this.nominalDay1 &&
          other.nominalDay2 == this.nominalDay2 &&
          other.timezone == this.timezone &&
          other.isActive == this.isActive &&
          other.createdAtUtc == this.createdAtUtc);
}

class FinancialRhythmsCompanion extends UpdateCompanion<FinancialRhythm> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> scheduleRevision;
  final Value<String> frequency;
  final Value<String> anchorLocalDate;
  final Value<int?> nominalDay1;
  final Value<int?> nominalDay2;
  final Value<String> timezone;
  final Value<bool> isActive;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const FinancialRhythmsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.scheduleRevision = const Value.absent(),
    this.frequency = const Value.absent(),
    this.anchorLocalDate = const Value.absent(),
    this.nominalDay1 = const Value.absent(),
    this.nominalDay2 = const Value.absent(),
    this.timezone = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FinancialRhythmsCompanion.insert({
    required String id,
    required String name,
    this.scheduleRevision = const Value.absent(),
    required String frequency,
    required String anchorLocalDate,
    this.nominalDay1 = const Value.absent(),
    this.nominalDay2 = const Value.absent(),
    required String timezone,
    this.isActive = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       frequency = Value(frequency),
       anchorLocalDate = Value(anchorLocalDate),
       timezone = Value(timezone),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<FinancialRhythm> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? scheduleRevision,
    Expression<String>? frequency,
    Expression<String>? anchorLocalDate,
    Expression<int>? nominalDay1,
    Expression<int>? nominalDay2,
    Expression<String>? timezone,
    Expression<bool>? isActive,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (scheduleRevision != null) 'schedule_revision': scheduleRevision,
      if (frequency != null) 'frequency': frequency,
      if (anchorLocalDate != null) 'anchor_local_date': anchorLocalDate,
      if (nominalDay1 != null) 'nominal_day1': nominalDay1,
      if (nominalDay2 != null) 'nominal_day2': nominalDay2,
      if (timezone != null) 'timezone': timezone,
      if (isActive != null) 'is_active': isActive,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FinancialRhythmsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? scheduleRevision,
    Value<String>? frequency,
    Value<String>? anchorLocalDate,
    Value<int?>? nominalDay1,
    Value<int?>? nominalDay2,
    Value<String>? timezone,
    Value<bool>? isActive,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return FinancialRhythmsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      scheduleRevision: scheduleRevision ?? this.scheduleRevision,
      frequency: frequency ?? this.frequency,
      anchorLocalDate: anchorLocalDate ?? this.anchorLocalDate,
      nominalDay1: nominalDay1 ?? this.nominalDay1,
      nominalDay2: nominalDay2 ?? this.nominalDay2,
      timezone: timezone ?? this.timezone,
      isActive: isActive ?? this.isActive,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (scheduleRevision.present) {
      map['schedule_revision'] = Variable<int>(scheduleRevision.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (anchorLocalDate.present) {
      map['anchor_local_date'] = Variable<String>(anchorLocalDate.value);
    }
    if (nominalDay1.present) {
      map['nominal_day1'] = Variable<int>(nominalDay1.value);
    }
    if (nominalDay2.present) {
      map['nominal_day2'] = Variable<int>(nominalDay2.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FinancialRhythmsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('scheduleRevision: $scheduleRevision, ')
          ..write('frequency: $frequency, ')
          ..write('anchorLocalDate: $anchorLocalDate, ')
          ..write('nominalDay1: $nominalDay1, ')
          ..write('nominalDay2: $nominalDay2, ')
          ..write('timezone: $timezone, ')
          ..write('isActive: $isActive, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavingsFundsTable extends SavingsFunds
    with TableInfo<$SavingsFundsTable, SavingsFund> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingsFundsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _archivedAtUtcMeta = const VerificationMeta(
    'archivedAtUtc',
  );
  @override
  late final GeneratedColumn<String> archivedAtUtc = GeneratedColumn<String>(
    'archived_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<String> createdAtUtc = GeneratedColumn<String>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, archivedAtUtc, createdAtUtc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'savings_funds';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavingsFund> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('archived_at_utc')) {
      context.handle(
        _archivedAtUtcMeta,
        archivedAtUtc.isAcceptableOrUnknown(
          data['archived_at_utc']!,
          _archivedAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavingsFund map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingsFund(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      archivedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}archived_at_utc'],
      ),
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_at_utc'],
      )!,
    );
  }

  @override
  $SavingsFundsTable createAlias(String alias) {
    return $SavingsFundsTable(attachedDatabase, alias);
  }
}

class SavingsFund extends DataClass implements Insertable<SavingsFund> {
  final String id;
  final String name;
  final String? archivedAtUtc;
  final String createdAtUtc;
  const SavingsFund({
    required this.id,
    required this.name,
    this.archivedAtUtc,
    required this.createdAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || archivedAtUtc != null) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc);
    }
    map['created_at_utc'] = Variable<String>(createdAtUtc);
    return map;
  }

  SavingsFundsCompanion toCompanion(bool nullToAbsent) {
    return SavingsFundsCompanion(
      id: Value(id),
      name: Value(name),
      archivedAtUtc: archivedAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAtUtc),
      createdAtUtc: Value(createdAtUtc),
    );
  }

  factory SavingsFund.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingsFund(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      archivedAtUtc: serializer.fromJson<String?>(json['archivedAtUtc']),
      createdAtUtc: serializer.fromJson<String>(json['createdAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'archivedAtUtc': serializer.toJson<String?>(archivedAtUtc),
      'createdAtUtc': serializer.toJson<String>(createdAtUtc),
    };
  }

  SavingsFund copyWith({
    String? id,
    String? name,
    Value<String?> archivedAtUtc = const Value.absent(),
    String? createdAtUtc,
  }) => SavingsFund(
    id: id ?? this.id,
    name: name ?? this.name,
    archivedAtUtc: archivedAtUtc.present
        ? archivedAtUtc.value
        : this.archivedAtUtc,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
  );
  SavingsFund copyWithCompanion(SavingsFundsCompanion data) {
    return SavingsFund(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      archivedAtUtc: data.archivedAtUtc.present
          ? data.archivedAtUtc.value
          : this.archivedAtUtc,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingsFund(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, archivedAtUtc, createdAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingsFund &&
          other.id == this.id &&
          other.name == this.name &&
          other.archivedAtUtc == this.archivedAtUtc &&
          other.createdAtUtc == this.createdAtUtc);
}

class SavingsFundsCompanion extends UpdateCompanion<SavingsFund> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> archivedAtUtc;
  final Value<String> createdAtUtc;
  final Value<int> rowid;
  const SavingsFundsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.archivedAtUtc = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavingsFundsCompanion.insert({
    required String id,
    required String name,
    this.archivedAtUtc = const Value.absent(),
    required String createdAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAtUtc = Value(createdAtUtc);
  static Insertable<SavingsFund> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? archivedAtUtc,
    Expression<String>? createdAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (archivedAtUtc != null) 'archived_at_utc': archivedAtUtc,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavingsFundsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? archivedAtUtc,
    Value<String>? createdAtUtc,
    Value<int>? rowid,
  }) {
    return SavingsFundsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      archivedAtUtc: archivedAtUtc ?? this.archivedAtUtc,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (archivedAtUtc.present) {
      map['archived_at_utc'] = Variable<String>(archivedAtUtc.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<String>(createdAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingsFundsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('archivedAtUtc: $archivedAtUtc, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavingsTargetsTable extends SavingsTargets
    with TableInfo<$SavingsTargetsTable, SavingsTarget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavingsTargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fundIdMeta = const VerificationMeta('fundId');
  @override
  late final GeneratedColumn<String> fundId = GeneratedColumn<String>(
    'fund_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES savings_funds (id)',
    ),
  );
  static const VerificationMeta _targetAmountCentavosMeta =
      const VerificationMeta('targetAmountCentavos');
  @override
  late final GeneratedColumn<int> targetAmountCentavos = GeneratedColumn<int>(
    'target_amount_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PHP'),
  );
  static const VerificationMeta _targetLocalDateMeta = const VerificationMeta(
    'targetLocalDate',
  );
  @override
  late final GeneratedColumn<String> targetLocalDate = GeneratedColumn<String>(
    'target_local_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _effectiveAtUtcMeta = const VerificationMeta(
    'effectiveAtUtc',
  );
  @override
  late final GeneratedColumn<String> effectiveAtUtc = GeneratedColumn<String>(
    'effective_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commandIdMeta = const VerificationMeta(
    'commandId',
  );
  @override
  late final GeneratedColumn<String> commandId = GeneratedColumn<String>(
    'command_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES command_receipts (command_id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fundId,
    targetAmountCentavos,
    currency,
    targetLocalDate,
    effectiveAtUtc,
    commandId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'savings_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavingsTarget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('fund_id')) {
      context.handle(
        _fundIdMeta,
        fundId.isAcceptableOrUnknown(data['fund_id']!, _fundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fundIdMeta);
    }
    if (data.containsKey('target_amount_centavos')) {
      context.handle(
        _targetAmountCentavosMeta,
        targetAmountCentavos.isAcceptableOrUnknown(
          data['target_amount_centavos']!,
          _targetAmountCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetAmountCentavosMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('target_local_date')) {
      context.handle(
        _targetLocalDateMeta,
        targetLocalDate.isAcceptableOrUnknown(
          data['target_local_date']!,
          _targetLocalDateMeta,
        ),
      );
    }
    if (data.containsKey('effective_at_utc')) {
      context.handle(
        _effectiveAtUtcMeta,
        effectiveAtUtc.isAcceptableOrUnknown(
          data['effective_at_utc']!,
          _effectiveAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveAtUtcMeta);
    }
    if (data.containsKey('command_id')) {
      context.handle(
        _commandIdMeta,
        commandId.isAcceptableOrUnknown(data['command_id']!, _commandIdMeta),
      );
    } else if (isInserting) {
      context.missing(_commandIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavingsTarget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavingsTarget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fund_id'],
      )!,
      targetAmountCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_amount_centavos'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      targetLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_local_date'],
      ),
      effectiveAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_at_utc'],
      )!,
      commandId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}command_id'],
      )!,
    );
  }

  @override
  $SavingsTargetsTable createAlias(String alias) {
    return $SavingsTargetsTable(attachedDatabase, alias);
  }
}

class SavingsTarget extends DataClass implements Insertable<SavingsTarget> {
  final String id;
  final String fundId;
  final int targetAmountCentavos;
  final String currency;
  final String? targetLocalDate;
  final String effectiveAtUtc;
  final String commandId;
  const SavingsTarget({
    required this.id,
    required this.fundId,
    required this.targetAmountCentavos,
    required this.currency,
    this.targetLocalDate,
    required this.effectiveAtUtc,
    required this.commandId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['fund_id'] = Variable<String>(fundId);
    map['target_amount_centavos'] = Variable<int>(targetAmountCentavos);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || targetLocalDate != null) {
      map['target_local_date'] = Variable<String>(targetLocalDate);
    }
    map['effective_at_utc'] = Variable<String>(effectiveAtUtc);
    map['command_id'] = Variable<String>(commandId);
    return map;
  }

  SavingsTargetsCompanion toCompanion(bool nullToAbsent) {
    return SavingsTargetsCompanion(
      id: Value(id),
      fundId: Value(fundId),
      targetAmountCentavos: Value(targetAmountCentavos),
      currency: Value(currency),
      targetLocalDate: targetLocalDate == null && nullToAbsent
          ? const Value.absent()
          : Value(targetLocalDate),
      effectiveAtUtc: Value(effectiveAtUtc),
      commandId: Value(commandId),
    );
  }

  factory SavingsTarget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavingsTarget(
      id: serializer.fromJson<String>(json['id']),
      fundId: serializer.fromJson<String>(json['fundId']),
      targetAmountCentavos: serializer.fromJson<int>(
        json['targetAmountCentavos'],
      ),
      currency: serializer.fromJson<String>(json['currency']),
      targetLocalDate: serializer.fromJson<String?>(json['targetLocalDate']),
      effectiveAtUtc: serializer.fromJson<String>(json['effectiveAtUtc']),
      commandId: serializer.fromJson<String>(json['commandId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fundId': serializer.toJson<String>(fundId),
      'targetAmountCentavos': serializer.toJson<int>(targetAmountCentavos),
      'currency': serializer.toJson<String>(currency),
      'targetLocalDate': serializer.toJson<String?>(targetLocalDate),
      'effectiveAtUtc': serializer.toJson<String>(effectiveAtUtc),
      'commandId': serializer.toJson<String>(commandId),
    };
  }

  SavingsTarget copyWith({
    String? id,
    String? fundId,
    int? targetAmountCentavos,
    String? currency,
    Value<String?> targetLocalDate = const Value.absent(),
    String? effectiveAtUtc,
    String? commandId,
  }) => SavingsTarget(
    id: id ?? this.id,
    fundId: fundId ?? this.fundId,
    targetAmountCentavos: targetAmountCentavos ?? this.targetAmountCentavos,
    currency: currency ?? this.currency,
    targetLocalDate: targetLocalDate.present
        ? targetLocalDate.value
        : this.targetLocalDate,
    effectiveAtUtc: effectiveAtUtc ?? this.effectiveAtUtc,
    commandId: commandId ?? this.commandId,
  );
  SavingsTarget copyWithCompanion(SavingsTargetsCompanion data) {
    return SavingsTarget(
      id: data.id.present ? data.id.value : this.id,
      fundId: data.fundId.present ? data.fundId.value : this.fundId,
      targetAmountCentavos: data.targetAmountCentavos.present
          ? data.targetAmountCentavos.value
          : this.targetAmountCentavos,
      currency: data.currency.present ? data.currency.value : this.currency,
      targetLocalDate: data.targetLocalDate.present
          ? data.targetLocalDate.value
          : this.targetLocalDate,
      effectiveAtUtc: data.effectiveAtUtc.present
          ? data.effectiveAtUtc.value
          : this.effectiveAtUtc,
      commandId: data.commandId.present ? data.commandId.value : this.commandId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavingsTarget(')
          ..write('id: $id, ')
          ..write('fundId: $fundId, ')
          ..write('targetAmountCentavos: $targetAmountCentavos, ')
          ..write('currency: $currency, ')
          ..write('targetLocalDate: $targetLocalDate, ')
          ..write('effectiveAtUtc: $effectiveAtUtc, ')
          ..write('commandId: $commandId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fundId,
    targetAmountCentavos,
    currency,
    targetLocalDate,
    effectiveAtUtc,
    commandId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavingsTarget &&
          other.id == this.id &&
          other.fundId == this.fundId &&
          other.targetAmountCentavos == this.targetAmountCentavos &&
          other.currency == this.currency &&
          other.targetLocalDate == this.targetLocalDate &&
          other.effectiveAtUtc == this.effectiveAtUtc &&
          other.commandId == this.commandId);
}

class SavingsTargetsCompanion extends UpdateCompanion<SavingsTarget> {
  final Value<String> id;
  final Value<String> fundId;
  final Value<int> targetAmountCentavos;
  final Value<String> currency;
  final Value<String?> targetLocalDate;
  final Value<String> effectiveAtUtc;
  final Value<String> commandId;
  final Value<int> rowid;
  const SavingsTargetsCompanion({
    this.id = const Value.absent(),
    this.fundId = const Value.absent(),
    this.targetAmountCentavos = const Value.absent(),
    this.currency = const Value.absent(),
    this.targetLocalDate = const Value.absent(),
    this.effectiveAtUtc = const Value.absent(),
    this.commandId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavingsTargetsCompanion.insert({
    required String id,
    required String fundId,
    required int targetAmountCentavos,
    this.currency = const Value.absent(),
    this.targetLocalDate = const Value.absent(),
    required String effectiveAtUtc,
    required String commandId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fundId = Value(fundId),
       targetAmountCentavos = Value(targetAmountCentavos),
       effectiveAtUtc = Value(effectiveAtUtc),
       commandId = Value(commandId);
  static Insertable<SavingsTarget> custom({
    Expression<String>? id,
    Expression<String>? fundId,
    Expression<int>? targetAmountCentavos,
    Expression<String>? currency,
    Expression<String>? targetLocalDate,
    Expression<String>? effectiveAtUtc,
    Expression<String>? commandId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fundId != null) 'fund_id': fundId,
      if (targetAmountCentavos != null)
        'target_amount_centavos': targetAmountCentavos,
      if (currency != null) 'currency': currency,
      if (targetLocalDate != null) 'target_local_date': targetLocalDate,
      if (effectiveAtUtc != null) 'effective_at_utc': effectiveAtUtc,
      if (commandId != null) 'command_id': commandId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavingsTargetsCompanion copyWith({
    Value<String>? id,
    Value<String>? fundId,
    Value<int>? targetAmountCentavos,
    Value<String>? currency,
    Value<String?>? targetLocalDate,
    Value<String>? effectiveAtUtc,
    Value<String>? commandId,
    Value<int>? rowid,
  }) {
    return SavingsTargetsCompanion(
      id: id ?? this.id,
      fundId: fundId ?? this.fundId,
      targetAmountCentavos: targetAmountCentavos ?? this.targetAmountCentavos,
      currency: currency ?? this.currency,
      targetLocalDate: targetLocalDate ?? this.targetLocalDate,
      effectiveAtUtc: effectiveAtUtc ?? this.effectiveAtUtc,
      commandId: commandId ?? this.commandId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fundId.present) {
      map['fund_id'] = Variable<String>(fundId.value);
    }
    if (targetAmountCentavos.present) {
      map['target_amount_centavos'] = Variable<int>(targetAmountCentavos.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (targetLocalDate.present) {
      map['target_local_date'] = Variable<String>(targetLocalDate.value);
    }
    if (effectiveAtUtc.present) {
      map['effective_at_utc'] = Variable<String>(effectiveAtUtc.value);
    }
    if (commandId.present) {
      map['command_id'] = Variable<String>(commandId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavingsTargetsCompanion(')
          ..write('id: $id, ')
          ..write('fundId: $fundId, ')
          ..write('targetAmountCentavos: $targetAmountCentavos, ')
          ..write('currency: $currency, ')
          ..write('targetLocalDate: $targetLocalDate, ')
          ..write('effectiveAtUtc: $effectiveAtUtc, ')
          ..write('commandId: $commandId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FundingMovementsTable extends FundingMovements
    with TableInfo<$FundingMovementsTable, FundingMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FundingMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _movementTypeMeta = const VerificationMeta(
    'movementType',
  );
  @override
  late final GeneratedColumn<String> movementType = GeneratedColumn<String>(
    'movement_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fundIdMeta = const VerificationMeta('fundId');
  @override
  late final GeneratedColumn<String> fundId = GeneratedColumn<String>(
    'fund_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES savings_funds (id)',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES financial_accounts (id)',
    ),
  );
  static const VerificationMeta _signedAmountCentavosMeta =
      const VerificationMeta('signedAmountCentavos');
  @override
  late final GeneratedColumn<int> signedAmountCentavos = GeneratedColumn<int>(
    'signed_amount_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('PHP'),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _effectiveLocalDateMeta =
      const VerificationMeta('effectiveLocalDate');
  @override
  late final GeneratedColumn<String> effectiveLocalDate =
      GeneratedColumn<String>(
        'effective_local_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _postedAtUtcMeta = const VerificationMeta(
    'postedAtUtc',
  );
  @override
  late final GeneratedColumn<String> postedAtUtc = GeneratedColumn<String>(
    'posted_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commandIdMeta = const VerificationMeta(
    'commandId',
  );
  @override
  late final GeneratedColumn<String> commandId = GeneratedColumn<String>(
    'command_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES command_receipts (command_id)',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    movementType,
    fundId,
    accountId,
    signedAmountCentavos,
    currency,
    groupId,
    effectiveLocalDate,
    timezone,
    postedAtUtc,
    commandId,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'funding_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<FundingMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('movement_type')) {
      context.handle(
        _movementTypeMeta,
        movementType.isAcceptableOrUnknown(
          data['movement_type']!,
          _movementTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_movementTypeMeta);
    }
    if (data.containsKey('fund_id')) {
      context.handle(
        _fundIdMeta,
        fundId.isAcceptableOrUnknown(data['fund_id']!, _fundIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fundIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('signed_amount_centavos')) {
      context.handle(
        _signedAmountCentavosMeta,
        signedAmountCentavos.isAcceptableOrUnknown(
          data['signed_amount_centavos']!,
          _signedAmountCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_signedAmountCentavosMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    }
    if (data.containsKey('effective_local_date')) {
      context.handle(
        _effectiveLocalDateMeta,
        effectiveLocalDate.isAcceptableOrUnknown(
          data['effective_local_date']!,
          _effectiveLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveLocalDateMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('posted_at_utc')) {
      context.handle(
        _postedAtUtcMeta,
        postedAtUtc.isAcceptableOrUnknown(
          data['posted_at_utc']!,
          _postedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_postedAtUtcMeta);
    }
    if (data.containsKey('command_id')) {
      context.handle(
        _commandIdMeta,
        commandId.isAcceptableOrUnknown(data['command_id']!, _commandIdMeta),
      );
    } else if (isInserting) {
      context.missing(_commandIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FundingMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FundingMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      movementType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}movement_type'],
      )!,
      fundId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fund_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      signedAmountCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}signed_amount_centavos'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      ),
      effectiveLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_local_date'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      postedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posted_at_utc'],
      )!,
      commandId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}command_id'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $FundingMovementsTable createAlias(String alias) {
    return $FundingMovementsTable(attachedDatabase, alias);
  }
}

class FundingMovement extends DataClass implements Insertable<FundingMovement> {
  final String id;
  final String movementType;
  final String fundId;
  final String accountId;
  final int signedAmountCentavos;
  final String currency;
  final String? groupId;
  final String effectiveLocalDate;
  final String timezone;
  final String postedAtUtc;
  final String commandId;
  final String? note;
  const FundingMovement({
    required this.id,
    required this.movementType,
    required this.fundId,
    required this.accountId,
    required this.signedAmountCentavos,
    required this.currency,
    this.groupId,
    required this.effectiveLocalDate,
    required this.timezone,
    required this.postedAtUtc,
    required this.commandId,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['movement_type'] = Variable<String>(movementType);
    map['fund_id'] = Variable<String>(fundId);
    map['account_id'] = Variable<String>(accountId);
    map['signed_amount_centavos'] = Variable<int>(signedAmountCentavos);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || groupId != null) {
      map['group_id'] = Variable<String>(groupId);
    }
    map['effective_local_date'] = Variable<String>(effectiveLocalDate);
    map['timezone'] = Variable<String>(timezone);
    map['posted_at_utc'] = Variable<String>(postedAtUtc);
    map['command_id'] = Variable<String>(commandId);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  FundingMovementsCompanion toCompanion(bool nullToAbsent) {
    return FundingMovementsCompanion(
      id: Value(id),
      movementType: Value(movementType),
      fundId: Value(fundId),
      accountId: Value(accountId),
      signedAmountCentavos: Value(signedAmountCentavos),
      currency: Value(currency),
      groupId: groupId == null && nullToAbsent
          ? const Value.absent()
          : Value(groupId),
      effectiveLocalDate: Value(effectiveLocalDate),
      timezone: Value(timezone),
      postedAtUtc: Value(postedAtUtc),
      commandId: Value(commandId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory FundingMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FundingMovement(
      id: serializer.fromJson<String>(json['id']),
      movementType: serializer.fromJson<String>(json['movementType']),
      fundId: serializer.fromJson<String>(json['fundId']),
      accountId: serializer.fromJson<String>(json['accountId']),
      signedAmountCentavos: serializer.fromJson<int>(
        json['signedAmountCentavos'],
      ),
      currency: serializer.fromJson<String>(json['currency']),
      groupId: serializer.fromJson<String?>(json['groupId']),
      effectiveLocalDate: serializer.fromJson<String>(
        json['effectiveLocalDate'],
      ),
      timezone: serializer.fromJson<String>(json['timezone']),
      postedAtUtc: serializer.fromJson<String>(json['postedAtUtc']),
      commandId: serializer.fromJson<String>(json['commandId']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'movementType': serializer.toJson<String>(movementType),
      'fundId': serializer.toJson<String>(fundId),
      'accountId': serializer.toJson<String>(accountId),
      'signedAmountCentavos': serializer.toJson<int>(signedAmountCentavos),
      'currency': serializer.toJson<String>(currency),
      'groupId': serializer.toJson<String?>(groupId),
      'effectiveLocalDate': serializer.toJson<String>(effectiveLocalDate),
      'timezone': serializer.toJson<String>(timezone),
      'postedAtUtc': serializer.toJson<String>(postedAtUtc),
      'commandId': serializer.toJson<String>(commandId),
      'note': serializer.toJson<String?>(note),
    };
  }

  FundingMovement copyWith({
    String? id,
    String? movementType,
    String? fundId,
    String? accountId,
    int? signedAmountCentavos,
    String? currency,
    Value<String?> groupId = const Value.absent(),
    String? effectiveLocalDate,
    String? timezone,
    String? postedAtUtc,
    String? commandId,
    Value<String?> note = const Value.absent(),
  }) => FundingMovement(
    id: id ?? this.id,
    movementType: movementType ?? this.movementType,
    fundId: fundId ?? this.fundId,
    accountId: accountId ?? this.accountId,
    signedAmountCentavos: signedAmountCentavos ?? this.signedAmountCentavos,
    currency: currency ?? this.currency,
    groupId: groupId.present ? groupId.value : this.groupId,
    effectiveLocalDate: effectiveLocalDate ?? this.effectiveLocalDate,
    timezone: timezone ?? this.timezone,
    postedAtUtc: postedAtUtc ?? this.postedAtUtc,
    commandId: commandId ?? this.commandId,
    note: note.present ? note.value : this.note,
  );
  FundingMovement copyWithCompanion(FundingMovementsCompanion data) {
    return FundingMovement(
      id: data.id.present ? data.id.value : this.id,
      movementType: data.movementType.present
          ? data.movementType.value
          : this.movementType,
      fundId: data.fundId.present ? data.fundId.value : this.fundId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      signedAmountCentavos: data.signedAmountCentavos.present
          ? data.signedAmountCentavos.value
          : this.signedAmountCentavos,
      currency: data.currency.present ? data.currency.value : this.currency,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      effectiveLocalDate: data.effectiveLocalDate.present
          ? data.effectiveLocalDate.value
          : this.effectiveLocalDate,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      postedAtUtc: data.postedAtUtc.present
          ? data.postedAtUtc.value
          : this.postedAtUtc,
      commandId: data.commandId.present ? data.commandId.value : this.commandId,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FundingMovement(')
          ..write('id: $id, ')
          ..write('movementType: $movementType, ')
          ..write('fundId: $fundId, ')
          ..write('accountId: $accountId, ')
          ..write('signedAmountCentavos: $signedAmountCentavos, ')
          ..write('currency: $currency, ')
          ..write('groupId: $groupId, ')
          ..write('effectiveLocalDate: $effectiveLocalDate, ')
          ..write('timezone: $timezone, ')
          ..write('postedAtUtc: $postedAtUtc, ')
          ..write('commandId: $commandId, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    movementType,
    fundId,
    accountId,
    signedAmountCentavos,
    currency,
    groupId,
    effectiveLocalDate,
    timezone,
    postedAtUtc,
    commandId,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FundingMovement &&
          other.id == this.id &&
          other.movementType == this.movementType &&
          other.fundId == this.fundId &&
          other.accountId == this.accountId &&
          other.signedAmountCentavos == this.signedAmountCentavos &&
          other.currency == this.currency &&
          other.groupId == this.groupId &&
          other.effectiveLocalDate == this.effectiveLocalDate &&
          other.timezone == this.timezone &&
          other.postedAtUtc == this.postedAtUtc &&
          other.commandId == this.commandId &&
          other.note == this.note);
}

class FundingMovementsCompanion extends UpdateCompanion<FundingMovement> {
  final Value<String> id;
  final Value<String> movementType;
  final Value<String> fundId;
  final Value<String> accountId;
  final Value<int> signedAmountCentavos;
  final Value<String> currency;
  final Value<String?> groupId;
  final Value<String> effectiveLocalDate;
  final Value<String> timezone;
  final Value<String> postedAtUtc;
  final Value<String> commandId;
  final Value<String?> note;
  final Value<int> rowid;
  const FundingMovementsCompanion({
    this.id = const Value.absent(),
    this.movementType = const Value.absent(),
    this.fundId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.signedAmountCentavos = const Value.absent(),
    this.currency = const Value.absent(),
    this.groupId = const Value.absent(),
    this.effectiveLocalDate = const Value.absent(),
    this.timezone = const Value.absent(),
    this.postedAtUtc = const Value.absent(),
    this.commandId = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FundingMovementsCompanion.insert({
    required String id,
    required String movementType,
    required String fundId,
    required String accountId,
    required int signedAmountCentavos,
    this.currency = const Value.absent(),
    this.groupId = const Value.absent(),
    required String effectiveLocalDate,
    required String timezone,
    required String postedAtUtc,
    required String commandId,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       movementType = Value(movementType),
       fundId = Value(fundId),
       accountId = Value(accountId),
       signedAmountCentavos = Value(signedAmountCentavos),
       effectiveLocalDate = Value(effectiveLocalDate),
       timezone = Value(timezone),
       postedAtUtc = Value(postedAtUtc),
       commandId = Value(commandId);
  static Insertable<FundingMovement> custom({
    Expression<String>? id,
    Expression<String>? movementType,
    Expression<String>? fundId,
    Expression<String>? accountId,
    Expression<int>? signedAmountCentavos,
    Expression<String>? currency,
    Expression<String>? groupId,
    Expression<String>? effectiveLocalDate,
    Expression<String>? timezone,
    Expression<String>? postedAtUtc,
    Expression<String>? commandId,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (movementType != null) 'movement_type': movementType,
      if (fundId != null) 'fund_id': fundId,
      if (accountId != null) 'account_id': accountId,
      if (signedAmountCentavos != null)
        'signed_amount_centavos': signedAmountCentavos,
      if (currency != null) 'currency': currency,
      if (groupId != null) 'group_id': groupId,
      if (effectiveLocalDate != null)
        'effective_local_date': effectiveLocalDate,
      if (timezone != null) 'timezone': timezone,
      if (postedAtUtc != null) 'posted_at_utc': postedAtUtc,
      if (commandId != null) 'command_id': commandId,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FundingMovementsCompanion copyWith({
    Value<String>? id,
    Value<String>? movementType,
    Value<String>? fundId,
    Value<String>? accountId,
    Value<int>? signedAmountCentavos,
    Value<String>? currency,
    Value<String?>? groupId,
    Value<String>? effectiveLocalDate,
    Value<String>? timezone,
    Value<String>? postedAtUtc,
    Value<String>? commandId,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return FundingMovementsCompanion(
      id: id ?? this.id,
      movementType: movementType ?? this.movementType,
      fundId: fundId ?? this.fundId,
      accountId: accountId ?? this.accountId,
      signedAmountCentavos: signedAmountCentavos ?? this.signedAmountCentavos,
      currency: currency ?? this.currency,
      groupId: groupId ?? this.groupId,
      effectiveLocalDate: effectiveLocalDate ?? this.effectiveLocalDate,
      timezone: timezone ?? this.timezone,
      postedAtUtc: postedAtUtc ?? this.postedAtUtc,
      commandId: commandId ?? this.commandId,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (movementType.present) {
      map['movement_type'] = Variable<String>(movementType.value);
    }
    if (fundId.present) {
      map['fund_id'] = Variable<String>(fundId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (signedAmountCentavos.present) {
      map['signed_amount_centavos'] = Variable<int>(signedAmountCentavos.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (effectiveLocalDate.present) {
      map['effective_local_date'] = Variable<String>(effectiveLocalDate.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (postedAtUtc.present) {
      map['posted_at_utc'] = Variable<String>(postedAtUtc.value);
    }
    if (commandId.present) {
      map['command_id'] = Variable<String>(commandId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FundingMovementsCompanion(')
          ..write('id: $id, ')
          ..write('movementType: $movementType, ')
          ..write('fundId: $fundId, ')
          ..write('accountId: $accountId, ')
          ..write('signedAmountCentavos: $signedAmountCentavos, ')
          ..write('currency: $currency, ')
          ..write('groupId: $groupId, ')
          ..write('effectiveLocalDate: $effectiveLocalDate, ')
          ..write('timezone: $timezone, ')
          ..write('postedAtUtc: $postedAtUtc, ')
          ..write('commandId: $commandId, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountEligibilityAuditsTable extends AccountEligibilityAudits
    with TableInfo<$AccountEligibilityAuditsTable, AccountEligibilityAudit> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountEligibilityAuditsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES financial_accounts (id)',
    ),
  );
  static const VerificationMeta _previousIsEligibleMeta =
      const VerificationMeta('previousIsEligible');
  @override
  late final GeneratedColumn<bool> previousIsEligible = GeneratedColumn<bool>(
    'previous_is_eligible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("previous_is_eligible" IN (0, 1))',
    ),
  );
  static const VerificationMeta _newIsEligibleMeta = const VerificationMeta(
    'newIsEligible',
  );
  @override
  late final GeneratedColumn<bool> newIsEligible = GeneratedColumn<bool>(
    'new_is_eligible',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("new_is_eligible" IN (0, 1))',
    ),
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _effectiveLocalDateMeta =
      const VerificationMeta('effectiveLocalDate');
  @override
  late final GeneratedColumn<String> effectiveLocalDate =
      GeneratedColumn<String>(
        'effective_local_date',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _postedAtUtcMeta = const VerificationMeta(
    'postedAtUtc',
  );
  @override
  late final GeneratedColumn<String> postedAtUtc = GeneratedColumn<String>(
    'posted_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _commandIdMeta = const VerificationMeta(
    'commandId',
  );
  @override
  late final GeneratedColumn<String> commandId = GeneratedColumn<String>(
    'command_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES command_receipts (command_id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    accountId,
    previousIsEligible,
    newIsEligible,
    reason,
    effectiveLocalDate,
    timezone,
    postedAtUtc,
    commandId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account_eligibility_audits';
  @override
  VerificationContext validateIntegrity(
    Insertable<AccountEligibilityAudit> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('previous_is_eligible')) {
      context.handle(
        _previousIsEligibleMeta,
        previousIsEligible.isAcceptableOrUnknown(
          data['previous_is_eligible']!,
          _previousIsEligibleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousIsEligibleMeta);
    }
    if (data.containsKey('new_is_eligible')) {
      context.handle(
        _newIsEligibleMeta,
        newIsEligible.isAcceptableOrUnknown(
          data['new_is_eligible']!,
          _newIsEligibleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_newIsEligibleMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    }
    if (data.containsKey('effective_local_date')) {
      context.handle(
        _effectiveLocalDateMeta,
        effectiveLocalDate.isAcceptableOrUnknown(
          data['effective_local_date']!,
          _effectiveLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveLocalDateMeta);
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('posted_at_utc')) {
      context.handle(
        _postedAtUtcMeta,
        postedAtUtc.isAcceptableOrUnknown(
          data['posted_at_utc']!,
          _postedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_postedAtUtcMeta);
    }
    if (data.containsKey('command_id')) {
      context.handle(
        _commandIdMeta,
        commandId.isAcceptableOrUnknown(data['command_id']!, _commandIdMeta),
      );
    } else if (isInserting) {
      context.missing(_commandIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AccountEligibilityAudit map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AccountEligibilityAudit(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      previousIsEligible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}previous_is_eligible'],
      )!,
      newIsEligible: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}new_is_eligible'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      ),
      effectiveLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_local_date'],
      )!,
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      postedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}posted_at_utc'],
      )!,
      commandId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}command_id'],
      )!,
    );
  }

  @override
  $AccountEligibilityAuditsTable createAlias(String alias) {
    return $AccountEligibilityAuditsTable(attachedDatabase, alias);
  }
}

class AccountEligibilityAudit extends DataClass
    implements Insertable<AccountEligibilityAudit> {
  final String id;
  final String accountId;
  final bool previousIsEligible;
  final bool newIsEligible;
  final String? reason;
  final String effectiveLocalDate;
  final String timezone;
  final String postedAtUtc;
  final String commandId;
  const AccountEligibilityAudit({
    required this.id,
    required this.accountId,
    required this.previousIsEligible,
    required this.newIsEligible,
    this.reason,
    required this.effectiveLocalDate,
    required this.timezone,
    required this.postedAtUtc,
    required this.commandId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['account_id'] = Variable<String>(accountId);
    map['previous_is_eligible'] = Variable<bool>(previousIsEligible);
    map['new_is_eligible'] = Variable<bool>(newIsEligible);
    if (!nullToAbsent || reason != null) {
      map['reason'] = Variable<String>(reason);
    }
    map['effective_local_date'] = Variable<String>(effectiveLocalDate);
    map['timezone'] = Variable<String>(timezone);
    map['posted_at_utc'] = Variable<String>(postedAtUtc);
    map['command_id'] = Variable<String>(commandId);
    return map;
  }

  AccountEligibilityAuditsCompanion toCompanion(bool nullToAbsent) {
    return AccountEligibilityAuditsCompanion(
      id: Value(id),
      accountId: Value(accountId),
      previousIsEligible: Value(previousIsEligible),
      newIsEligible: Value(newIsEligible),
      reason: reason == null && nullToAbsent
          ? const Value.absent()
          : Value(reason),
      effectiveLocalDate: Value(effectiveLocalDate),
      timezone: Value(timezone),
      postedAtUtc: Value(postedAtUtc),
      commandId: Value(commandId),
    );
  }

  factory AccountEligibilityAudit.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AccountEligibilityAudit(
      id: serializer.fromJson<String>(json['id']),
      accountId: serializer.fromJson<String>(json['accountId']),
      previousIsEligible: serializer.fromJson<bool>(json['previousIsEligible']),
      newIsEligible: serializer.fromJson<bool>(json['newIsEligible']),
      reason: serializer.fromJson<String?>(json['reason']),
      effectiveLocalDate: serializer.fromJson<String>(
        json['effectiveLocalDate'],
      ),
      timezone: serializer.fromJson<String>(json['timezone']),
      postedAtUtc: serializer.fromJson<String>(json['postedAtUtc']),
      commandId: serializer.fromJson<String>(json['commandId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'accountId': serializer.toJson<String>(accountId),
      'previousIsEligible': serializer.toJson<bool>(previousIsEligible),
      'newIsEligible': serializer.toJson<bool>(newIsEligible),
      'reason': serializer.toJson<String?>(reason),
      'effectiveLocalDate': serializer.toJson<String>(effectiveLocalDate),
      'timezone': serializer.toJson<String>(timezone),
      'postedAtUtc': serializer.toJson<String>(postedAtUtc),
      'commandId': serializer.toJson<String>(commandId),
    };
  }

  AccountEligibilityAudit copyWith({
    String? id,
    String? accountId,
    bool? previousIsEligible,
    bool? newIsEligible,
    Value<String?> reason = const Value.absent(),
    String? effectiveLocalDate,
    String? timezone,
    String? postedAtUtc,
    String? commandId,
  }) => AccountEligibilityAudit(
    id: id ?? this.id,
    accountId: accountId ?? this.accountId,
    previousIsEligible: previousIsEligible ?? this.previousIsEligible,
    newIsEligible: newIsEligible ?? this.newIsEligible,
    reason: reason.present ? reason.value : this.reason,
    effectiveLocalDate: effectiveLocalDate ?? this.effectiveLocalDate,
    timezone: timezone ?? this.timezone,
    postedAtUtc: postedAtUtc ?? this.postedAtUtc,
    commandId: commandId ?? this.commandId,
  );
  AccountEligibilityAudit copyWithCompanion(
    AccountEligibilityAuditsCompanion data,
  ) {
    return AccountEligibilityAudit(
      id: data.id.present ? data.id.value : this.id,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      previousIsEligible: data.previousIsEligible.present
          ? data.previousIsEligible.value
          : this.previousIsEligible,
      newIsEligible: data.newIsEligible.present
          ? data.newIsEligible.value
          : this.newIsEligible,
      reason: data.reason.present ? data.reason.value : this.reason,
      effectiveLocalDate: data.effectiveLocalDate.present
          ? data.effectiveLocalDate.value
          : this.effectiveLocalDate,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      postedAtUtc: data.postedAtUtc.present
          ? data.postedAtUtc.value
          : this.postedAtUtc,
      commandId: data.commandId.present ? data.commandId.value : this.commandId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AccountEligibilityAudit(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('previousIsEligible: $previousIsEligible, ')
          ..write('newIsEligible: $newIsEligible, ')
          ..write('reason: $reason, ')
          ..write('effectiveLocalDate: $effectiveLocalDate, ')
          ..write('timezone: $timezone, ')
          ..write('postedAtUtc: $postedAtUtc, ')
          ..write('commandId: $commandId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    accountId,
    previousIsEligible,
    newIsEligible,
    reason,
    effectiveLocalDate,
    timezone,
    postedAtUtc,
    commandId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AccountEligibilityAudit &&
          other.id == this.id &&
          other.accountId == this.accountId &&
          other.previousIsEligible == this.previousIsEligible &&
          other.newIsEligible == this.newIsEligible &&
          other.reason == this.reason &&
          other.effectiveLocalDate == this.effectiveLocalDate &&
          other.timezone == this.timezone &&
          other.postedAtUtc == this.postedAtUtc &&
          other.commandId == this.commandId);
}

class AccountEligibilityAuditsCompanion
    extends UpdateCompanion<AccountEligibilityAudit> {
  final Value<String> id;
  final Value<String> accountId;
  final Value<bool> previousIsEligible;
  final Value<bool> newIsEligible;
  final Value<String?> reason;
  final Value<String> effectiveLocalDate;
  final Value<String> timezone;
  final Value<String> postedAtUtc;
  final Value<String> commandId;
  final Value<int> rowid;
  const AccountEligibilityAuditsCompanion({
    this.id = const Value.absent(),
    this.accountId = const Value.absent(),
    this.previousIsEligible = const Value.absent(),
    this.newIsEligible = const Value.absent(),
    this.reason = const Value.absent(),
    this.effectiveLocalDate = const Value.absent(),
    this.timezone = const Value.absent(),
    this.postedAtUtc = const Value.absent(),
    this.commandId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountEligibilityAuditsCompanion.insert({
    required String id,
    required String accountId,
    required bool previousIsEligible,
    required bool newIsEligible,
    this.reason = const Value.absent(),
    required String effectiveLocalDate,
    required String timezone,
    required String postedAtUtc,
    required String commandId,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       accountId = Value(accountId),
       previousIsEligible = Value(previousIsEligible),
       newIsEligible = Value(newIsEligible),
       effectiveLocalDate = Value(effectiveLocalDate),
       timezone = Value(timezone),
       postedAtUtc = Value(postedAtUtc),
       commandId = Value(commandId);
  static Insertable<AccountEligibilityAudit> custom({
    Expression<String>? id,
    Expression<String>? accountId,
    Expression<bool>? previousIsEligible,
    Expression<bool>? newIsEligible,
    Expression<String>? reason,
    Expression<String>? effectiveLocalDate,
    Expression<String>? timezone,
    Expression<String>? postedAtUtc,
    Expression<String>? commandId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (accountId != null) 'account_id': accountId,
      if (previousIsEligible != null)
        'previous_is_eligible': previousIsEligible,
      if (newIsEligible != null) 'new_is_eligible': newIsEligible,
      if (reason != null) 'reason': reason,
      if (effectiveLocalDate != null)
        'effective_local_date': effectiveLocalDate,
      if (timezone != null) 'timezone': timezone,
      if (postedAtUtc != null) 'posted_at_utc': postedAtUtc,
      if (commandId != null) 'command_id': commandId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountEligibilityAuditsCompanion copyWith({
    Value<String>? id,
    Value<String>? accountId,
    Value<bool>? previousIsEligible,
    Value<bool>? newIsEligible,
    Value<String?>? reason,
    Value<String>? effectiveLocalDate,
    Value<String>? timezone,
    Value<String>? postedAtUtc,
    Value<String>? commandId,
    Value<int>? rowid,
  }) {
    return AccountEligibilityAuditsCompanion(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      previousIsEligible: previousIsEligible ?? this.previousIsEligible,
      newIsEligible: newIsEligible ?? this.newIsEligible,
      reason: reason ?? this.reason,
      effectiveLocalDate: effectiveLocalDate ?? this.effectiveLocalDate,
      timezone: timezone ?? this.timezone,
      postedAtUtc: postedAtUtc ?? this.postedAtUtc,
      commandId: commandId ?? this.commandId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (previousIsEligible.present) {
      map['previous_is_eligible'] = Variable<bool>(previousIsEligible.value);
    }
    if (newIsEligible.present) {
      map['new_is_eligible'] = Variable<bool>(newIsEligible.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (effectiveLocalDate.present) {
      map['effective_local_date'] = Variable<String>(effectiveLocalDate.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (postedAtUtc.present) {
      map['posted_at_utc'] = Variable<String>(postedAtUtc.value);
    }
    if (commandId.present) {
      map['command_id'] = Variable<String>(commandId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountEligibilityAuditsCompanion(')
          ..write('id: $id, ')
          ..write('accountId: $accountId, ')
          ..write('previousIsEligible: $previousIsEligible, ')
          ..write('newIsEligible: $newIsEligible, ')
          ..write('reason: $reason, ')
          ..write('effectiveLocalDate: $effectiveLocalDate, ')
          ..write('timezone: $timezone, ')
          ..write('postedAtUtc: $postedAtUtc, ')
          ..write('commandId: $commandId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$BadyetDatabase extends GeneratedDatabase {
  _$BadyetDatabase(QueryExecutor e) : super(e);
  $BadyetDatabaseManager get managers => $BadyetDatabaseManager(this);
  late final $LedgerRevisionsTable ledgerRevisions = $LedgerRevisionsTable(
    this,
  );
  late final $CommandReceiptsTable commandReceipts = $CommandReceiptsTable(
    this,
  );
  late final $FinancialAccountsTable financialAccounts =
      $FinancialAccountsTable(this);
  late final $OpeningCheckpointsTable openingCheckpoints =
      $OpeningCheckpointsTable(this);
  late final $SpendingCategoriesTable spendingCategories =
      $SpendingCategoriesTable(this);
  late final $IncomeSourcesTable incomeSources = $IncomeSourcesTable(this);
  late final $LedgerEventsTable ledgerEvents = $LedgerEventsTable(this);
  late final $CashEffectsTable cashEffects = $CashEffectsTable(this);
  late final $LiabilitiesTable liabilities = $LiabilitiesTable(this);
  late final $DebtEffectsTable debtEffects = $DebtEffectsTable(this);
  late final $ObligationTemplatesTable obligationTemplates =
      $ObligationTemplatesTable(this);
  late final $ObligationOccurrencesTable obligationOccurrences =
      $ObligationOccurrencesTable(this);
  late final $PaymentApplicationsTable paymentApplications =
      $PaymentApplicationsTable(this);
  late final $ReservationMovementsTable reservationMovements =
      $ReservationMovementsTable(this);
  late final $FinancialRhythmsTable financialRhythms = $FinancialRhythmsTable(
    this,
  );
  late final $SavingsFundsTable savingsFunds = $SavingsFundsTable(this);
  late final $SavingsTargetsTable savingsTargets = $SavingsTargetsTable(this);
  late final $FundingMovementsTable fundingMovements = $FundingMovementsTable(
    this,
  );
  late final $AccountEligibilityAuditsTable accountEligibilityAudits =
      $AccountEligibilityAuditsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    ledgerRevisions,
    commandReceipts,
    financialAccounts,
    openingCheckpoints,
    spendingCategories,
    incomeSources,
    ledgerEvents,
    cashEffects,
    liabilities,
    debtEffects,
    obligationTemplates,
    obligationOccurrences,
    paymentApplications,
    reservationMovements,
    financialRhythms,
    savingsFunds,
    savingsTargets,
    fundingMovements,
    accountEligibilityAudits,
  ];
}

typedef $$LedgerRevisionsTableCreateCompanionBuilder =
    LedgerRevisionsCompanion Function({
      Value<int> id,
      Value<int> committedRevision,
      required String updatedAtUtc,
    });
typedef $$LedgerRevisionsTableUpdateCompanionBuilder =
    LedgerRevisionsCompanion Function({
      Value<int> id,
      Value<int> committedRevision,
      Value<String> updatedAtUtc,
    });

class $$LedgerRevisionsTableFilterComposer
    extends Composer<_$BadyetDatabase, $LedgerRevisionsTable> {
  $$LedgerRevisionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get committedRevision => $composableBuilder(
    column: $table.committedRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LedgerRevisionsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $LedgerRevisionsTable> {
  $$LedgerRevisionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get committedRevision => $composableBuilder(
    column: $table.committedRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LedgerRevisionsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $LedgerRevisionsTable> {
  $$LedgerRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get committedRevision => $composableBuilder(
    column: $table.committedRevision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );
}

class $$LedgerRevisionsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $LedgerRevisionsTable,
          LedgerRevision,
          $$LedgerRevisionsTableFilterComposer,
          $$LedgerRevisionsTableOrderingComposer,
          $$LedgerRevisionsTableAnnotationComposer,
          $$LedgerRevisionsTableCreateCompanionBuilder,
          $$LedgerRevisionsTableUpdateCompanionBuilder,
          (
            LedgerRevision,
            BaseReferences<
              _$BadyetDatabase,
              $LedgerRevisionsTable,
              LedgerRevision
            >,
          ),
          LedgerRevision,
          PrefetchHooks Function()
        > {
  $$LedgerRevisionsTableTableManager(
    _$BadyetDatabase db,
    $LedgerRevisionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerRevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerRevisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerRevisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> committedRevision = const Value.absent(),
                Value<String> updatedAtUtc = const Value.absent(),
              }) => LedgerRevisionsCompanion(
                id: id,
                committedRevision: committedRevision,
                updatedAtUtc: updatedAtUtc,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> committedRevision = const Value.absent(),
                required String updatedAtUtc,
              }) => LedgerRevisionsCompanion.insert(
                id: id,
                committedRevision: committedRevision,
                updatedAtUtc: updatedAtUtc,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LedgerRevisionsTable, LedgerRevision>(table),
                  BaseReferences<
                    _$BadyetDatabase,
                    $LedgerRevisionsTable,
                    LedgerRevision
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LedgerRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $LedgerRevisionsTable,
      LedgerRevision,
      $$LedgerRevisionsTableFilterComposer,
      $$LedgerRevisionsTableOrderingComposer,
      $$LedgerRevisionsTableAnnotationComposer,
      $$LedgerRevisionsTableCreateCompanionBuilder,
      $$LedgerRevisionsTableUpdateCompanionBuilder,
      (
        LedgerRevision,
        BaseReferences<_$BadyetDatabase, $LedgerRevisionsTable, LedgerRevision>,
      ),
      LedgerRevision,
      PrefetchHooks Function()
    >;
typedef $$CommandReceiptsTableCreateCompanionBuilder =
    CommandReceiptsCompanion Function({
      required String commandId,
      required String commandType,
      required String payloadFingerprint,
      required String resultJson,
      required int committedRevision,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $$CommandReceiptsTableUpdateCompanionBuilder =
    CommandReceiptsCompanion Function({
      Value<String> commandId,
      Value<String> commandType,
      Value<String> payloadFingerprint,
      Value<String> resultJson,
      Value<int> committedRevision,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

final class $$CommandReceiptsTableReferences
    extends
        BaseReferences<
          _$BadyetDatabase,
          $CommandReceiptsTable,
          CommandReceipt
        > {
  $$CommandReceiptsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$OpeningCheckpointsTable, List<OpeningCheckpoint>>
  _openingCheckpointsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.openingCheckpoints,
        aliasName:
            'command_receipts__command_id__opening_checkpoints__command_id',
      );

  $$OpeningCheckpointsTableProcessedTableManager get openingCheckpointsRefs {
    final manager =
        $$OpeningCheckpointsTableTableManager(
          $_db,
          $_db.openingCheckpoints,
        ).filter(
          (f) => f.commandId.commandId.sqlEquals(
            $_itemColumn<String>('command_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _openingCheckpointsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$LedgerEventsTable, List<LedgerEvent>>
  _ledgerEventsRefsTable(_$BadyetDatabase db) => MultiTypedResultKey.fromTable(
    db.ledgerEvents,
    aliasName: 'command_receipts__command_id__ledger_events__command_id',
  );

  $$LedgerEventsTableProcessedTableManager get ledgerEventsRefs {
    final manager = $$LedgerEventsTableTableManager($_db, $_db.ledgerEvents)
        .filter(
          (f) => f.commandId.commandId.sqlEquals(
            $_itemColumn<String>('command_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_ledgerEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReservationMovementsTable,
    List<ReservationMovement>
  >
  _reservationMovementsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reservationMovements,
        aliasName:
            'command_receipts__command_id__reservation_movements__command_id',
      );

  $$ReservationMovementsTableProcessedTableManager
  get reservationMovementsRefs {
    final manager =
        $$ReservationMovementsTableTableManager(
          $_db,
          $_db.reservationMovements,
        ).filter(
          (f) => f.commandId.commandId.sqlEquals(
            $_itemColumn<String>('command_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _reservationMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SavingsTargetsTable, List<SavingsTarget>>
  _savingsTargetsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.savingsTargets,
        aliasName: 'command_receipts__command_id__savings_targets__command_id',
      );

  $$SavingsTargetsTableProcessedTableManager get savingsTargetsRefs {
    final manager = $$SavingsTargetsTableTableManager($_db, $_db.savingsTargets)
        .filter(
          (f) => f.commandId.commandId.sqlEquals(
            $_itemColumn<String>('command_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(_savingsTargetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FundingMovementsTable, List<FundingMovement>>
  _fundingMovementsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.fundingMovements,
        aliasName:
            'command_receipts__command_id__funding_movements__command_id',
      );

  $$FundingMovementsTableProcessedTableManager get fundingMovementsRefs {
    final manager =
        $$FundingMovementsTableTableManager($_db, $_db.fundingMovements).filter(
          (f) => f.commandId.commandId.sqlEquals(
            $_itemColumn<String>('command_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _fundingMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AccountEligibilityAuditsTable,
    List<AccountEligibilityAudit>
  >
  _accountEligibilityAuditsRefsTable(
    _$BadyetDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.accountEligibilityAudits,
    aliasName:
        'command_receipts__command_id__account_eligibility_audits__command_id',
  );

  $$AccountEligibilityAuditsTableProcessedTableManager
  get accountEligibilityAuditsRefs {
    final manager =
        $$AccountEligibilityAuditsTableTableManager(
          $_db,
          $_db.accountEligibilityAudits,
        ).filter(
          (f) => f.commandId.commandId.sqlEquals(
            $_itemColumn<String>('command_id')!,
          ),
        );

    final cache = $_typedResult.readTableOrNull(
      _accountEligibilityAuditsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CommandReceiptsTableFilterComposer
    extends Composer<_$BadyetDatabase, $CommandReceiptsTable> {
  $$CommandReceiptsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get commandId => $composableBuilder(
    column: $table.commandId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commandType => $composableBuilder(
    column: $table.commandType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadFingerprint => $composableBuilder(
    column: $table.payloadFingerprint,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get committedRevision => $composableBuilder(
    column: $table.committedRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> openingCheckpointsRefs(
    Expression<bool> Function($$OpeningCheckpointsTableFilterComposer f) f,
  ) {
    final $$OpeningCheckpointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.openingCheckpoints,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpeningCheckpointsTableFilterComposer(
            $db: $db,
            $table: $db.openingCheckpoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> ledgerEventsRefs(
    Expression<bool> Function($$LedgerEventsTableFilterComposer f) f,
  ) {
    final $$LedgerEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableFilterComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reservationMovementsRefs(
    Expression<bool> Function($$ReservationMovementsTableFilterComposer f) f,
  ) {
    final $$ReservationMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.reservationMovements,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReservationMovementsTableFilterComposer(
            $db: $db,
            $table: $db.reservationMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> savingsTargetsRefs(
    Expression<bool> Function($$SavingsTargetsTableFilterComposer f) f,
  ) {
    final $$SavingsTargetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.savingsTargets,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsTargetsTableFilterComposer(
            $db: $db,
            $table: $db.savingsTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fundingMovementsRefs(
    Expression<bool> Function($$FundingMovementsTableFilterComposer f) f,
  ) {
    final $$FundingMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.fundingMovements,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FundingMovementsTableFilterComposer(
            $db: $db,
            $table: $db.fundingMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> accountEligibilityAuditsRefs(
    Expression<bool> Function($$AccountEligibilityAuditsTableFilterComposer f)
    f,
  ) {
    final $$AccountEligibilityAuditsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.commandId,
          referencedTable: $db.accountEligibilityAudits,
          getReferencedColumn: (t) => t.commandId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AccountEligibilityAuditsTableFilterComposer(
                $db: $db,
                $table: $db.accountEligibilityAudits,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CommandReceiptsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $CommandReceiptsTable> {
  $$CommandReceiptsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get commandId => $composableBuilder(
    column: $table.commandId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commandType => $composableBuilder(
    column: $table.commandType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadFingerprint => $composableBuilder(
    column: $table.payloadFingerprint,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get committedRevision => $composableBuilder(
    column: $table.committedRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CommandReceiptsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $CommandReceiptsTable> {
  $$CommandReceiptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get commandId =>
      $composableBuilder(column: $table.commandId, builder: (column) => column);

  GeneratedColumn<String> get commandType => $composableBuilder(
    column: $table.commandType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payloadFingerprint => $composableBuilder(
    column: $table.payloadFingerprint,
    builder: (column) => column,
  );

  GeneratedColumn<String> get resultJson => $composableBuilder(
    column: $table.resultJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get committedRevision => $composableBuilder(
    column: $table.committedRevision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  Expression<T> openingCheckpointsRefs<T extends Object>(
    Expression<T> Function($$OpeningCheckpointsTableAnnotationComposer a) f,
  ) {
    final $$OpeningCheckpointsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.commandId,
          referencedTable: $db.openingCheckpoints,
          getReferencedColumn: (t) => t.commandId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OpeningCheckpointsTableAnnotationComposer(
                $db: $db,
                $table: $db.openingCheckpoints,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> ledgerEventsRefs<T extends Object>(
    Expression<T> Function($$LedgerEventsTableAnnotationComposer a) f,
  ) {
    final $$LedgerEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reservationMovementsRefs<T extends Object>(
    Expression<T> Function($$ReservationMovementsTableAnnotationComposer a) f,
  ) {
    final $$ReservationMovementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.commandId,
          referencedTable: $db.reservationMovements,
          getReferencedColumn: (t) => t.commandId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReservationMovementsTableAnnotationComposer(
                $db: $db,
                $table: $db.reservationMovements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> savingsTargetsRefs<T extends Object>(
    Expression<T> Function($$SavingsTargetsTableAnnotationComposer a) f,
  ) {
    final $$SavingsTargetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.savingsTargets,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsTargetsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fundingMovementsRefs<T extends Object>(
    Expression<T> Function($$FundingMovementsTableAnnotationComposer a) f,
  ) {
    final $$FundingMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.fundingMovements,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FundingMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.fundingMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> accountEligibilityAuditsRefs<T extends Object>(
    Expression<T> Function($$AccountEligibilityAuditsTableAnnotationComposer a)
    f,
  ) {
    final $$AccountEligibilityAuditsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.commandId,
          referencedTable: $db.accountEligibilityAudits,
          getReferencedColumn: (t) => t.commandId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AccountEligibilityAuditsTableAnnotationComposer(
                $db: $db,
                $table: $db.accountEligibilityAudits,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$CommandReceiptsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $CommandReceiptsTable,
          CommandReceipt,
          $$CommandReceiptsTableFilterComposer,
          $$CommandReceiptsTableOrderingComposer,
          $$CommandReceiptsTableAnnotationComposer,
          $$CommandReceiptsTableCreateCompanionBuilder,
          $$CommandReceiptsTableUpdateCompanionBuilder,
          (CommandReceipt, $$CommandReceiptsTableReferences),
          CommandReceipt,
          PrefetchHooks Function({
            bool openingCheckpointsRefs,
            bool ledgerEventsRefs,
            bool reservationMovementsRefs,
            bool savingsTargetsRefs,
            bool fundingMovementsRefs,
            bool accountEligibilityAuditsRefs,
          })
        > {
  $$CommandReceiptsTableTableManager(
    _$BadyetDatabase db,
    $CommandReceiptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommandReceiptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommandReceiptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommandReceiptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> commandId = const Value.absent(),
                Value<String> commandType = const Value.absent(),
                Value<String> payloadFingerprint = const Value.absent(),
                Value<String> resultJson = const Value.absent(),
                Value<int> committedRevision = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CommandReceiptsCompanion(
                commandId: commandId,
                commandType: commandType,
                payloadFingerprint: payloadFingerprint,
                resultJson: resultJson,
                committedRevision: committedRevision,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String commandId,
                required String commandType,
                required String payloadFingerprint,
                required String resultJson,
                required int committedRevision,
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => CommandReceiptsCompanion.insert(
                commandId: commandId,
                commandType: commandType,
                payloadFingerprint: payloadFingerprint,
                resultJson: resultJson,
                committedRevision: committedRevision,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommandReceiptsTable, CommandReceipt>(table),
                  $$CommandReceiptsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                openingCheckpointsRefs = false,
                ledgerEventsRefs = false,
                reservationMovementsRefs = false,
                savingsTargetsRefs = false,
                fundingMovementsRefs = false,
                accountEligibilityAuditsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (openingCheckpointsRefs) db.openingCheckpoints,
                    if (ledgerEventsRefs) db.ledgerEvents,
                    if (reservationMovementsRefs) db.reservationMovements,
                    if (savingsTargetsRefs) db.savingsTargets,
                    if (fundingMovementsRefs) db.fundingMovements,
                    if (accountEligibilityAuditsRefs)
                      db.accountEligibilityAudits,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (openingCheckpointsRefs)
                        await $_getPrefetchedDataByColumns<
                          CommandReceipt,
                          $CommandReceiptsTable,
                          OpeningCheckpoint,
                          $OpeningCheckpointsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CommandReceiptsTableReferences
                              ._openingCheckpointsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CommandReceiptsTableReferences(
                                db,
                                table,
                                p0,
                              ).openingCheckpointsRefs,
                          currentColumn: 'command_id',
                          referencedColumn: 'command_id',
                          typedResults: items,
                        ),
                      if (ledgerEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          CommandReceipt,
                          $CommandReceiptsTable,
                          LedgerEvent,
                          $LedgerEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CommandReceiptsTableReferences
                              ._ledgerEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CommandReceiptsTableReferences(
                                db,
                                table,
                                p0,
                              ).ledgerEventsRefs,
                          currentColumn: 'command_id',
                          referencedColumn: 'command_id',
                          typedResults: items,
                        ),
                      if (reservationMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          CommandReceipt,
                          $CommandReceiptsTable,
                          ReservationMovement,
                          $ReservationMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CommandReceiptsTableReferences
                              ._reservationMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CommandReceiptsTableReferences(
                                db,
                                table,
                                p0,
                              ).reservationMovementsRefs,
                          currentColumn: 'command_id',
                          referencedColumn: 'command_id',
                          typedResults: items,
                        ),
                      if (savingsTargetsRefs)
                        await $_getPrefetchedDataByColumns<
                          CommandReceipt,
                          $CommandReceiptsTable,
                          SavingsTarget,
                          $SavingsTargetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CommandReceiptsTableReferences
                              ._savingsTargetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CommandReceiptsTableReferences(
                                db,
                                table,
                                p0,
                              ).savingsTargetsRefs,
                          currentColumn: 'command_id',
                          referencedColumn: 'command_id',
                          typedResults: items,
                        ),
                      if (fundingMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          CommandReceipt,
                          $CommandReceiptsTable,
                          FundingMovement,
                          $FundingMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CommandReceiptsTableReferences
                              ._fundingMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CommandReceiptsTableReferences(
                                db,
                                table,
                                p0,
                              ).fundingMovementsRefs,
                          currentColumn: 'command_id',
                          referencedColumn: 'command_id',
                          typedResults: items,
                        ),
                      if (accountEligibilityAuditsRefs)
                        await $_getPrefetchedDataByColumns<
                          CommandReceipt,
                          $CommandReceiptsTable,
                          AccountEligibilityAudit,
                          $AccountEligibilityAuditsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CommandReceiptsTableReferences
                              ._accountEligibilityAuditsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CommandReceiptsTableReferences(
                                db,
                                table,
                                p0,
                              ).accountEligibilityAuditsRefs,
                          currentColumn: 'command_id',
                          referencedColumn: 'command_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CommandReceiptsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $CommandReceiptsTable,
      CommandReceipt,
      $$CommandReceiptsTableFilterComposer,
      $$CommandReceiptsTableOrderingComposer,
      $$CommandReceiptsTableAnnotationComposer,
      $$CommandReceiptsTableCreateCompanionBuilder,
      $$CommandReceiptsTableUpdateCompanionBuilder,
      (CommandReceipt, $$CommandReceiptsTableReferences),
      CommandReceipt,
      PrefetchHooks Function({
        bool openingCheckpointsRefs,
        bool ledgerEventsRefs,
        bool reservationMovementsRefs,
        bool savingsTargetsRefs,
        bool fundingMovementsRefs,
        bool accountEligibilityAuditsRefs,
      })
    >;
typedef $$FinancialAccountsTableCreateCompanionBuilder =
    FinancialAccountsCompanion Function({
      required String id,
      required String name,
      required String accountType,
      Value<bool> isEligible,
      Value<String?> archivedAtUtc,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $$FinancialAccountsTableUpdateCompanionBuilder =
    FinancialAccountsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> accountType,
      Value<bool> isEligible,
      Value<String?> archivedAtUtc,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

final class $$FinancialAccountsTableReferences
    extends
        BaseReferences<
          _$BadyetDatabase,
          $FinancialAccountsTable,
          FinancialAccount
        > {
  $$FinancialAccountsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$OpeningCheckpointsTable, List<OpeningCheckpoint>>
  _openingCheckpointsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.openingCheckpoints,
        aliasName: 'financial_accounts__id__opening_checkpoints__account_id',
      );

  $$OpeningCheckpointsTableProcessedTableManager get openingCheckpointsRefs {
    final manager = $$OpeningCheckpointsTableTableManager(
      $_db,
      $_db.openingCheckpoints,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _openingCheckpointsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CashEffectsTable, List<CashEffect>>
  _cashEffectsRefsTable(_$BadyetDatabase db) => MultiTypedResultKey.fromTable(
    db.cashEffects,
    aliasName: 'financial_accounts__id__cash_effects__account_id',
  );

  $$CashEffectsTableProcessedTableManager get cashEffectsRefs {
    final manager = $$CashEffectsTableTableManager(
      $_db,
      $_db.cashEffects,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cashEffectsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReservationMovementsTable,
    List<ReservationMovement>
  >
  _reservationMovementsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reservationMovements,
        aliasName: 'financial_accounts__id__reservation_movements__account_id',
      );

  $$ReservationMovementsTableProcessedTableManager
  get reservationMovementsRefs {
    final manager = $$ReservationMovementsTableTableManager(
      $_db,
      $_db.reservationMovements,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reservationMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FundingMovementsTable, List<FundingMovement>>
  _fundingMovementsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.fundingMovements,
        aliasName: 'financial_accounts__id__funding_movements__account_id',
      );

  $$FundingMovementsTableProcessedTableManager get fundingMovementsRefs {
    final manager = $$FundingMovementsTableTableManager(
      $_db,
      $_db.fundingMovements,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _fundingMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AccountEligibilityAuditsTable,
    List<AccountEligibilityAudit>
  >
  _accountEligibilityAuditsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.accountEligibilityAudits,
        aliasName:
            'financial_accounts__id__account_eligibility_audits__account_id',
      );

  $$AccountEligibilityAuditsTableProcessedTableManager
  get accountEligibilityAuditsRefs {
    final manager = $$AccountEligibilityAuditsTableTableManager(
      $_db,
      $_db.accountEligibilityAudits,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _accountEligibilityAuditsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FinancialAccountsTableFilterComposer
    extends Composer<_$BadyetDatabase, $FinancialAccountsTable> {
  $$FinancialAccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountType => $composableBuilder(
    column: $table.accountType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEligible => $composableBuilder(
    column: $table.isEligible,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> openingCheckpointsRefs(
    Expression<bool> Function($$OpeningCheckpointsTableFilterComposer f) f,
  ) {
    final $$OpeningCheckpointsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.openingCheckpoints,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OpeningCheckpointsTableFilterComposer(
            $db: $db,
            $table: $db.openingCheckpoints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cashEffectsRefs(
    Expression<bool> Function($$CashEffectsTableFilterComposer f) f,
  ) {
    final $$CashEffectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashEffects,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashEffectsTableFilterComposer(
            $db: $db,
            $table: $db.cashEffects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reservationMovementsRefs(
    Expression<bool> Function($$ReservationMovementsTableFilterComposer f) f,
  ) {
    final $$ReservationMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reservationMovements,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReservationMovementsTableFilterComposer(
            $db: $db,
            $table: $db.reservationMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fundingMovementsRefs(
    Expression<bool> Function($$FundingMovementsTableFilterComposer f) f,
  ) {
    final $$FundingMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fundingMovements,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FundingMovementsTableFilterComposer(
            $db: $db,
            $table: $db.fundingMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> accountEligibilityAuditsRefs(
    Expression<bool> Function($$AccountEligibilityAuditsTableFilterComposer f)
    f,
  ) {
    final $$AccountEligibilityAuditsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.accountEligibilityAudits,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AccountEligibilityAuditsTableFilterComposer(
                $db: $db,
                $table: $db.accountEligibilityAudits,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$FinancialAccountsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $FinancialAccountsTable> {
  $$FinancialAccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountType => $composableBuilder(
    column: $table.accountType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEligible => $composableBuilder(
    column: $table.isEligible,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FinancialAccountsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $FinancialAccountsTable> {
  $$FinancialAccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get accountType => $composableBuilder(
    column: $table.accountType,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEligible => $composableBuilder(
    column: $table.isEligible,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  Expression<T> openingCheckpointsRefs<T extends Object>(
    Expression<T> Function($$OpeningCheckpointsTableAnnotationComposer a) f,
  ) {
    final $$OpeningCheckpointsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.openingCheckpoints,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$OpeningCheckpointsTableAnnotationComposer(
                $db: $db,
                $table: $db.openingCheckpoints,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> cashEffectsRefs<T extends Object>(
    Expression<T> Function($$CashEffectsTableAnnotationComposer a) f,
  ) {
    final $$CashEffectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashEffects,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashEffectsTableAnnotationComposer(
            $db: $db,
            $table: $db.cashEffects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> reservationMovementsRefs<T extends Object>(
    Expression<T> Function($$ReservationMovementsTableAnnotationComposer a) f,
  ) {
    final $$ReservationMovementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reservationMovements,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReservationMovementsTableAnnotationComposer(
                $db: $db,
                $table: $db.reservationMovements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> fundingMovementsRefs<T extends Object>(
    Expression<T> Function($$FundingMovementsTableAnnotationComposer a) f,
  ) {
    final $$FundingMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fundingMovements,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FundingMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.fundingMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> accountEligibilityAuditsRefs<T extends Object>(
    Expression<T> Function($$AccountEligibilityAuditsTableAnnotationComposer a)
    f,
  ) {
    final $$AccountEligibilityAuditsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.accountEligibilityAudits,
          getReferencedColumn: (t) => t.accountId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AccountEligibilityAuditsTableAnnotationComposer(
                $db: $db,
                $table: $db.accountEligibilityAudits,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$FinancialAccountsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $FinancialAccountsTable,
          FinancialAccount,
          $$FinancialAccountsTableFilterComposer,
          $$FinancialAccountsTableOrderingComposer,
          $$FinancialAccountsTableAnnotationComposer,
          $$FinancialAccountsTableCreateCompanionBuilder,
          $$FinancialAccountsTableUpdateCompanionBuilder,
          (FinancialAccount, $$FinancialAccountsTableReferences),
          FinancialAccount,
          PrefetchHooks Function({
            bool openingCheckpointsRefs,
            bool cashEffectsRefs,
            bool reservationMovementsRefs,
            bool fundingMovementsRefs,
            bool accountEligibilityAuditsRefs,
          })
        > {
  $$FinancialAccountsTableTableManager(
    _$BadyetDatabase db,
    $FinancialAccountsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FinancialAccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FinancialAccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FinancialAccountsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> accountType = const Value.absent(),
                Value<bool> isEligible = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FinancialAccountsCompanion(
                id: id,
                name: name,
                accountType: accountType,
                isEligible: isEligible,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String accountType,
                Value<bool> isEligible = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => FinancialAccountsCompanion.insert(
                id: id,
                name: name,
                accountType: accountType,
                isEligible: isEligible,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FinancialAccountsTable, FinancialAccount>(table),
                  $$FinancialAccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                openingCheckpointsRefs = false,
                cashEffectsRefs = false,
                reservationMovementsRefs = false,
                fundingMovementsRefs = false,
                accountEligibilityAuditsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (openingCheckpointsRefs) db.openingCheckpoints,
                    if (cashEffectsRefs) db.cashEffects,
                    if (reservationMovementsRefs) db.reservationMovements,
                    if (fundingMovementsRefs) db.fundingMovements,
                    if (accountEligibilityAuditsRefs)
                      db.accountEligibilityAudits,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (openingCheckpointsRefs)
                        await $_getPrefetchedDataByColumns<
                          FinancialAccount,
                          $FinancialAccountsTable,
                          OpeningCheckpoint,
                          $OpeningCheckpointsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FinancialAccountsTableReferences
                              ._openingCheckpointsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FinancialAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).openingCheckpointsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (cashEffectsRefs)
                        await $_getPrefetchedDataByColumns<
                          FinancialAccount,
                          $FinancialAccountsTable,
                          CashEffect,
                          $CashEffectsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FinancialAccountsTableReferences
                              ._cashEffectsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FinancialAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).cashEffectsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (reservationMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          FinancialAccount,
                          $FinancialAccountsTable,
                          ReservationMovement,
                          $ReservationMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FinancialAccountsTableReferences
                              ._reservationMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FinancialAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).reservationMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (fundingMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          FinancialAccount,
                          $FinancialAccountsTable,
                          FundingMovement,
                          $FundingMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FinancialAccountsTableReferences
                              ._fundingMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FinancialAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).fundingMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (accountEligibilityAuditsRefs)
                        await $_getPrefetchedDataByColumns<
                          FinancialAccount,
                          $FinancialAccountsTable,
                          AccountEligibilityAudit,
                          $AccountEligibilityAuditsTable
                        >(
                          currentTable: table,
                          referencedTable: $$FinancialAccountsTableReferences
                              ._accountEligibilityAuditsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FinancialAccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).accountEligibilityAuditsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FinancialAccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $FinancialAccountsTable,
      FinancialAccount,
      $$FinancialAccountsTableFilterComposer,
      $$FinancialAccountsTableOrderingComposer,
      $$FinancialAccountsTableAnnotationComposer,
      $$FinancialAccountsTableCreateCompanionBuilder,
      $$FinancialAccountsTableUpdateCompanionBuilder,
      (FinancialAccount, $$FinancialAccountsTableReferences),
      FinancialAccount,
      PrefetchHooks Function({
        bool openingCheckpointsRefs,
        bool cashEffectsRefs,
        bool reservationMovementsRefs,
        bool fundingMovementsRefs,
        bool accountEligibilityAuditsRefs,
      })
    >;
typedef $$OpeningCheckpointsTableCreateCompanionBuilder =
    OpeningCheckpointsCompanion Function({
      required String id,
      required String accountId,
      required int amountCentavos,
      Value<String> currency,
      required String effectiveLocalDate,
      required String timezone,
      required String commandId,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $$OpeningCheckpointsTableUpdateCompanionBuilder =
    OpeningCheckpointsCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<int> amountCentavos,
      Value<String> currency,
      Value<String> effectiveLocalDate,
      Value<String> timezone,
      Value<String> commandId,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

final class $$OpeningCheckpointsTableReferences
    extends
        BaseReferences<
          _$BadyetDatabase,
          $OpeningCheckpointsTable,
          OpeningCheckpoint
        > {
  $$OpeningCheckpointsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FinancialAccountsTable _accountIdTable(_$BadyetDatabase db) => db
      .financialAccounts
      .createAlias('opening_checkpoints__account_id__financial_accounts__id');

  $$FinancialAccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$FinancialAccountsTableTableManager(
      $_db,
      $_db.financialAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CommandReceiptsTable _commandIdTable(_$BadyetDatabase db) =>
      db.commandReceipts.createAlias(
        'opening_checkpoints__command_id__command_receipts__command_id',
      );

  $$CommandReceiptsTableProcessedTableManager get commandId {
    final $_column = $_itemColumn<String>('command_id')!;

    final manager = $$CommandReceiptsTableTableManager(
      $_db,
      $_db.commandReceipts,
    ).filter((f) => f.commandId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_commandIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OpeningCheckpointsTableFilterComposer
    extends Composer<_$BadyetDatabase, $OpeningCheckpointsTable> {
  $$OpeningCheckpointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCentavos => $composableBuilder(
    column: $table.amountCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$FinancialAccountsTableFilterComposer get accountId {
    final $$FinancialAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.financialAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FinancialAccountsTableFilterComposer(
            $db: $db,
            $table: $db.financialAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CommandReceiptsTableFilterComposer get commandId {
    final $$CommandReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OpeningCheckpointsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $OpeningCheckpointsTable> {
  $$OpeningCheckpointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCentavos => $composableBuilder(
    column: $table.amountCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$FinancialAccountsTableOrderingComposer get accountId {
    final $$FinancialAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.financialAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FinancialAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.financialAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CommandReceiptsTableOrderingComposer get commandId {
    final $$CommandReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OpeningCheckpointsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $OpeningCheckpointsTable> {
  $$OpeningCheckpointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amountCentavos => $composableBuilder(
    column: $table.amountCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  $$FinancialAccountsTableAnnotationComposer get accountId {
    final $$FinancialAccountsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.accountId,
          referencedTable: $db.financialAccounts,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FinancialAccountsTableAnnotationComposer(
                $db: $db,
                $table: $db.financialAccounts,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$CommandReceiptsTableAnnotationComposer get commandId {
    final $$CommandReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OpeningCheckpointsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $OpeningCheckpointsTable,
          OpeningCheckpoint,
          $$OpeningCheckpointsTableFilterComposer,
          $$OpeningCheckpointsTableOrderingComposer,
          $$OpeningCheckpointsTableAnnotationComposer,
          $$OpeningCheckpointsTableCreateCompanionBuilder,
          $$OpeningCheckpointsTableUpdateCompanionBuilder,
          (OpeningCheckpoint, $$OpeningCheckpointsTableReferences),
          OpeningCheckpoint,
          PrefetchHooks Function({bool accountId, bool commandId})
        > {
  $$OpeningCheckpointsTableTableManager(
    _$BadyetDatabase db,
    $OpeningCheckpointsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OpeningCheckpointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OpeningCheckpointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OpeningCheckpointsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<int> amountCentavos = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> effectiveLocalDate = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String> commandId = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OpeningCheckpointsCompanion(
                id: id,
                accountId: accountId,
                amountCentavos: amountCentavos,
                currency: currency,
                effectiveLocalDate: effectiveLocalDate,
                timezone: timezone,
                commandId: commandId,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required int amountCentavos,
                Value<String> currency = const Value.absent(),
                required String effectiveLocalDate,
                required String timezone,
                required String commandId,
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => OpeningCheckpointsCompanion.insert(
                id: id,
                accountId: accountId,
                amountCentavos: amountCentavos,
                currency: currency,
                effectiveLocalDate: effectiveLocalDate,
                timezone: timezone,
                commandId: commandId,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OpeningCheckpointsTable, OpeningCheckpoint>(
                    table,
                  ),
                  $$OpeningCheckpointsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false, commandId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$OpeningCheckpointsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$OpeningCheckpointsTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (commandId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.commandId,
                        referencedTable: $$OpeningCheckpointsTableReferences
                            ._commandIdTable(db),
                        referencedColumn: $$OpeningCheckpointsTableReferences
                            ._commandIdTable(db)
                            .commandId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OpeningCheckpointsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $OpeningCheckpointsTable,
      OpeningCheckpoint,
      $$OpeningCheckpointsTableFilterComposer,
      $$OpeningCheckpointsTableOrderingComposer,
      $$OpeningCheckpointsTableAnnotationComposer,
      $$OpeningCheckpointsTableCreateCompanionBuilder,
      $$OpeningCheckpointsTableUpdateCompanionBuilder,
      (OpeningCheckpoint, $$OpeningCheckpointsTableReferences),
      OpeningCheckpoint,
      PrefetchHooks Function({bool accountId, bool commandId})
    >;
typedef $$SpendingCategoriesTableCreateCompanionBuilder =
    SpendingCategoriesCompanion Function({
      required String id,
      required String name,
      Value<bool> isEssential,
      Value<String?> archivedAtUtc,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $$SpendingCategoriesTableUpdateCompanionBuilder =
    SpendingCategoriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<bool> isEssential,
      Value<String?> archivedAtUtc,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

final class $$SpendingCategoriesTableReferences
    extends
        BaseReferences<
          _$BadyetDatabase,
          $SpendingCategoriesTable,
          SpendingCategory
        > {
  $$SpendingCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$LedgerEventsTable, List<LedgerEvent>>
  _ledgerEventsRefsTable(_$BadyetDatabase db) => MultiTypedResultKey.fromTable(
    db.ledgerEvents,
    aliasName: 'spending_categories__id__ledger_events__category_id',
  );

  $$LedgerEventsTableProcessedTableManager get ledgerEventsRefs {
    final manager = $$LedgerEventsTableTableManager(
      $_db,
      $_db.ledgerEvents,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ledgerEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ObligationTemplatesTable,
    List<ObligationTemplate>
  >
  _obligationTemplatesRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.obligationTemplates,
        aliasName: 'spending_categories__id__obligation_templates__category_id',
      );

  $$ObligationTemplatesTableProcessedTableManager get obligationTemplatesRefs {
    final manager = $$ObligationTemplatesTableTableManager(
      $_db,
      $_db.obligationTemplates,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _obligationTemplatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SpendingCategoriesTableFilterComposer
    extends Composer<_$BadyetDatabase, $SpendingCategoriesTable> {
  $$SpendingCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEssential => $composableBuilder(
    column: $table.isEssential,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> ledgerEventsRefs(
    Expression<bool> Function($$LedgerEventsTableFilterComposer f) f,
  ) {
    final $$LedgerEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableFilterComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> obligationTemplatesRefs(
    Expression<bool> Function($$ObligationTemplatesTableFilterComposer f) f,
  ) {
    final $$ObligationTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.obligationTemplates,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObligationTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.obligationTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SpendingCategoriesTableOrderingComposer
    extends Composer<_$BadyetDatabase, $SpendingCategoriesTable> {
  $$SpendingCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEssential => $composableBuilder(
    column: $table.isEssential,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpendingCategoriesTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $SpendingCategoriesTable> {
  $$SpendingCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get isEssential => $composableBuilder(
    column: $table.isEssential,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  Expression<T> ledgerEventsRefs<T extends Object>(
    Expression<T> Function($$LedgerEventsTableAnnotationComposer a) f,
  ) {
    final $$LedgerEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> obligationTemplatesRefs<T extends Object>(
    Expression<T> Function($$ObligationTemplatesTableAnnotationComposer a) f,
  ) {
    final $$ObligationTemplatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.obligationTemplates,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ObligationTemplatesTableAnnotationComposer(
                $db: $db,
                $table: $db.obligationTemplates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$SpendingCategoriesTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $SpendingCategoriesTable,
          SpendingCategory,
          $$SpendingCategoriesTableFilterComposer,
          $$SpendingCategoriesTableOrderingComposer,
          $$SpendingCategoriesTableAnnotationComposer,
          $$SpendingCategoriesTableCreateCompanionBuilder,
          $$SpendingCategoriesTableUpdateCompanionBuilder,
          (SpendingCategory, $$SpendingCategoriesTableReferences),
          SpendingCategory,
          PrefetchHooks Function({
            bool ledgerEventsRefs,
            bool obligationTemplatesRefs,
          })
        > {
  $$SpendingCategoriesTableTableManager(
    _$BadyetDatabase db,
    $SpendingCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpendingCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpendingCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpendingCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> isEssential = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SpendingCategoriesCompanion(
                id: id,
                name: name,
                isEssential: isEssential,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<bool> isEssential = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => SpendingCategoriesCompanion.insert(
                id: id,
                name: name,
                isEssential: isEssential,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpendingCategoriesTable, SpendingCategory>(
                    table,
                  ),
                  $$SpendingCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({ledgerEventsRefs = false, obligationTemplatesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (ledgerEventsRefs) db.ledgerEvents,
                    if (obligationTemplatesRefs) db.obligationTemplates,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (ledgerEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          SpendingCategory,
                          $SpendingCategoriesTable,
                          LedgerEvent,
                          $LedgerEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SpendingCategoriesTableReferences
                              ._ledgerEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SpendingCategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).ledgerEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (obligationTemplatesRefs)
                        await $_getPrefetchedDataByColumns<
                          SpendingCategory,
                          $SpendingCategoriesTable,
                          ObligationTemplate,
                          $ObligationTemplatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SpendingCategoriesTableReferences
                              ._obligationTemplatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SpendingCategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).obligationTemplatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SpendingCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $SpendingCategoriesTable,
      SpendingCategory,
      $$SpendingCategoriesTableFilterComposer,
      $$SpendingCategoriesTableOrderingComposer,
      $$SpendingCategoriesTableAnnotationComposer,
      $$SpendingCategoriesTableCreateCompanionBuilder,
      $$SpendingCategoriesTableUpdateCompanionBuilder,
      (SpendingCategory, $$SpendingCategoriesTableReferences),
      SpendingCategory,
      PrefetchHooks Function({
        bool ledgerEventsRefs,
        bool obligationTemplatesRefs,
      })
    >;
typedef $$IncomeSourcesTableCreateCompanionBuilder =
    IncomeSourcesCompanion Function({
      required String id,
      required String name,
      Value<String?> expectedFrequency,
      Value<int?> expectedAmountCentavos,
      Value<String> expectedCurrency,
      Value<String?> archivedAtUtc,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $$IncomeSourcesTableUpdateCompanionBuilder =
    IncomeSourcesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> expectedFrequency,
      Value<int?> expectedAmountCentavos,
      Value<String> expectedCurrency,
      Value<String?> archivedAtUtc,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

final class $$IncomeSourcesTableReferences
    extends
        BaseReferences<_$BadyetDatabase, $IncomeSourcesTable, IncomeSource> {
  $$IncomeSourcesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$LedgerEventsTable, List<LedgerEvent>>
  _ledgerEventsRefsTable(_$BadyetDatabase db) => MultiTypedResultKey.fromTable(
    db.ledgerEvents,
    aliasName: 'income_sources__id__ledger_events__income_source_id',
  );

  $$LedgerEventsTableProcessedTableManager get ledgerEventsRefs {
    final manager = $$LedgerEventsTableTableManager(
      $_db,
      $_db.ledgerEvents,
    ).filter((f) => f.incomeSourceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_ledgerEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$IncomeSourcesTableFilterComposer
    extends Composer<_$BadyetDatabase, $IncomeSourcesTable> {
  $$IncomeSourcesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expectedFrequency => $composableBuilder(
    column: $table.expectedFrequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get expectedAmountCentavos => $composableBuilder(
    column: $table.expectedAmountCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get expectedCurrency => $composableBuilder(
    column: $table.expectedCurrency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> ledgerEventsRefs(
    Expression<bool> Function($$LedgerEventsTableFilterComposer f) f,
  ) {
    final $$LedgerEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.incomeSourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableFilterComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IncomeSourcesTableOrderingComposer
    extends Composer<_$BadyetDatabase, $IncomeSourcesTable> {
  $$IncomeSourcesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expectedFrequency => $composableBuilder(
    column: $table.expectedFrequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get expectedAmountCentavos => $composableBuilder(
    column: $table.expectedAmountCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expectedCurrency => $composableBuilder(
    column: $table.expectedCurrency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$IncomeSourcesTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $IncomeSourcesTable> {
  $$IncomeSourcesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get expectedFrequency => $composableBuilder(
    column: $table.expectedFrequency,
    builder: (column) => column,
  );

  GeneratedColumn<int> get expectedAmountCentavos => $composableBuilder(
    column: $table.expectedAmountCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get expectedCurrency => $composableBuilder(
    column: $table.expectedCurrency,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  Expression<T> ledgerEventsRefs<T extends Object>(
    Expression<T> Function($$LedgerEventsTableAnnotationComposer a) f,
  ) {
    final $$LedgerEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.incomeSourceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$IncomeSourcesTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $IncomeSourcesTable,
          IncomeSource,
          $$IncomeSourcesTableFilterComposer,
          $$IncomeSourcesTableOrderingComposer,
          $$IncomeSourcesTableAnnotationComposer,
          $$IncomeSourcesTableCreateCompanionBuilder,
          $$IncomeSourcesTableUpdateCompanionBuilder,
          (IncomeSource, $$IncomeSourcesTableReferences),
          IncomeSource,
          PrefetchHooks Function({bool ledgerEventsRefs})
        > {
  $$IncomeSourcesTableTableManager(
    _$BadyetDatabase db,
    $IncomeSourcesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$IncomeSourcesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$IncomeSourcesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$IncomeSourcesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> expectedFrequency = const Value.absent(),
                Value<int?> expectedAmountCentavos = const Value.absent(),
                Value<String> expectedCurrency = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => IncomeSourcesCompanion(
                id: id,
                name: name,
                expectedFrequency: expectedFrequency,
                expectedAmountCentavos: expectedAmountCentavos,
                expectedCurrency: expectedCurrency,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> expectedFrequency = const Value.absent(),
                Value<int?> expectedAmountCentavos = const Value.absent(),
                Value<String> expectedCurrency = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => IncomeSourcesCompanion.insert(
                id: id,
                name: name,
                expectedFrequency: expectedFrequency,
                expectedAmountCentavos: expectedAmountCentavos,
                expectedCurrency: expectedCurrency,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$IncomeSourcesTable, IncomeSource>(table),
                  $$IncomeSourcesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({ledgerEventsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (ledgerEventsRefs) db.ledgerEvents],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (ledgerEventsRefs)
                    await $_getPrefetchedDataByColumns<
                      IncomeSource,
                      $IncomeSourcesTable,
                      LedgerEvent,
                      $LedgerEventsTable
                    >(
                      currentTable: table,
                      referencedTable: $$IncomeSourcesTableReferences
                          ._ledgerEventsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$IncomeSourcesTableReferences(
                            db,
                            table,
                            p0,
                          ).ledgerEventsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'income_source_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$IncomeSourcesTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $IncomeSourcesTable,
      IncomeSource,
      $$IncomeSourcesTableFilterComposer,
      $$IncomeSourcesTableOrderingComposer,
      $$IncomeSourcesTableAnnotationComposer,
      $$IncomeSourcesTableCreateCompanionBuilder,
      $$IncomeSourcesTableUpdateCompanionBuilder,
      (IncomeSource, $$IncomeSourcesTableReferences),
      IncomeSource,
      PrefetchHooks Function({bool ledgerEventsRefs})
    >;
typedef $$LedgerEventsTableCreateCompanionBuilder =
    LedgerEventsCompanion Function({
      required String id,
      required String eventType,
      required String effectiveLocalDate,
      required String timezone,
      required String postedAtUtc,
      required String commandId,
      Value<String?> categoryId,
      Value<String?> incomeSourceId,
      Value<String?> correctionGroupId,
      Value<String?> reversesEventId,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$LedgerEventsTableUpdateCompanionBuilder =
    LedgerEventsCompanion Function({
      Value<String> id,
      Value<String> eventType,
      Value<String> effectiveLocalDate,
      Value<String> timezone,
      Value<String> postedAtUtc,
      Value<String> commandId,
      Value<String?> categoryId,
      Value<String?> incomeSourceId,
      Value<String?> correctionGroupId,
      Value<String?> reversesEventId,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$LedgerEventsTableReferences
    extends BaseReferences<_$BadyetDatabase, $LedgerEventsTable, LedgerEvent> {
  $$LedgerEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CommandReceiptsTable _commandIdTable(_$BadyetDatabase db) => db
      .commandReceipts
      .createAlias('ledger_events__command_id__command_receipts__command_id');

  $$CommandReceiptsTableProcessedTableManager get commandId {
    final $_column = $_itemColumn<String>('command_id')!;

    final manager = $$CommandReceiptsTableTableManager(
      $_db,
      $_db.commandReceipts,
    ).filter((f) => f.commandId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_commandIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SpendingCategoriesTable _categoryIdTable(_$BadyetDatabase db) => db
      .spendingCategories
      .createAlias('ledger_events__category_id__spending_categories__id');

  $$SpendingCategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$SpendingCategoriesTableTableManager(
      $_db,
      $_db.spendingCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $IncomeSourcesTable _incomeSourceIdTable(_$BadyetDatabase db) => db
      .incomeSources
      .createAlias('ledger_events__income_source_id__income_sources__id');

  $$IncomeSourcesTableProcessedTableManager? get incomeSourceId {
    final $_column = $_itemColumn<String>('income_source_id');
    if ($_column == null) return null;
    final manager = $$IncomeSourcesTableTableManager(
      $_db,
      $_db.incomeSources,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_incomeSourceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$CashEffectsTable, List<CashEffect>>
  _cashEffectsRefsTable(_$BadyetDatabase db) => MultiTypedResultKey.fromTable(
    db.cashEffects,
    aliasName: 'ledger_events__id__cash_effects__event_id',
  );

  $$CashEffectsTableProcessedTableManager get cashEffectsRefs {
    final manager = $$CashEffectsTableTableManager(
      $_db,
      $_db.cashEffects,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cashEffectsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DebtEffectsTable, List<DebtEffect>>
  _debtEffectsRefsTable(_$BadyetDatabase db) => MultiTypedResultKey.fromTable(
    db.debtEffects,
    aliasName: 'ledger_events__id__debt_effects__event_id',
  );

  $$DebtEffectsTableProcessedTableManager get debtEffectsRefs {
    final manager = $$DebtEffectsTableTableManager(
      $_db,
      $_db.debtEffects,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_debtEffectsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $PaymentApplicationsTable,
    List<PaymentApplication>
  >
  _paymentApplicationsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.paymentApplications,
        aliasName: 'ledger_events__id__payment_applications__event_id',
      );

  $$PaymentApplicationsTableProcessedTableManager get paymentApplicationsRefs {
    final manager = $$PaymentApplicationsTableTableManager(
      $_db,
      $_db.paymentApplications,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _paymentApplicationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReservationMovementsTable,
    List<ReservationMovement>
  >
  _reservationMovementsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reservationMovements,
        aliasName: 'ledger_events__id__reservation_movements__event_id',
      );

  $$ReservationMovementsTableProcessedTableManager
  get reservationMovementsRefs {
    final manager = $$ReservationMovementsTableTableManager(
      $_db,
      $_db.reservationMovements,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reservationMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LedgerEventsTableFilterComposer
    extends Composer<_$BadyetDatabase, $LedgerEventsTable> {
  $$LedgerEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correctionGroupId => $composableBuilder(
    column: $table.correctionGroupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reversesEventId => $composableBuilder(
    column: $table.reversesEventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$CommandReceiptsTableFilterComposer get commandId {
    final $$CommandReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SpendingCategoriesTableFilterComposer get categoryId {
    final $$SpendingCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.spendingCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpendingCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.spendingCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IncomeSourcesTableFilterComposer get incomeSourceId {
    final $$IncomeSourcesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incomeSourceId,
      referencedTable: $db.incomeSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomeSourcesTableFilterComposer(
            $db: $db,
            $table: $db.incomeSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> cashEffectsRefs(
    Expression<bool> Function($$CashEffectsTableFilterComposer f) f,
  ) {
    final $$CashEffectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashEffects,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashEffectsTableFilterComposer(
            $db: $db,
            $table: $db.cashEffects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> debtEffectsRefs(
    Expression<bool> Function($$DebtEffectsTableFilterComposer f) f,
  ) {
    final $$DebtEffectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.debtEffects,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtEffectsTableFilterComposer(
            $db: $db,
            $table: $db.debtEffects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paymentApplicationsRefs(
    Expression<bool> Function($$PaymentApplicationsTableFilterComposer f) f,
  ) {
    final $$PaymentApplicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paymentApplications,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentApplicationsTableFilterComposer(
            $db: $db,
            $table: $db.paymentApplications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reservationMovementsRefs(
    Expression<bool> Function($$ReservationMovementsTableFilterComposer f) f,
  ) {
    final $$ReservationMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reservationMovements,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReservationMovementsTableFilterComposer(
            $db: $db,
            $table: $db.reservationMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LedgerEventsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $LedgerEventsTable> {
  $$LedgerEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correctionGroupId => $composableBuilder(
    column: $table.correctionGroupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reversesEventId => $composableBuilder(
    column: $table.reversesEventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$CommandReceiptsTableOrderingComposer get commandId {
    final $$CommandReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SpendingCategoriesTableOrderingComposer get categoryId {
    final $$SpendingCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.spendingCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpendingCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.spendingCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$IncomeSourcesTableOrderingComposer get incomeSourceId {
    final $$IncomeSourcesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incomeSourceId,
      referencedTable: $db.incomeSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomeSourcesTableOrderingComposer(
            $db: $db,
            $table: $db.incomeSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LedgerEventsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $LedgerEventsTable> {
  $$LedgerEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get correctionGroupId => $composableBuilder(
    column: $table.correctionGroupId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reversesEventId => $composableBuilder(
    column: $table.reversesEventId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$CommandReceiptsTableAnnotationComposer get commandId {
    final $$CommandReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SpendingCategoriesTableAnnotationComposer get categoryId {
    final $$SpendingCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.spendingCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SpendingCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.spendingCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$IncomeSourcesTableAnnotationComposer get incomeSourceId {
    final $$IncomeSourcesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.incomeSourceId,
      referencedTable: $db.incomeSources,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$IncomeSourcesTableAnnotationComposer(
            $db: $db,
            $table: $db.incomeSources,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> cashEffectsRefs<T extends Object>(
    Expression<T> Function($$CashEffectsTableAnnotationComposer a) f,
  ) {
    final $$CashEffectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cashEffects,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CashEffectsTableAnnotationComposer(
            $db: $db,
            $table: $db.cashEffects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> debtEffectsRefs<T extends Object>(
    Expression<T> Function($$DebtEffectsTableAnnotationComposer a) f,
  ) {
    final $$DebtEffectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.debtEffects,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtEffectsTableAnnotationComposer(
            $db: $db,
            $table: $db.debtEffects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paymentApplicationsRefs<T extends Object>(
    Expression<T> Function($$PaymentApplicationsTableAnnotationComposer a) f,
  ) {
    final $$PaymentApplicationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.paymentApplications,
          getReferencedColumn: (t) => t.eventId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PaymentApplicationsTableAnnotationComposer(
                $db: $db,
                $table: $db.paymentApplications,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> reservationMovementsRefs<T extends Object>(
    Expression<T> Function($$ReservationMovementsTableAnnotationComposer a) f,
  ) {
    final $$ReservationMovementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reservationMovements,
          getReferencedColumn: (t) => t.eventId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReservationMovementsTableAnnotationComposer(
                $db: $db,
                $table: $db.reservationMovements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$LedgerEventsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $LedgerEventsTable,
          LedgerEvent,
          $$LedgerEventsTableFilterComposer,
          $$LedgerEventsTableOrderingComposer,
          $$LedgerEventsTableAnnotationComposer,
          $$LedgerEventsTableCreateCompanionBuilder,
          $$LedgerEventsTableUpdateCompanionBuilder,
          (LedgerEvent, $$LedgerEventsTableReferences),
          LedgerEvent,
          PrefetchHooks Function({
            bool commandId,
            bool categoryId,
            bool incomeSourceId,
            bool cashEffectsRefs,
            bool debtEffectsRefs,
            bool paymentApplicationsRefs,
            bool reservationMovementsRefs,
          })
        > {
  $$LedgerEventsTableTableManager(_$BadyetDatabase db, $LedgerEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String> effectiveLocalDate = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String> postedAtUtc = const Value.absent(),
                Value<String> commandId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> incomeSourceId = const Value.absent(),
                Value<String?> correctionGroupId = const Value.absent(),
                Value<String?> reversesEventId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEventsCompanion(
                id: id,
                eventType: eventType,
                effectiveLocalDate: effectiveLocalDate,
                timezone: timezone,
                postedAtUtc: postedAtUtc,
                commandId: commandId,
                categoryId: categoryId,
                incomeSourceId: incomeSourceId,
                correctionGroupId: correctionGroupId,
                reversesEventId: reversesEventId,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String eventType,
                required String effectiveLocalDate,
                required String timezone,
                required String postedAtUtc,
                required String commandId,
                Value<String?> categoryId = const Value.absent(),
                Value<String?> incomeSourceId = const Value.absent(),
                Value<String?> correctionGroupId = const Value.absent(),
                Value<String?> reversesEventId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LedgerEventsCompanion.insert(
                id: id,
                eventType: eventType,
                effectiveLocalDate: effectiveLocalDate,
                timezone: timezone,
                postedAtUtc: postedAtUtc,
                commandId: commandId,
                categoryId: categoryId,
                incomeSourceId: incomeSourceId,
                correctionGroupId: correctionGroupId,
                reversesEventId: reversesEventId,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LedgerEventsTable, LedgerEvent>(table),
                  $$LedgerEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                commandId = false,
                categoryId = false,
                incomeSourceId = false,
                cashEffectsRefs = false,
                debtEffectsRefs = false,
                paymentApplicationsRefs = false,
                reservationMovementsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cashEffectsRefs) db.cashEffects,
                    if (debtEffectsRefs) db.debtEffects,
                    if (paymentApplicationsRefs) db.paymentApplications,
                    if (reservationMovementsRefs) db.reservationMovements,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (commandId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.commandId,
                            referencedTable: $$LedgerEventsTableReferences
                                ._commandIdTable(db),
                            referencedColumn: $$LedgerEventsTableReferences
                                ._commandIdTable(db)
                                .commandId,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$LedgerEventsTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$LedgerEventsTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (incomeSourceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.incomeSourceId,
                            referencedTable: $$LedgerEventsTableReferences
                                ._incomeSourceIdTable(db),
                            referencedColumn: $$LedgerEventsTableReferences
                                ._incomeSourceIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (cashEffectsRefs)
                        await $_getPrefetchedDataByColumns<
                          LedgerEvent,
                          $LedgerEventsTable,
                          CashEffect,
                          $CashEffectsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LedgerEventsTableReferences
                              ._cashEffectsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LedgerEventsTableReferences(
                                db,
                                table,
                                p0,
                              ).cashEffectsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                      if (debtEffectsRefs)
                        await $_getPrefetchedDataByColumns<
                          LedgerEvent,
                          $LedgerEventsTable,
                          DebtEffect,
                          $DebtEffectsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LedgerEventsTableReferences
                              ._debtEffectsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LedgerEventsTableReferences(
                                db,
                                table,
                                p0,
                              ).debtEffectsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                      if (paymentApplicationsRefs)
                        await $_getPrefetchedDataByColumns<
                          LedgerEvent,
                          $LedgerEventsTable,
                          PaymentApplication,
                          $PaymentApplicationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LedgerEventsTableReferences
                              ._paymentApplicationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LedgerEventsTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentApplicationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                      if (reservationMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          LedgerEvent,
                          $LedgerEventsTable,
                          ReservationMovement,
                          $ReservationMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LedgerEventsTableReferences
                              ._reservationMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LedgerEventsTableReferences(
                                db,
                                table,
                                p0,
                              ).reservationMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LedgerEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $LedgerEventsTable,
      LedgerEvent,
      $$LedgerEventsTableFilterComposer,
      $$LedgerEventsTableOrderingComposer,
      $$LedgerEventsTableAnnotationComposer,
      $$LedgerEventsTableCreateCompanionBuilder,
      $$LedgerEventsTableUpdateCompanionBuilder,
      (LedgerEvent, $$LedgerEventsTableReferences),
      LedgerEvent,
      PrefetchHooks Function({
        bool commandId,
        bool categoryId,
        bool incomeSourceId,
        bool cashEffectsRefs,
        bool debtEffectsRefs,
        bool paymentApplicationsRefs,
        bool reservationMovementsRefs,
      })
    >;
typedef $$CashEffectsTableCreateCompanionBuilder =
    CashEffectsCompanion Function({
      required String id,
      required String eventId,
      required String accountId,
      required int signedAmountCentavos,
      Value<String> currency,
      Value<int> rowid,
    });
typedef $$CashEffectsTableUpdateCompanionBuilder =
    CashEffectsCompanion Function({
      Value<String> id,
      Value<String> eventId,
      Value<String> accountId,
      Value<int> signedAmountCentavos,
      Value<String> currency,
      Value<int> rowid,
    });

final class $$CashEffectsTableReferences
    extends BaseReferences<_$BadyetDatabase, $CashEffectsTable, CashEffect> {
  $$CashEffectsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LedgerEventsTable _eventIdTable(_$BadyetDatabase db) =>
      db.ledgerEvents.createAlias('cash_effects__event_id__ledger_events__id');

  $$LedgerEventsTableProcessedTableManager get eventId {
    final $_column = $_itemColumn<String>('event_id')!;

    final manager = $$LedgerEventsTableTableManager(
      $_db,
      $_db.ledgerEvents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FinancialAccountsTable _accountIdTable(_$BadyetDatabase db) => db
      .financialAccounts
      .createAlias('cash_effects__account_id__financial_accounts__id');

  $$FinancialAccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$FinancialAccountsTableTableManager(
      $_db,
      $_db.financialAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CashEffectsTableFilterComposer
    extends Composer<_$BadyetDatabase, $CashEffectsTable> {
  $$CashEffectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get signedAmountCentavos => $composableBuilder(
    column: $table.signedAmountCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  $$LedgerEventsTableFilterComposer get eventId {
    final $$LedgerEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableFilterComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FinancialAccountsTableFilterComposer get accountId {
    final $$FinancialAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.financialAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FinancialAccountsTableFilterComposer(
            $db: $db,
            $table: $db.financialAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CashEffectsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $CashEffectsTable> {
  $$CashEffectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get signedAmountCentavos => $composableBuilder(
    column: $table.signedAmountCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  $$LedgerEventsTableOrderingComposer get eventId {
    final $$LedgerEventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableOrderingComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FinancialAccountsTableOrderingComposer get accountId {
    final $$FinancialAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.financialAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FinancialAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.financialAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CashEffectsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $CashEffectsTable> {
  $$CashEffectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get signedAmountCentavos => $composableBuilder(
    column: $table.signedAmountCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  $$LedgerEventsTableAnnotationComposer get eventId {
    final $$LedgerEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FinancialAccountsTableAnnotationComposer get accountId {
    final $$FinancialAccountsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.accountId,
          referencedTable: $db.financialAccounts,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FinancialAccountsTableAnnotationComposer(
                $db: $db,
                $table: $db.financialAccounts,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$CashEffectsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $CashEffectsTable,
          CashEffect,
          $$CashEffectsTableFilterComposer,
          $$CashEffectsTableOrderingComposer,
          $$CashEffectsTableAnnotationComposer,
          $$CashEffectsTableCreateCompanionBuilder,
          $$CashEffectsTableUpdateCompanionBuilder,
          (CashEffect, $$CashEffectsTableReferences),
          CashEffect,
          PrefetchHooks Function({bool eventId, bool accountId})
        > {
  $$CashEffectsTableTableManager(_$BadyetDatabase db, $CashEffectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CashEffectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CashEffectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CashEffectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<int> signedAmountCentavos = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashEffectsCompanion(
                id: id,
                eventId: eventId,
                accountId: accountId,
                signedAmountCentavos: signedAmountCentavos,
                currency: currency,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String eventId,
                required String accountId,
                required int signedAmountCentavos,
                Value<String> currency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CashEffectsCompanion.insert(
                id: id,
                eventId: eventId,
                accountId: accountId,
                signedAmountCentavos: signedAmountCentavos,
                currency: currency,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CashEffectsTable, CashEffect>(table),
                  $$CashEffectsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false, accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.eventId,
                        referencedTable: $$CashEffectsTableReferences
                            ._eventIdTable(db),
                        referencedColumn: $$CashEffectsTableReferences
                            ._eventIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$CashEffectsTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$CashEffectsTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CashEffectsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $CashEffectsTable,
      CashEffect,
      $$CashEffectsTableFilterComposer,
      $$CashEffectsTableOrderingComposer,
      $$CashEffectsTableAnnotationComposer,
      $$CashEffectsTableCreateCompanionBuilder,
      $$CashEffectsTableUpdateCompanionBuilder,
      (CashEffect, $$CashEffectsTableReferences),
      CashEffect,
      PrefetchHooks Function({bool eventId, bool accountId})
    >;
typedef $$LiabilitiesTableCreateCompanionBuilder =
    LiabilitiesCompanion Function({
      required String id,
      required String name,
      Value<String?> lenderName,
      Value<String?> archivedAtUtc,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $$LiabilitiesTableUpdateCompanionBuilder =
    LiabilitiesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> lenderName,
      Value<String?> archivedAtUtc,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

final class $$LiabilitiesTableReferences
    extends BaseReferences<_$BadyetDatabase, $LiabilitiesTable, Liability> {
  $$LiabilitiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$DebtEffectsTable, List<DebtEffect>>
  _debtEffectsRefsTable(_$BadyetDatabase db) => MultiTypedResultKey.fromTable(
    db.debtEffects,
    aliasName: 'liabilities__id__debt_effects__liability_id',
  );

  $$DebtEffectsTableProcessedTableManager get debtEffectsRefs {
    final manager = $$DebtEffectsTableTableManager(
      $_db,
      $_db.debtEffects,
    ).filter((f) => f.liabilityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_debtEffectsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ObligationTemplatesTable,
    List<ObligationTemplate>
  >
  _obligationTemplatesRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.obligationTemplates,
        aliasName: 'liabilities__id__obligation_templates__liability_id',
      );

  $$ObligationTemplatesTableProcessedTableManager get obligationTemplatesRefs {
    final manager = $$ObligationTemplatesTableTableManager(
      $_db,
      $_db.obligationTemplates,
    ).filter((f) => f.liabilityId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _obligationTemplatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LiabilitiesTableFilterComposer
    extends Composer<_$BadyetDatabase, $LiabilitiesTable> {
  $$LiabilitiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lenderName => $composableBuilder(
    column: $table.lenderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> debtEffectsRefs(
    Expression<bool> Function($$DebtEffectsTableFilterComposer f) f,
  ) {
    final $$DebtEffectsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.debtEffects,
      getReferencedColumn: (t) => t.liabilityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtEffectsTableFilterComposer(
            $db: $db,
            $table: $db.debtEffects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> obligationTemplatesRefs(
    Expression<bool> Function($$ObligationTemplatesTableFilterComposer f) f,
  ) {
    final $$ObligationTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.obligationTemplates,
      getReferencedColumn: (t) => t.liabilityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObligationTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.obligationTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LiabilitiesTableOrderingComposer
    extends Composer<_$BadyetDatabase, $LiabilitiesTable> {
  $$LiabilitiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lenderName => $composableBuilder(
    column: $table.lenderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LiabilitiesTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $LiabilitiesTable> {
  $$LiabilitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get lenderName => $composableBuilder(
    column: $table.lenderName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  Expression<T> debtEffectsRefs<T extends Object>(
    Expression<T> Function($$DebtEffectsTableAnnotationComposer a) f,
  ) {
    final $$DebtEffectsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.debtEffects,
      getReferencedColumn: (t) => t.liabilityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DebtEffectsTableAnnotationComposer(
            $db: $db,
            $table: $db.debtEffects,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> obligationTemplatesRefs<T extends Object>(
    Expression<T> Function($$ObligationTemplatesTableAnnotationComposer a) f,
  ) {
    final $$ObligationTemplatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.obligationTemplates,
          getReferencedColumn: (t) => t.liabilityId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ObligationTemplatesTableAnnotationComposer(
                $db: $db,
                $table: $db.obligationTemplates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$LiabilitiesTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $LiabilitiesTable,
          Liability,
          $$LiabilitiesTableFilterComposer,
          $$LiabilitiesTableOrderingComposer,
          $$LiabilitiesTableAnnotationComposer,
          $$LiabilitiesTableCreateCompanionBuilder,
          $$LiabilitiesTableUpdateCompanionBuilder,
          (Liability, $$LiabilitiesTableReferences),
          Liability,
          PrefetchHooks Function({
            bool debtEffectsRefs,
            bool obligationTemplatesRefs,
          })
        > {
  $$LiabilitiesTableTableManager(_$BadyetDatabase db, $LiabilitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LiabilitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LiabilitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LiabilitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> lenderName = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LiabilitiesCompanion(
                id: id,
                name: name,
                lenderName: lenderName,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> lenderName = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => LiabilitiesCompanion.insert(
                id: id,
                name: name,
                lenderName: lenderName,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LiabilitiesTable, Liability>(table),
                  $$LiabilitiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({debtEffectsRefs = false, obligationTemplatesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (debtEffectsRefs) db.debtEffects,
                    if (obligationTemplatesRefs) db.obligationTemplates,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (debtEffectsRefs)
                        await $_getPrefetchedDataByColumns<
                          Liability,
                          $LiabilitiesTable,
                          DebtEffect,
                          $DebtEffectsTable
                        >(
                          currentTable: table,
                          referencedTable: $$LiabilitiesTableReferences
                              ._debtEffectsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LiabilitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).debtEffectsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'liability_id',
                          typedResults: items,
                        ),
                      if (obligationTemplatesRefs)
                        await $_getPrefetchedDataByColumns<
                          Liability,
                          $LiabilitiesTable,
                          ObligationTemplate,
                          $ObligationTemplatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$LiabilitiesTableReferences
                              ._obligationTemplatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$LiabilitiesTableReferences(
                                db,
                                table,
                                p0,
                              ).obligationTemplatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'liability_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$LiabilitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $LiabilitiesTable,
      Liability,
      $$LiabilitiesTableFilterComposer,
      $$LiabilitiesTableOrderingComposer,
      $$LiabilitiesTableAnnotationComposer,
      $$LiabilitiesTableCreateCompanionBuilder,
      $$LiabilitiesTableUpdateCompanionBuilder,
      (Liability, $$LiabilitiesTableReferences),
      Liability,
      PrefetchHooks Function({
        bool debtEffectsRefs,
        bool obligationTemplatesRefs,
      })
    >;
typedef $$DebtEffectsTableCreateCompanionBuilder =
    DebtEffectsCompanion Function({
      required String id,
      required String eventId,
      required String liabilityId,
      required int signedPrincipalCentavos,
      Value<int> interestCentavos,
      Value<int> feesCentavos,
      Value<String> currency,
      Value<int> rowid,
    });
typedef $$DebtEffectsTableUpdateCompanionBuilder =
    DebtEffectsCompanion Function({
      Value<String> id,
      Value<String> eventId,
      Value<String> liabilityId,
      Value<int> signedPrincipalCentavos,
      Value<int> interestCentavos,
      Value<int> feesCentavos,
      Value<String> currency,
      Value<int> rowid,
    });

final class $$DebtEffectsTableReferences
    extends BaseReferences<_$BadyetDatabase, $DebtEffectsTable, DebtEffect> {
  $$DebtEffectsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LedgerEventsTable _eventIdTable(_$BadyetDatabase db) =>
      db.ledgerEvents.createAlias('debt_effects__event_id__ledger_events__id');

  $$LedgerEventsTableProcessedTableManager get eventId {
    final $_column = $_itemColumn<String>('event_id')!;

    final manager = $$LedgerEventsTableTableManager(
      $_db,
      $_db.ledgerEvents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LiabilitiesTable _liabilityIdTable(_$BadyetDatabase db) =>
      db.liabilities.createAlias('debt_effects__liability_id__liabilities__id');

  $$LiabilitiesTableProcessedTableManager get liabilityId {
    final $_column = $_itemColumn<String>('liability_id')!;

    final manager = $$LiabilitiesTableTableManager(
      $_db,
      $_db.liabilities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_liabilityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DebtEffectsTableFilterComposer
    extends Composer<_$BadyetDatabase, $DebtEffectsTable> {
  $$DebtEffectsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get signedPrincipalCentavos => $composableBuilder(
    column: $table.signedPrincipalCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get interestCentavos => $composableBuilder(
    column: $table.interestCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feesCentavos => $composableBuilder(
    column: $table.feesCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  $$LedgerEventsTableFilterComposer get eventId {
    final $$LedgerEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableFilterComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LiabilitiesTableFilterComposer get liabilityId {
    final $$LiabilitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.liabilityId,
      referencedTable: $db.liabilities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LiabilitiesTableFilterComposer(
            $db: $db,
            $table: $db.liabilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DebtEffectsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $DebtEffectsTable> {
  $$DebtEffectsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get signedPrincipalCentavos => $composableBuilder(
    column: $table.signedPrincipalCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get interestCentavos => $composableBuilder(
    column: $table.interestCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feesCentavos => $composableBuilder(
    column: $table.feesCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  $$LedgerEventsTableOrderingComposer get eventId {
    final $$LedgerEventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableOrderingComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LiabilitiesTableOrderingComposer get liabilityId {
    final $$LiabilitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.liabilityId,
      referencedTable: $db.liabilities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LiabilitiesTableOrderingComposer(
            $db: $db,
            $table: $db.liabilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DebtEffectsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $DebtEffectsTable> {
  $$DebtEffectsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get signedPrincipalCentavos => $composableBuilder(
    column: $table.signedPrincipalCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get interestCentavos => $composableBuilder(
    column: $table.interestCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get feesCentavos => $composableBuilder(
    column: $table.feesCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  $$LedgerEventsTableAnnotationComposer get eventId {
    final $$LedgerEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LiabilitiesTableAnnotationComposer get liabilityId {
    final $$LiabilitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.liabilityId,
      referencedTable: $db.liabilities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LiabilitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.liabilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DebtEffectsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $DebtEffectsTable,
          DebtEffect,
          $$DebtEffectsTableFilterComposer,
          $$DebtEffectsTableOrderingComposer,
          $$DebtEffectsTableAnnotationComposer,
          $$DebtEffectsTableCreateCompanionBuilder,
          $$DebtEffectsTableUpdateCompanionBuilder,
          (DebtEffect, $$DebtEffectsTableReferences),
          DebtEffect,
          PrefetchHooks Function({bool eventId, bool liabilityId})
        > {
  $$DebtEffectsTableTableManager(_$BadyetDatabase db, $DebtEffectsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DebtEffectsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DebtEffectsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DebtEffectsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> liabilityId = const Value.absent(),
                Value<int> signedPrincipalCentavos = const Value.absent(),
                Value<int> interestCentavos = const Value.absent(),
                Value<int> feesCentavos = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DebtEffectsCompanion(
                id: id,
                eventId: eventId,
                liabilityId: liabilityId,
                signedPrincipalCentavos: signedPrincipalCentavos,
                interestCentavos: interestCentavos,
                feesCentavos: feesCentavos,
                currency: currency,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String eventId,
                required String liabilityId,
                required int signedPrincipalCentavos,
                Value<int> interestCentavos = const Value.absent(),
                Value<int> feesCentavos = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DebtEffectsCompanion.insert(
                id: id,
                eventId: eventId,
                liabilityId: liabilityId,
                signedPrincipalCentavos: signedPrincipalCentavos,
                interestCentavos: interestCentavos,
                feesCentavos: feesCentavos,
                currency: currency,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DebtEffectsTable, DebtEffect>(table),
                  $$DebtEffectsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false, liabilityId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.eventId,
                        referencedTable: $$DebtEffectsTableReferences
                            ._eventIdTable(db),
                        referencedColumn: $$DebtEffectsTableReferences
                            ._eventIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (liabilityId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.liabilityId,
                        referencedTable: $$DebtEffectsTableReferences
                            ._liabilityIdTable(db),
                        referencedColumn: $$DebtEffectsTableReferences
                            ._liabilityIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DebtEffectsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $DebtEffectsTable,
      DebtEffect,
      $$DebtEffectsTableFilterComposer,
      $$DebtEffectsTableOrderingComposer,
      $$DebtEffectsTableAnnotationComposer,
      $$DebtEffectsTableCreateCompanionBuilder,
      $$DebtEffectsTableUpdateCompanionBuilder,
      (DebtEffect, $$DebtEffectsTableReferences),
      DebtEffect,
      PrefetchHooks Function({bool eventId, bool liabilityId})
    >;
typedef $$ObligationTemplatesTableCreateCompanionBuilder =
    ObligationTemplatesCompanion Function({
      required String id,
      required String name,
      Value<String> kind,
      required int amountCentavos,
      Value<String> currency,
      required String frequency,
      required String anchorLocalDate,
      Value<int?> nominalDay1,
      Value<int?> nominalDay2,
      Value<int> scheduleRevision,
      required String timezone,
      Value<String?> liabilityId,
      Value<String?> categoryId,
      Value<String?> archivedAtUtc,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $$ObligationTemplatesTableUpdateCompanionBuilder =
    ObligationTemplatesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> kind,
      Value<int> amountCentavos,
      Value<String> currency,
      Value<String> frequency,
      Value<String> anchorLocalDate,
      Value<int?> nominalDay1,
      Value<int?> nominalDay2,
      Value<int> scheduleRevision,
      Value<String> timezone,
      Value<String?> liabilityId,
      Value<String?> categoryId,
      Value<String?> archivedAtUtc,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

final class $$ObligationTemplatesTableReferences
    extends
        BaseReferences<
          _$BadyetDatabase,
          $ObligationTemplatesTable,
          ObligationTemplate
        > {
  $$ObligationTemplatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LiabilitiesTable _liabilityIdTable(_$BadyetDatabase db) => db
      .liabilities
      .createAlias('obligation_templates__liability_id__liabilities__id');

  $$LiabilitiesTableProcessedTableManager? get liabilityId {
    final $_column = $_itemColumn<String>('liability_id');
    if ($_column == null) return null;
    final manager = $$LiabilitiesTableTableManager(
      $_db,
      $_db.liabilities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_liabilityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SpendingCategoriesTable _categoryIdTable(_$BadyetDatabase db) =>
      db.spendingCategories.createAlias(
        'obligation_templates__category_id__spending_categories__id',
      );

  $$SpendingCategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$SpendingCategoriesTableTableManager(
      $_db,
      $_db.spendingCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ObligationOccurrencesTable,
    List<ObligationOccurrence>
  >
  _obligationOccurrencesRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.obligationOccurrences,
        aliasName:
            'obligation_templates__id__obligation_occurrences__template_id',
      );

  $$ObligationOccurrencesTableProcessedTableManager
  get obligationOccurrencesRefs {
    final manager = $$ObligationOccurrencesTableTableManager(
      $_db,
      $_db.obligationOccurrences,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _obligationOccurrencesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ObligationTemplatesTableFilterComposer
    extends Composer<_$BadyetDatabase, $ObligationTemplatesTable> {
  $$ObligationTemplatesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountCentavos => $composableBuilder(
    column: $table.amountCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchorLocalDate => $composableBuilder(
    column: $table.anchorLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nominalDay1 => $composableBuilder(
    column: $table.nominalDay1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nominalDay2 => $composableBuilder(
    column: $table.nominalDay2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduleRevision => $composableBuilder(
    column: $table.scheduleRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$LiabilitiesTableFilterComposer get liabilityId {
    final $$LiabilitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.liabilityId,
      referencedTable: $db.liabilities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LiabilitiesTableFilterComposer(
            $db: $db,
            $table: $db.liabilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SpendingCategoriesTableFilterComposer get categoryId {
    final $$SpendingCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.spendingCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpendingCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.spendingCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> obligationOccurrencesRefs(
    Expression<bool> Function($$ObligationOccurrencesTableFilterComposer f) f,
  ) {
    final $$ObligationOccurrencesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.obligationOccurrences,
          getReferencedColumn: (t) => t.templateId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ObligationOccurrencesTableFilterComposer(
                $db: $db,
                $table: $db.obligationOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ObligationTemplatesTableOrderingComposer
    extends Composer<_$BadyetDatabase, $ObligationTemplatesTable> {
  $$ObligationTemplatesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountCentavos => $composableBuilder(
    column: $table.amountCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchorLocalDate => $composableBuilder(
    column: $table.anchorLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nominalDay1 => $composableBuilder(
    column: $table.nominalDay1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nominalDay2 => $composableBuilder(
    column: $table.nominalDay2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduleRevision => $composableBuilder(
    column: $table.scheduleRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$LiabilitiesTableOrderingComposer get liabilityId {
    final $$LiabilitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.liabilityId,
      referencedTable: $db.liabilities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LiabilitiesTableOrderingComposer(
            $db: $db,
            $table: $db.liabilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SpendingCategoriesTableOrderingComposer get categoryId {
    final $$SpendingCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.spendingCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SpendingCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.spendingCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ObligationTemplatesTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $ObligationTemplatesTable> {
  $$ObligationTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amountCentavos => $composableBuilder(
    column: $table.amountCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<String> get anchorLocalDate => $composableBuilder(
    column: $table.anchorLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nominalDay1 => $composableBuilder(
    column: $table.nominalDay1,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nominalDay2 => $composableBuilder(
    column: $table.nominalDay2,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduleRevision => $composableBuilder(
    column: $table.scheduleRevision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  $$LiabilitiesTableAnnotationComposer get liabilityId {
    final $$LiabilitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.liabilityId,
      referencedTable: $db.liabilities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LiabilitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.liabilities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SpendingCategoriesTableAnnotationComposer get categoryId {
    final $$SpendingCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.spendingCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$SpendingCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.spendingCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> obligationOccurrencesRefs<T extends Object>(
    Expression<T> Function($$ObligationOccurrencesTableAnnotationComposer a) f,
  ) {
    final $$ObligationOccurrencesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.obligationOccurrences,
          getReferencedColumn: (t) => t.templateId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ObligationOccurrencesTableAnnotationComposer(
                $db: $db,
                $table: $db.obligationOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ObligationTemplatesTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $ObligationTemplatesTable,
          ObligationTemplate,
          $$ObligationTemplatesTableFilterComposer,
          $$ObligationTemplatesTableOrderingComposer,
          $$ObligationTemplatesTableAnnotationComposer,
          $$ObligationTemplatesTableCreateCompanionBuilder,
          $$ObligationTemplatesTableUpdateCompanionBuilder,
          (ObligationTemplate, $$ObligationTemplatesTableReferences),
          ObligationTemplate,
          PrefetchHooks Function({
            bool liabilityId,
            bool categoryId,
            bool obligationOccurrencesRefs,
          })
        > {
  $$ObligationTemplatesTableTableManager(
    _$BadyetDatabase db,
    $ObligationTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObligationTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ObligationTemplatesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ObligationTemplatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<int> amountCentavos = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<String> anchorLocalDate = const Value.absent(),
                Value<int?> nominalDay1 = const Value.absent(),
                Value<int?> nominalDay2 = const Value.absent(),
                Value<int> scheduleRevision = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String?> liabilityId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObligationTemplatesCompanion(
                id: id,
                name: name,
                kind: kind,
                amountCentavos: amountCentavos,
                currency: currency,
                frequency: frequency,
                anchorLocalDate: anchorLocalDate,
                nominalDay1: nominalDay1,
                nominalDay2: nominalDay2,
                scheduleRevision: scheduleRevision,
                timezone: timezone,
                liabilityId: liabilityId,
                categoryId: categoryId,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String> kind = const Value.absent(),
                required int amountCentavos,
                Value<String> currency = const Value.absent(),
                required String frequency,
                required String anchorLocalDate,
                Value<int?> nominalDay1 = const Value.absent(),
                Value<int?> nominalDay2 = const Value.absent(),
                Value<int> scheduleRevision = const Value.absent(),
                required String timezone,
                Value<String?> liabilityId = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => ObligationTemplatesCompanion.insert(
                id: id,
                name: name,
                kind: kind,
                amountCentavos: amountCentavos,
                currency: currency,
                frequency: frequency,
                anchorLocalDate: anchorLocalDate,
                nominalDay1: nominalDay1,
                nominalDay2: nominalDay2,
                scheduleRevision: scheduleRevision,
                timezone: timezone,
                liabilityId: liabilityId,
                categoryId: categoryId,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ObligationTemplatesTable, ObligationTemplate>(
                    table,
                  ),
                  $$ObligationTemplatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                liabilityId = false,
                categoryId = false,
                obligationOccurrencesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (obligationOccurrencesRefs) db.obligationOccurrences,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (liabilityId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.liabilityId,
                            referencedTable:
                                $$ObligationTemplatesTableReferences
                                    ._liabilityIdTable(db),
                            referencedColumn:
                                $$ObligationTemplatesTableReferences
                                    ._liabilityIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable:
                                $$ObligationTemplatesTableReferences
                                    ._categoryIdTable(db),
                            referencedColumn:
                                $$ObligationTemplatesTableReferences
                                    ._categoryIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (obligationOccurrencesRefs)
                        await $_getPrefetchedDataByColumns<
                          ObligationTemplate,
                          $ObligationTemplatesTable,
                          ObligationOccurrence,
                          $ObligationOccurrencesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ObligationTemplatesTableReferences
                              ._obligationOccurrencesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ObligationTemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).obligationOccurrencesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ObligationTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $ObligationTemplatesTable,
      ObligationTemplate,
      $$ObligationTemplatesTableFilterComposer,
      $$ObligationTemplatesTableOrderingComposer,
      $$ObligationTemplatesTableAnnotationComposer,
      $$ObligationTemplatesTableCreateCompanionBuilder,
      $$ObligationTemplatesTableUpdateCompanionBuilder,
      (ObligationTemplate, $$ObligationTemplatesTableReferences),
      ObligationTemplate,
      PrefetchHooks Function({
        bool liabilityId,
        bool categoryId,
        bool obligationOccurrencesRefs,
      })
    >;
typedef $$ObligationOccurrencesTableCreateCompanionBuilder =
    ObligationOccurrencesCompanion Function({
      required String id,
      required String templateId,
      required String occurrenceKey,
      required int scheduleRevision,
      required String dueLocalDate,
      required int dueAmountCentavos,
      Value<String> currency,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $$ObligationOccurrencesTableUpdateCompanionBuilder =
    ObligationOccurrencesCompanion Function({
      Value<String> id,
      Value<String> templateId,
      Value<String> occurrenceKey,
      Value<int> scheduleRevision,
      Value<String> dueLocalDate,
      Value<int> dueAmountCentavos,
      Value<String> currency,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

final class $$ObligationOccurrencesTableReferences
    extends
        BaseReferences<
          _$BadyetDatabase,
          $ObligationOccurrencesTable,
          ObligationOccurrence
        > {
  $$ObligationOccurrencesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ObligationTemplatesTable _templateIdTable(_$BadyetDatabase db) =>
      db.obligationTemplates.createAlias(
        'obligation_occurrences__template_id__obligation_templates__id',
      );

  $$ObligationTemplatesTableProcessedTableManager get templateId {
    final $_column = $_itemColumn<String>('template_id')!;

    final manager = $$ObligationTemplatesTableTableManager(
      $_db,
      $_db.obligationTemplates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $PaymentApplicationsTable,
    List<PaymentApplication>
  >
  _paymentApplicationsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.paymentApplications,
        aliasName:
            'obligation_occurrences__id__payment_applications__occurrence_id',
      );

  $$PaymentApplicationsTableProcessedTableManager get paymentApplicationsRefs {
    final manager = $$PaymentApplicationsTableTableManager(
      $_db,
      $_db.paymentApplications,
    ).filter((f) => f.occurrenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _paymentApplicationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ReservationMovementsTable,
    List<ReservationMovement>
  >
  _reservationMovementsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.reservationMovements,
        aliasName:
            'obligation_occurrences__id__reservation_movements__occurrence_id',
      );

  $$ReservationMovementsTableProcessedTableManager
  get reservationMovementsRefs {
    final manager = $$ReservationMovementsTableTableManager(
      $_db,
      $_db.reservationMovements,
    ).filter((f) => f.occurrenceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _reservationMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ObligationOccurrencesTableFilterComposer
    extends Composer<_$BadyetDatabase, $ObligationOccurrencesTable> {
  $$ObligationOccurrencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduleRevision => $composableBuilder(
    column: $table.scheduleRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dueLocalDate => $composableBuilder(
    column: $table.dueLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueAmountCentavos => $composableBuilder(
    column: $table.dueAmountCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$ObligationTemplatesTableFilterComposer get templateId {
    final $$ObligationTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.obligationTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ObligationTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.obligationTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> paymentApplicationsRefs(
    Expression<bool> Function($$PaymentApplicationsTableFilterComposer f) f,
  ) {
    final $$PaymentApplicationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.paymentApplications,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PaymentApplicationsTableFilterComposer(
            $db: $db,
            $table: $db.paymentApplications,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> reservationMovementsRefs(
    Expression<bool> Function($$ReservationMovementsTableFilterComposer f) f,
  ) {
    final $$ReservationMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reservationMovements,
      getReferencedColumn: (t) => t.occurrenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReservationMovementsTableFilterComposer(
            $db: $db,
            $table: $db.reservationMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ObligationOccurrencesTableOrderingComposer
    extends Composer<_$BadyetDatabase, $ObligationOccurrencesTable> {
  $$ObligationOccurrencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduleRevision => $composableBuilder(
    column: $table.scheduleRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dueLocalDate => $composableBuilder(
    column: $table.dueLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueAmountCentavos => $composableBuilder(
    column: $table.dueAmountCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$ObligationTemplatesTableOrderingComposer get templateId {
    final $$ObligationTemplatesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.templateId,
          referencedTable: $db.obligationTemplates,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ObligationTemplatesTableOrderingComposer(
                $db: $db,
                $table: $db.obligationTemplates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ObligationOccurrencesTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $ObligationOccurrencesTable> {
  $$ObligationOccurrencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get occurrenceKey => $composableBuilder(
    column: $table.occurrenceKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get scheduleRevision => $composableBuilder(
    column: $table.scheduleRevision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dueLocalDate => $composableBuilder(
    column: $table.dueLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueAmountCentavos => $composableBuilder(
    column: $table.dueAmountCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  $$ObligationTemplatesTableAnnotationComposer get templateId {
    final $$ObligationTemplatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.templateId,
          referencedTable: $db.obligationTemplates,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ObligationTemplatesTableAnnotationComposer(
                $db: $db,
                $table: $db.obligationTemplates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> paymentApplicationsRefs<T extends Object>(
    Expression<T> Function($$PaymentApplicationsTableAnnotationComposer a) f,
  ) {
    final $$PaymentApplicationsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.paymentApplications,
          getReferencedColumn: (t) => t.occurrenceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$PaymentApplicationsTableAnnotationComposer(
                $db: $db,
                $table: $db.paymentApplications,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> reservationMovementsRefs<T extends Object>(
    Expression<T> Function($$ReservationMovementsTableAnnotationComposer a) f,
  ) {
    final $$ReservationMovementsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.reservationMovements,
          getReferencedColumn: (t) => t.occurrenceId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ReservationMovementsTableAnnotationComposer(
                $db: $db,
                $table: $db.reservationMovements,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ObligationOccurrencesTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $ObligationOccurrencesTable,
          ObligationOccurrence,
          $$ObligationOccurrencesTableFilterComposer,
          $$ObligationOccurrencesTableOrderingComposer,
          $$ObligationOccurrencesTableAnnotationComposer,
          $$ObligationOccurrencesTableCreateCompanionBuilder,
          $$ObligationOccurrencesTableUpdateCompanionBuilder,
          (ObligationOccurrence, $$ObligationOccurrencesTableReferences),
          ObligationOccurrence,
          PrefetchHooks Function({
            bool templateId,
            bool paymentApplicationsRefs,
            bool reservationMovementsRefs,
          })
        > {
  $$ObligationOccurrencesTableTableManager(
    _$BadyetDatabase db,
    $ObligationOccurrencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ObligationOccurrencesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ObligationOccurrencesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ObligationOccurrencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> templateId = const Value.absent(),
                Value<String> occurrenceKey = const Value.absent(),
                Value<int> scheduleRevision = const Value.absent(),
                Value<String> dueLocalDate = const Value.absent(),
                Value<int> dueAmountCentavos = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ObligationOccurrencesCompanion(
                id: id,
                templateId: templateId,
                occurrenceKey: occurrenceKey,
                scheduleRevision: scheduleRevision,
                dueLocalDate: dueLocalDate,
                dueAmountCentavos: dueAmountCentavos,
                currency: currency,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String templateId,
                required String occurrenceKey,
                required int scheduleRevision,
                required String dueLocalDate,
                required int dueAmountCentavos,
                Value<String> currency = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => ObligationOccurrencesCompanion.insert(
                id: id,
                templateId: templateId,
                occurrenceKey: occurrenceKey,
                scheduleRevision: scheduleRevision,
                dueLocalDate: dueLocalDate,
                dueAmountCentavos: dueAmountCentavos,
                currency: currency,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ObligationOccurrencesTable,
                    ObligationOccurrence
                  >(table),
                  $$ObligationOccurrencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                templateId = false,
                paymentApplicationsRefs = false,
                reservationMovementsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (paymentApplicationsRefs) db.paymentApplications,
                    if (reservationMovementsRefs) db.reservationMovements,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (templateId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.templateId,
                            referencedTable:
                                $$ObligationOccurrencesTableReferences
                                    ._templateIdTable(db),
                            referencedColumn:
                                $$ObligationOccurrencesTableReferences
                                    ._templateIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (paymentApplicationsRefs)
                        await $_getPrefetchedDataByColumns<
                          ObligationOccurrence,
                          $ObligationOccurrencesTable,
                          PaymentApplication,
                          $PaymentApplicationsTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$ObligationOccurrencesTableReferences
                                  ._paymentApplicationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ObligationOccurrencesTableReferences(
                                db,
                                table,
                                p0,
                              ).paymentApplicationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'occurrence_id',
                          typedResults: items,
                        ),
                      if (reservationMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          ObligationOccurrence,
                          $ObligationOccurrencesTable,
                          ReservationMovement,
                          $ReservationMovementsTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$ObligationOccurrencesTableReferences
                                  ._reservationMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ObligationOccurrencesTableReferences(
                                db,
                                table,
                                p0,
                              ).reservationMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'occurrence_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ObligationOccurrencesTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $ObligationOccurrencesTable,
      ObligationOccurrence,
      $$ObligationOccurrencesTableFilterComposer,
      $$ObligationOccurrencesTableOrderingComposer,
      $$ObligationOccurrencesTableAnnotationComposer,
      $$ObligationOccurrencesTableCreateCompanionBuilder,
      $$ObligationOccurrencesTableUpdateCompanionBuilder,
      (ObligationOccurrence, $$ObligationOccurrencesTableReferences),
      ObligationOccurrence,
      PrefetchHooks Function({
        bool templateId,
        bool paymentApplicationsRefs,
        bool reservationMovementsRefs,
      })
    >;
typedef $$PaymentApplicationsTableCreateCompanionBuilder =
    PaymentApplicationsCompanion Function({
      required String id,
      required String eventId,
      required String occurrenceId,
      required int signedAmountCentavos,
      Value<String> currency,
      Value<int> rowid,
    });
typedef $$PaymentApplicationsTableUpdateCompanionBuilder =
    PaymentApplicationsCompanion Function({
      Value<String> id,
      Value<String> eventId,
      Value<String> occurrenceId,
      Value<int> signedAmountCentavos,
      Value<String> currency,
      Value<int> rowid,
    });

final class $$PaymentApplicationsTableReferences
    extends
        BaseReferences<
          _$BadyetDatabase,
          $PaymentApplicationsTable,
          PaymentApplication
        > {
  $$PaymentApplicationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $LedgerEventsTable _eventIdTable(_$BadyetDatabase db) => db
      .ledgerEvents
      .createAlias('payment_applications__event_id__ledger_events__id');

  $$LedgerEventsTableProcessedTableManager get eventId {
    final $_column = $_itemColumn<String>('event_id')!;

    final manager = $$LedgerEventsTableTableManager(
      $_db,
      $_db.ledgerEvents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ObligationOccurrencesTable _occurrenceIdTable(_$BadyetDatabase db) =>
      db.obligationOccurrences.createAlias(
        'payment_applications__occurrence_id__obligation_occurrences__id',
      );

  $$ObligationOccurrencesTableProcessedTableManager get occurrenceId {
    final $_column = $_itemColumn<String>('occurrence_id')!;

    final manager = $$ObligationOccurrencesTableTableManager(
      $_db,
      $_db.obligationOccurrences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_occurrenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PaymentApplicationsTableFilterComposer
    extends Composer<_$BadyetDatabase, $PaymentApplicationsTable> {
  $$PaymentApplicationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get signedAmountCentavos => $composableBuilder(
    column: $table.signedAmountCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  $$LedgerEventsTableFilterComposer get eventId {
    final $$LedgerEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableFilterComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ObligationOccurrencesTableFilterComposer get occurrenceId {
    final $$ObligationOccurrencesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.occurrenceId,
          referencedTable: $db.obligationOccurrences,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ObligationOccurrencesTableFilterComposer(
                $db: $db,
                $table: $db.obligationOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$PaymentApplicationsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $PaymentApplicationsTable> {
  $$PaymentApplicationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get signedAmountCentavos => $composableBuilder(
    column: $table.signedAmountCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  $$LedgerEventsTableOrderingComposer get eventId {
    final $$LedgerEventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableOrderingComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ObligationOccurrencesTableOrderingComposer get occurrenceId {
    final $$ObligationOccurrencesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.occurrenceId,
          referencedTable: $db.obligationOccurrences,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ObligationOccurrencesTableOrderingComposer(
                $db: $db,
                $table: $db.obligationOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$PaymentApplicationsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $PaymentApplicationsTable> {
  $$PaymentApplicationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get signedAmountCentavos => $composableBuilder(
    column: $table.signedAmountCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  $$LedgerEventsTableAnnotationComposer get eventId {
    final $$LedgerEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ObligationOccurrencesTableAnnotationComposer get occurrenceId {
    final $$ObligationOccurrencesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.occurrenceId,
          referencedTable: $db.obligationOccurrences,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ObligationOccurrencesTableAnnotationComposer(
                $db: $db,
                $table: $db.obligationOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$PaymentApplicationsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $PaymentApplicationsTable,
          PaymentApplication,
          $$PaymentApplicationsTableFilterComposer,
          $$PaymentApplicationsTableOrderingComposer,
          $$PaymentApplicationsTableAnnotationComposer,
          $$PaymentApplicationsTableCreateCompanionBuilder,
          $$PaymentApplicationsTableUpdateCompanionBuilder,
          (PaymentApplication, $$PaymentApplicationsTableReferences),
          PaymentApplication,
          PrefetchHooks Function({bool eventId, bool occurrenceId})
        > {
  $$PaymentApplicationsTableTableManager(
    _$BadyetDatabase db,
    $PaymentApplicationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PaymentApplicationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PaymentApplicationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$PaymentApplicationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<String> occurrenceId = const Value.absent(),
                Value<int> signedAmountCentavos = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentApplicationsCompanion(
                id: id,
                eventId: eventId,
                occurrenceId: occurrenceId,
                signedAmountCentavos: signedAmountCentavos,
                currency: currency,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String eventId,
                required String occurrenceId,
                required int signedAmountCentavos,
                Value<String> currency = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PaymentApplicationsCompanion.insert(
                id: id,
                eventId: eventId,
                occurrenceId: occurrenceId,
                signedAmountCentavos: signedAmountCentavos,
                currency: currency,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PaymentApplicationsTable, PaymentApplication>(
                    table,
                  ),
                  $$PaymentApplicationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false, occurrenceId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.eventId,
                        referencedTable: $$PaymentApplicationsTableReferences
                            ._eventIdTable(db),
                        referencedColumn: $$PaymentApplicationsTableReferences
                            ._eventIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (occurrenceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.occurrenceId,
                        referencedTable: $$PaymentApplicationsTableReferences
                            ._occurrenceIdTable(db),
                        referencedColumn: $$PaymentApplicationsTableReferences
                            ._occurrenceIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PaymentApplicationsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $PaymentApplicationsTable,
      PaymentApplication,
      $$PaymentApplicationsTableFilterComposer,
      $$PaymentApplicationsTableOrderingComposer,
      $$PaymentApplicationsTableAnnotationComposer,
      $$PaymentApplicationsTableCreateCompanionBuilder,
      $$PaymentApplicationsTableUpdateCompanionBuilder,
      (PaymentApplication, $$PaymentApplicationsTableReferences),
      PaymentApplication,
      PrefetchHooks Function({bool eventId, bool occurrenceId})
    >;
typedef $$ReservationMovementsTableCreateCompanionBuilder =
    ReservationMovementsCompanion Function({
      required String id,
      required String occurrenceId,
      required String accountId,
      required int signedAmountCentavos,
      Value<String> currency,
      Value<String?> eventId,
      required String commandId,
      required String effectiveLocalDate,
      required String timezone,
      required String postedAtUtc,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$ReservationMovementsTableUpdateCompanionBuilder =
    ReservationMovementsCompanion Function({
      Value<String> id,
      Value<String> occurrenceId,
      Value<String> accountId,
      Value<int> signedAmountCentavos,
      Value<String> currency,
      Value<String?> eventId,
      Value<String> commandId,
      Value<String> effectiveLocalDate,
      Value<String> timezone,
      Value<String> postedAtUtc,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$ReservationMovementsTableReferences
    extends
        BaseReferences<
          _$BadyetDatabase,
          $ReservationMovementsTable,
          ReservationMovement
        > {
  $$ReservationMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ObligationOccurrencesTable _occurrenceIdTable(_$BadyetDatabase db) =>
      db.obligationOccurrences.createAlias(
        'reservation_movements__occurrence_id__obligation_occurrences__id',
      );

  $$ObligationOccurrencesTableProcessedTableManager get occurrenceId {
    final $_column = $_itemColumn<String>('occurrence_id')!;

    final manager = $$ObligationOccurrencesTableTableManager(
      $_db,
      $_db.obligationOccurrences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_occurrenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FinancialAccountsTable _accountIdTable(_$BadyetDatabase db) => db
      .financialAccounts
      .createAlias('reservation_movements__account_id__financial_accounts__id');

  $$FinancialAccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$FinancialAccountsTableTableManager(
      $_db,
      $_db.financialAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $LedgerEventsTable _eventIdTable(_$BadyetDatabase db) => db
      .ledgerEvents
      .createAlias('reservation_movements__event_id__ledger_events__id');

  $$LedgerEventsTableProcessedTableManager? get eventId {
    final $_column = $_itemColumn<String>('event_id');
    if ($_column == null) return null;
    final manager = $$LedgerEventsTableTableManager(
      $_db,
      $_db.ledgerEvents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CommandReceiptsTable _commandIdTable(_$BadyetDatabase db) =>
      db.commandReceipts.createAlias(
        'reservation_movements__command_id__command_receipts__command_id',
      );

  $$CommandReceiptsTableProcessedTableManager get commandId {
    final $_column = $_itemColumn<String>('command_id')!;

    final manager = $$CommandReceiptsTableTableManager(
      $_db,
      $_db.commandReceipts,
    ).filter((f) => f.commandId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_commandIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReservationMovementsTableFilterComposer
    extends Composer<_$BadyetDatabase, $ReservationMovementsTable> {
  $$ReservationMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get signedAmountCentavos => $composableBuilder(
    column: $table.signedAmountCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$ObligationOccurrencesTableFilterComposer get occurrenceId {
    final $$ObligationOccurrencesTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.occurrenceId,
          referencedTable: $db.obligationOccurrences,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ObligationOccurrencesTableFilterComposer(
                $db: $db,
                $table: $db.obligationOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$FinancialAccountsTableFilterComposer get accountId {
    final $$FinancialAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.financialAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FinancialAccountsTableFilterComposer(
            $db: $db,
            $table: $db.financialAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LedgerEventsTableFilterComposer get eventId {
    final $$LedgerEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableFilterComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CommandReceiptsTableFilterComposer get commandId {
    final $$CommandReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReservationMovementsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $ReservationMovementsTable> {
  $$ReservationMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get signedAmountCentavos => $composableBuilder(
    column: $table.signedAmountCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$ObligationOccurrencesTableOrderingComposer get occurrenceId {
    final $$ObligationOccurrencesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.occurrenceId,
          referencedTable: $db.obligationOccurrences,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ObligationOccurrencesTableOrderingComposer(
                $db: $db,
                $table: $db.obligationOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$FinancialAccountsTableOrderingComposer get accountId {
    final $$FinancialAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.financialAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FinancialAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.financialAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$LedgerEventsTableOrderingComposer get eventId {
    final $$LedgerEventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableOrderingComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CommandReceiptsTableOrderingComposer get commandId {
    final $$CommandReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReservationMovementsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $ReservationMovementsTable> {
  $$ReservationMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get signedAmountCentavos => $composableBuilder(
    column: $table.signedAmountCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$ObligationOccurrencesTableAnnotationComposer get occurrenceId {
    final $$ObligationOccurrencesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.occurrenceId,
          referencedTable: $db.obligationOccurrences,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ObligationOccurrencesTableAnnotationComposer(
                $db: $db,
                $table: $db.obligationOccurrences,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$FinancialAccountsTableAnnotationComposer get accountId {
    final $$FinancialAccountsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.accountId,
          referencedTable: $db.financialAccounts,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FinancialAccountsTableAnnotationComposer(
                $db: $db,
                $table: $db.financialAccounts,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$LedgerEventsTableAnnotationComposer get eventId {
    final $$LedgerEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.ledgerEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LedgerEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.ledgerEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CommandReceiptsTableAnnotationComposer get commandId {
    final $$CommandReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReservationMovementsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $ReservationMovementsTable,
          ReservationMovement,
          $$ReservationMovementsTableFilterComposer,
          $$ReservationMovementsTableOrderingComposer,
          $$ReservationMovementsTableAnnotationComposer,
          $$ReservationMovementsTableCreateCompanionBuilder,
          $$ReservationMovementsTableUpdateCompanionBuilder,
          (ReservationMovement, $$ReservationMovementsTableReferences),
          ReservationMovement,
          PrefetchHooks Function({
            bool occurrenceId,
            bool accountId,
            bool eventId,
            bool commandId,
          })
        > {
  $$ReservationMovementsTableTableManager(
    _$BadyetDatabase db,
    $ReservationMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReservationMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReservationMovementsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ReservationMovementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> occurrenceId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<int> signedAmountCentavos = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                Value<String> commandId = const Value.absent(),
                Value<String> effectiveLocalDate = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String> postedAtUtc = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReservationMovementsCompanion(
                id: id,
                occurrenceId: occurrenceId,
                accountId: accountId,
                signedAmountCentavos: signedAmountCentavos,
                currency: currency,
                eventId: eventId,
                commandId: commandId,
                effectiveLocalDate: effectiveLocalDate,
                timezone: timezone,
                postedAtUtc: postedAtUtc,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String occurrenceId,
                required String accountId,
                required int signedAmountCentavos,
                Value<String> currency = const Value.absent(),
                Value<String?> eventId = const Value.absent(),
                required String commandId,
                required String effectiveLocalDate,
                required String timezone,
                required String postedAtUtc,
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReservationMovementsCompanion.insert(
                id: id,
                occurrenceId: occurrenceId,
                accountId: accountId,
                signedAmountCentavos: signedAmountCentavos,
                currency: currency,
                eventId: eventId,
                commandId: commandId,
                effectiveLocalDate: effectiveLocalDate,
                timezone: timezone,
                postedAtUtc: postedAtUtc,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReservationMovementsTable, ReservationMovement>(
                    table,
                  ),
                  $$ReservationMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                occurrenceId = false,
                accountId = false,
                eventId = false,
                commandId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (occurrenceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.occurrenceId,
                            referencedTable:
                                $$ReservationMovementsTableReferences
                                    ._occurrenceIdTable(db),
                            referencedColumn:
                                $$ReservationMovementsTableReferences
                                    ._occurrenceIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (accountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountId,
                            referencedTable:
                                $$ReservationMovementsTableReferences
                                    ._accountIdTable(db),
                            referencedColumn:
                                $$ReservationMovementsTableReferences
                                    ._accountIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (eventId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.eventId,
                            referencedTable:
                                $$ReservationMovementsTableReferences
                                    ._eventIdTable(db),
                            referencedColumn:
                                $$ReservationMovementsTableReferences
                                    ._eventIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (commandId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.commandId,
                            referencedTable:
                                $$ReservationMovementsTableReferences
                                    ._commandIdTable(db),
                            referencedColumn:
                                $$ReservationMovementsTableReferences
                                    ._commandIdTable(db)
                                    .commandId,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$ReservationMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $ReservationMovementsTable,
      ReservationMovement,
      $$ReservationMovementsTableFilterComposer,
      $$ReservationMovementsTableOrderingComposer,
      $$ReservationMovementsTableAnnotationComposer,
      $$ReservationMovementsTableCreateCompanionBuilder,
      $$ReservationMovementsTableUpdateCompanionBuilder,
      (ReservationMovement, $$ReservationMovementsTableReferences),
      ReservationMovement,
      PrefetchHooks Function({
        bool occurrenceId,
        bool accountId,
        bool eventId,
        bool commandId,
      })
    >;
typedef $$FinancialRhythmsTableCreateCompanionBuilder =
    FinancialRhythmsCompanion Function({
      required String id,
      required String name,
      Value<int> scheduleRevision,
      required String frequency,
      required String anchorLocalDate,
      Value<int?> nominalDay1,
      Value<int?> nominalDay2,
      required String timezone,
      Value<bool> isActive,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $$FinancialRhythmsTableUpdateCompanionBuilder =
    FinancialRhythmsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<int> scheduleRevision,
      Value<String> frequency,
      Value<String> anchorLocalDate,
      Value<int?> nominalDay1,
      Value<int?> nominalDay2,
      Value<String> timezone,
      Value<bool> isActive,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

class $$FinancialRhythmsTableFilterComposer
    extends Composer<_$BadyetDatabase, $FinancialRhythmsTable> {
  $$FinancialRhythmsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get scheduleRevision => $composableBuilder(
    column: $table.scheduleRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anchorLocalDate => $composableBuilder(
    column: $table.anchorLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nominalDay1 => $composableBuilder(
    column: $table.nominalDay1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nominalDay2 => $composableBuilder(
    column: $table.nominalDay2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FinancialRhythmsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $FinancialRhythmsTable> {
  $$FinancialRhythmsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduleRevision => $composableBuilder(
    column: $table.scheduleRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anchorLocalDate => $composableBuilder(
    column: $table.anchorLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nominalDay1 => $composableBuilder(
    column: $table.nominalDay1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nominalDay2 => $composableBuilder(
    column: $table.nominalDay2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FinancialRhythmsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $FinancialRhythmsTable> {
  $$FinancialRhythmsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get scheduleRevision => $composableBuilder(
    column: $table.scheduleRevision,
    builder: (column) => column,
  );

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<String> get anchorLocalDate => $composableBuilder(
    column: $table.anchorLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nominalDay1 => $composableBuilder(
    column: $table.nominalDay1,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nominalDay2 => $composableBuilder(
    column: $table.nominalDay2,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );
}

class $$FinancialRhythmsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $FinancialRhythmsTable,
          FinancialRhythm,
          $$FinancialRhythmsTableFilterComposer,
          $$FinancialRhythmsTableOrderingComposer,
          $$FinancialRhythmsTableAnnotationComposer,
          $$FinancialRhythmsTableCreateCompanionBuilder,
          $$FinancialRhythmsTableUpdateCompanionBuilder,
          (
            FinancialRhythm,
            BaseReferences<
              _$BadyetDatabase,
              $FinancialRhythmsTable,
              FinancialRhythm
            >,
          ),
          FinancialRhythm,
          PrefetchHooks Function()
        > {
  $$FinancialRhythmsTableTableManager(
    _$BadyetDatabase db,
    $FinancialRhythmsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FinancialRhythmsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FinancialRhythmsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FinancialRhythmsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> scheduleRevision = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<String> anchorLocalDate = const Value.absent(),
                Value<int?> nominalDay1 = const Value.absent(),
                Value<int?> nominalDay2 = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FinancialRhythmsCompanion(
                id: id,
                name: name,
                scheduleRevision: scheduleRevision,
                frequency: frequency,
                anchorLocalDate: anchorLocalDate,
                nominalDay1: nominalDay1,
                nominalDay2: nominalDay2,
                timezone: timezone,
                isActive: isActive,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<int> scheduleRevision = const Value.absent(),
                required String frequency,
                required String anchorLocalDate,
                Value<int?> nominalDay1 = const Value.absent(),
                Value<int?> nominalDay2 = const Value.absent(),
                required String timezone,
                Value<bool> isActive = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => FinancialRhythmsCompanion.insert(
                id: id,
                name: name,
                scheduleRevision: scheduleRevision,
                frequency: frequency,
                anchorLocalDate: anchorLocalDate,
                nominalDay1: nominalDay1,
                nominalDay2: nominalDay2,
                timezone: timezone,
                isActive: isActive,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FinancialRhythmsTable, FinancialRhythm>(table),
                  BaseReferences<
                    _$BadyetDatabase,
                    $FinancialRhythmsTable,
                    FinancialRhythm
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FinancialRhythmsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $FinancialRhythmsTable,
      FinancialRhythm,
      $$FinancialRhythmsTableFilterComposer,
      $$FinancialRhythmsTableOrderingComposer,
      $$FinancialRhythmsTableAnnotationComposer,
      $$FinancialRhythmsTableCreateCompanionBuilder,
      $$FinancialRhythmsTableUpdateCompanionBuilder,
      (
        FinancialRhythm,
        BaseReferences<
          _$BadyetDatabase,
          $FinancialRhythmsTable,
          FinancialRhythm
        >,
      ),
      FinancialRhythm,
      PrefetchHooks Function()
    >;
typedef $$SavingsFundsTableCreateCompanionBuilder =
    SavingsFundsCompanion Function({
      required String id,
      required String name,
      Value<String?> archivedAtUtc,
      required String createdAtUtc,
      Value<int> rowid,
    });
typedef $$SavingsFundsTableUpdateCompanionBuilder =
    SavingsFundsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String?> archivedAtUtc,
      Value<String> createdAtUtc,
      Value<int> rowid,
    });

final class $$SavingsFundsTableReferences
    extends BaseReferences<_$BadyetDatabase, $SavingsFundsTable, SavingsFund> {
  $$SavingsFundsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SavingsTargetsTable, List<SavingsTarget>>
  _savingsTargetsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.savingsTargets,
        aliasName: 'savings_funds__id__savings_targets__fund_id',
      );

  $$SavingsTargetsTableProcessedTableManager get savingsTargetsRefs {
    final manager = $$SavingsTargetsTableTableManager(
      $_db,
      $_db.savingsTargets,
    ).filter((f) => f.fundId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_savingsTargetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FundingMovementsTable, List<FundingMovement>>
  _fundingMovementsRefsTable(_$BadyetDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.fundingMovements,
        aliasName: 'savings_funds__id__funding_movements__fund_id',
      );

  $$FundingMovementsTableProcessedTableManager get fundingMovementsRefs {
    final manager = $$FundingMovementsTableTableManager(
      $_db,
      $_db.fundingMovements,
    ).filter((f) => f.fundId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _fundingMovementsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SavingsFundsTableFilterComposer
    extends Composer<_$BadyetDatabase, $SavingsFundsTable> {
  $$SavingsFundsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> savingsTargetsRefs(
    Expression<bool> Function($$SavingsTargetsTableFilterComposer f) f,
  ) {
    final $$SavingsTargetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savingsTargets,
      getReferencedColumn: (t) => t.fundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsTargetsTableFilterComposer(
            $db: $db,
            $table: $db.savingsTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fundingMovementsRefs(
    Expression<bool> Function($$FundingMovementsTableFilterComposer f) f,
  ) {
    final $$FundingMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fundingMovements,
      getReferencedColumn: (t) => t.fundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FundingMovementsTableFilterComposer(
            $db: $db,
            $table: $db.fundingMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavingsFundsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $SavingsFundsTable> {
  $$SavingsFundsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SavingsFundsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $SavingsFundsTable> {
  $$SavingsFundsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get archivedAtUtc => $composableBuilder(
    column: $table.archivedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  Expression<T> savingsTargetsRefs<T extends Object>(
    Expression<T> Function($$SavingsTargetsTableAnnotationComposer a) f,
  ) {
    final $$SavingsTargetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savingsTargets,
      getReferencedColumn: (t) => t.fundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsTargetsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsTargets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fundingMovementsRefs<T extends Object>(
    Expression<T> Function($$FundingMovementsTableAnnotationComposer a) f,
  ) {
    final $$FundingMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fundingMovements,
      getReferencedColumn: (t) => t.fundId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FundingMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.fundingMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavingsFundsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $SavingsFundsTable,
          SavingsFund,
          $$SavingsFundsTableFilterComposer,
          $$SavingsFundsTableOrderingComposer,
          $$SavingsFundsTableAnnotationComposer,
          $$SavingsFundsTableCreateCompanionBuilder,
          $$SavingsFundsTableUpdateCompanionBuilder,
          (SavingsFund, $$SavingsFundsTableReferences),
          SavingsFund,
          PrefetchHooks Function({
            bool savingsTargetsRefs,
            bool fundingMovementsRefs,
          })
        > {
  $$SavingsFundsTableTableManager(_$BadyetDatabase db, $SavingsFundsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingsFundsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingsFundsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingsFundsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> archivedAtUtc = const Value.absent(),
                Value<String> createdAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavingsFundsCompanion(
                id: id,
                name: name,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> archivedAtUtc = const Value.absent(),
                required String createdAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => SavingsFundsCompanion.insert(
                id: id,
                name: name,
                archivedAtUtc: archivedAtUtc,
                createdAtUtc: createdAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavingsFundsTable, SavingsFund>(table),
                  $$SavingsFundsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({savingsTargetsRefs = false, fundingMovementsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (savingsTargetsRefs) db.savingsTargets,
                    if (fundingMovementsRefs) db.fundingMovements,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (savingsTargetsRefs)
                        await $_getPrefetchedDataByColumns<
                          SavingsFund,
                          $SavingsFundsTable,
                          SavingsTarget,
                          $SavingsTargetsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SavingsFundsTableReferences
                              ._savingsTargetsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SavingsFundsTableReferences(
                                db,
                                table,
                                p0,
                              ).savingsTargetsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'fund_id',
                          typedResults: items,
                        ),
                      if (fundingMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          SavingsFund,
                          $SavingsFundsTable,
                          FundingMovement,
                          $FundingMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$SavingsFundsTableReferences
                              ._fundingMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SavingsFundsTableReferences(
                                db,
                                table,
                                p0,
                              ).fundingMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'fund_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SavingsFundsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $SavingsFundsTable,
      SavingsFund,
      $$SavingsFundsTableFilterComposer,
      $$SavingsFundsTableOrderingComposer,
      $$SavingsFundsTableAnnotationComposer,
      $$SavingsFundsTableCreateCompanionBuilder,
      $$SavingsFundsTableUpdateCompanionBuilder,
      (SavingsFund, $$SavingsFundsTableReferences),
      SavingsFund,
      PrefetchHooks Function({
        bool savingsTargetsRefs,
        bool fundingMovementsRefs,
      })
    >;
typedef $$SavingsTargetsTableCreateCompanionBuilder =
    SavingsTargetsCompanion Function({
      required String id,
      required String fundId,
      required int targetAmountCentavos,
      Value<String> currency,
      Value<String?> targetLocalDate,
      required String effectiveAtUtc,
      required String commandId,
      Value<int> rowid,
    });
typedef $$SavingsTargetsTableUpdateCompanionBuilder =
    SavingsTargetsCompanion Function({
      Value<String> id,
      Value<String> fundId,
      Value<int> targetAmountCentavos,
      Value<String> currency,
      Value<String?> targetLocalDate,
      Value<String> effectiveAtUtc,
      Value<String> commandId,
      Value<int> rowid,
    });

final class $$SavingsTargetsTableReferences
    extends
        BaseReferences<_$BadyetDatabase, $SavingsTargetsTable, SavingsTarget> {
  $$SavingsTargetsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SavingsFundsTable _fundIdTable(_$BadyetDatabase db) => db.savingsFunds
      .createAlias('savings_targets__fund_id__savings_funds__id');

  $$SavingsFundsTableProcessedTableManager get fundId {
    final $_column = $_itemColumn<String>('fund_id')!;

    final manager = $$SavingsFundsTableTableManager(
      $_db,
      $_db.savingsFunds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CommandReceiptsTable _commandIdTable(_$BadyetDatabase db) => db
      .commandReceipts
      .createAlias('savings_targets__command_id__command_receipts__command_id');

  $$CommandReceiptsTableProcessedTableManager get commandId {
    final $_column = $_itemColumn<String>('command_id')!;

    final manager = $$CommandReceiptsTableTableManager(
      $_db,
      $_db.commandReceipts,
    ).filter((f) => f.commandId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_commandIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SavingsTargetsTableFilterComposer
    extends Composer<_$BadyetDatabase, $SavingsTargetsTable> {
  $$SavingsTargetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetAmountCentavos => $composableBuilder(
    column: $table.targetAmountCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get targetLocalDate => $composableBuilder(
    column: $table.targetLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveAtUtc => $composableBuilder(
    column: $table.effectiveAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$SavingsFundsTableFilterComposer get fundId {
    final $$SavingsFundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fundId,
      referencedTable: $db.savingsFunds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsFundsTableFilterComposer(
            $db: $db,
            $table: $db.savingsFunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CommandReceiptsTableFilterComposer get commandId {
    final $$CommandReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavingsTargetsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $SavingsTargetsTable> {
  $$SavingsTargetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetAmountCentavos => $composableBuilder(
    column: $table.targetAmountCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetLocalDate => $composableBuilder(
    column: $table.targetLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveAtUtc => $composableBuilder(
    column: $table.effectiveAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$SavingsFundsTableOrderingComposer get fundId {
    final $$SavingsFundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fundId,
      referencedTable: $db.savingsFunds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsFundsTableOrderingComposer(
            $db: $db,
            $table: $db.savingsFunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CommandReceiptsTableOrderingComposer get commandId {
    final $$CommandReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavingsTargetsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $SavingsTargetsTable> {
  $$SavingsTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get targetAmountCentavos => $composableBuilder(
    column: $table.targetAmountCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get targetLocalDate => $composableBuilder(
    column: $table.targetLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get effectiveAtUtc => $composableBuilder(
    column: $table.effectiveAtUtc,
    builder: (column) => column,
  );

  $$SavingsFundsTableAnnotationComposer get fundId {
    final $$SavingsFundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fundId,
      referencedTable: $db.savingsFunds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsFundsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsFunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CommandReceiptsTableAnnotationComposer get commandId {
    final $$CommandReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavingsTargetsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $SavingsTargetsTable,
          SavingsTarget,
          $$SavingsTargetsTableFilterComposer,
          $$SavingsTargetsTableOrderingComposer,
          $$SavingsTargetsTableAnnotationComposer,
          $$SavingsTargetsTableCreateCompanionBuilder,
          $$SavingsTargetsTableUpdateCompanionBuilder,
          (SavingsTarget, $$SavingsTargetsTableReferences),
          SavingsTarget,
          PrefetchHooks Function({bool fundId, bool commandId})
        > {
  $$SavingsTargetsTableTableManager(
    _$BadyetDatabase db,
    $SavingsTargetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavingsTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavingsTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavingsTargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fundId = const Value.absent(),
                Value<int> targetAmountCentavos = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> targetLocalDate = const Value.absent(),
                Value<String> effectiveAtUtc = const Value.absent(),
                Value<String> commandId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavingsTargetsCompanion(
                id: id,
                fundId: fundId,
                targetAmountCentavos: targetAmountCentavos,
                currency: currency,
                targetLocalDate: targetLocalDate,
                effectiveAtUtc: effectiveAtUtc,
                commandId: commandId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fundId,
                required int targetAmountCentavos,
                Value<String> currency = const Value.absent(),
                Value<String?> targetLocalDate = const Value.absent(),
                required String effectiveAtUtc,
                required String commandId,
                Value<int> rowid = const Value.absent(),
              }) => SavingsTargetsCompanion.insert(
                id: id,
                fundId: fundId,
                targetAmountCentavos: targetAmountCentavos,
                currency: currency,
                targetLocalDate: targetLocalDate,
                effectiveAtUtc: effectiveAtUtc,
                commandId: commandId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavingsTargetsTable, SavingsTarget>(table),
                  $$SavingsTargetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({fundId = false, commandId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (fundId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.fundId,
                        referencedTable: $$SavingsTargetsTableReferences
                            ._fundIdTable(db),
                        referencedColumn: $$SavingsTargetsTableReferences
                            ._fundIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (commandId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.commandId,
                        referencedTable: $$SavingsTargetsTableReferences
                            ._commandIdTable(db),
                        referencedColumn: $$SavingsTargetsTableReferences
                            ._commandIdTable(db)
                            .commandId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SavingsTargetsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $SavingsTargetsTable,
      SavingsTarget,
      $$SavingsTargetsTableFilterComposer,
      $$SavingsTargetsTableOrderingComposer,
      $$SavingsTargetsTableAnnotationComposer,
      $$SavingsTargetsTableCreateCompanionBuilder,
      $$SavingsTargetsTableUpdateCompanionBuilder,
      (SavingsTarget, $$SavingsTargetsTableReferences),
      SavingsTarget,
      PrefetchHooks Function({bool fundId, bool commandId})
    >;
typedef $$FundingMovementsTableCreateCompanionBuilder =
    FundingMovementsCompanion Function({
      required String id,
      required String movementType,
      required String fundId,
      required String accountId,
      required int signedAmountCentavos,
      Value<String> currency,
      Value<String?> groupId,
      required String effectiveLocalDate,
      required String timezone,
      required String postedAtUtc,
      required String commandId,
      Value<String?> note,
      Value<int> rowid,
    });
typedef $$FundingMovementsTableUpdateCompanionBuilder =
    FundingMovementsCompanion Function({
      Value<String> id,
      Value<String> movementType,
      Value<String> fundId,
      Value<String> accountId,
      Value<int> signedAmountCentavos,
      Value<String> currency,
      Value<String?> groupId,
      Value<String> effectiveLocalDate,
      Value<String> timezone,
      Value<String> postedAtUtc,
      Value<String> commandId,
      Value<String?> note,
      Value<int> rowid,
    });

final class $$FundingMovementsTableReferences
    extends
        BaseReferences<
          _$BadyetDatabase,
          $FundingMovementsTable,
          FundingMovement
        > {
  $$FundingMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SavingsFundsTable _fundIdTable(_$BadyetDatabase db) => db.savingsFunds
      .createAlias('funding_movements__fund_id__savings_funds__id');

  $$SavingsFundsTableProcessedTableManager get fundId {
    final $_column = $_itemColumn<String>('fund_id')!;

    final manager = $$SavingsFundsTableTableManager(
      $_db,
      $_db.savingsFunds,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fundIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FinancialAccountsTable _accountIdTable(_$BadyetDatabase db) => db
      .financialAccounts
      .createAlias('funding_movements__account_id__financial_accounts__id');

  $$FinancialAccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$FinancialAccountsTableTableManager(
      $_db,
      $_db.financialAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CommandReceiptsTable _commandIdTable(_$BadyetDatabase db) =>
      db.commandReceipts.createAlias(
        'funding_movements__command_id__command_receipts__command_id',
      );

  $$CommandReceiptsTableProcessedTableManager get commandId {
    final $_column = $_itemColumn<String>('command_id')!;

    final manager = $$CommandReceiptsTableTableManager(
      $_db,
      $_db.commandReceipts,
    ).filter((f) => f.commandId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_commandIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FundingMovementsTableFilterComposer
    extends Composer<_$BadyetDatabase, $FundingMovementsTable> {
  $$FundingMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get movementType => $composableBuilder(
    column: $table.movementType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get signedAmountCentavos => $composableBuilder(
    column: $table.signedAmountCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$SavingsFundsTableFilterComposer get fundId {
    final $$SavingsFundsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fundId,
      referencedTable: $db.savingsFunds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsFundsTableFilterComposer(
            $db: $db,
            $table: $db.savingsFunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FinancialAccountsTableFilterComposer get accountId {
    final $$FinancialAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.financialAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FinancialAccountsTableFilterComposer(
            $db: $db,
            $table: $db.financialAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CommandReceiptsTableFilterComposer get commandId {
    final $$CommandReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FundingMovementsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $FundingMovementsTable> {
  $$FundingMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get movementType => $composableBuilder(
    column: $table.movementType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get signedAmountCentavos => $composableBuilder(
    column: $table.signedAmountCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$SavingsFundsTableOrderingComposer get fundId {
    final $$SavingsFundsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fundId,
      referencedTable: $db.savingsFunds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsFundsTableOrderingComposer(
            $db: $db,
            $table: $db.savingsFunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FinancialAccountsTableOrderingComposer get accountId {
    final $$FinancialAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.financialAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FinancialAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.financialAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CommandReceiptsTableOrderingComposer get commandId {
    final $$CommandReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FundingMovementsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $FundingMovementsTable> {
  $$FundingMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get movementType => $composableBuilder(
    column: $table.movementType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get signedAmountCentavos => $composableBuilder(
    column: $table.signedAmountCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumn<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$SavingsFundsTableAnnotationComposer get fundId {
    final $$SavingsFundsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fundId,
      referencedTable: $db.savingsFunds,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavingsFundsTableAnnotationComposer(
            $db: $db,
            $table: $db.savingsFunds,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FinancialAccountsTableAnnotationComposer get accountId {
    final $$FinancialAccountsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.accountId,
          referencedTable: $db.financialAccounts,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FinancialAccountsTableAnnotationComposer(
                $db: $db,
                $table: $db.financialAccounts,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$CommandReceiptsTableAnnotationComposer get commandId {
    final $$CommandReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FundingMovementsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $FundingMovementsTable,
          FundingMovement,
          $$FundingMovementsTableFilterComposer,
          $$FundingMovementsTableOrderingComposer,
          $$FundingMovementsTableAnnotationComposer,
          $$FundingMovementsTableCreateCompanionBuilder,
          $$FundingMovementsTableUpdateCompanionBuilder,
          (FundingMovement, $$FundingMovementsTableReferences),
          FundingMovement,
          PrefetchHooks Function({bool fundId, bool accountId, bool commandId})
        > {
  $$FundingMovementsTableTableManager(
    _$BadyetDatabase db,
    $FundingMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FundingMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FundingMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FundingMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> movementType = const Value.absent(),
                Value<String> fundId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<int> signedAmountCentavos = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<String?> groupId = const Value.absent(),
                Value<String> effectiveLocalDate = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String> postedAtUtc = const Value.absent(),
                Value<String> commandId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FundingMovementsCompanion(
                id: id,
                movementType: movementType,
                fundId: fundId,
                accountId: accountId,
                signedAmountCentavos: signedAmountCentavos,
                currency: currency,
                groupId: groupId,
                effectiveLocalDate: effectiveLocalDate,
                timezone: timezone,
                postedAtUtc: postedAtUtc,
                commandId: commandId,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String movementType,
                required String fundId,
                required String accountId,
                required int signedAmountCentavos,
                Value<String> currency = const Value.absent(),
                Value<String?> groupId = const Value.absent(),
                required String effectiveLocalDate,
                required String timezone,
                required String postedAtUtc,
                required String commandId,
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FundingMovementsCompanion.insert(
                id: id,
                movementType: movementType,
                fundId: fundId,
                accountId: accountId,
                signedAmountCentavos: signedAmountCentavos,
                currency: currency,
                groupId: groupId,
                effectiveLocalDate: effectiveLocalDate,
                timezone: timezone,
                postedAtUtc: postedAtUtc,
                commandId: commandId,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FundingMovementsTable, FundingMovement>(table),
                  $$FundingMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({fundId = false, accountId = false, commandId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (fundId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.fundId,
                            referencedTable: $$FundingMovementsTableReferences
                                ._fundIdTable(db),
                            referencedColumn: $$FundingMovementsTableReferences
                                ._fundIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (accountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountId,
                            referencedTable: $$FundingMovementsTableReferences
                                ._accountIdTable(db),
                            referencedColumn: $$FundingMovementsTableReferences
                                ._accountIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (commandId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.commandId,
                            referencedTable: $$FundingMovementsTableReferences
                                ._commandIdTable(db),
                            referencedColumn: $$FundingMovementsTableReferences
                                ._commandIdTable(db)
                                .commandId,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$FundingMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $FundingMovementsTable,
      FundingMovement,
      $$FundingMovementsTableFilterComposer,
      $$FundingMovementsTableOrderingComposer,
      $$FundingMovementsTableAnnotationComposer,
      $$FundingMovementsTableCreateCompanionBuilder,
      $$FundingMovementsTableUpdateCompanionBuilder,
      (FundingMovement, $$FundingMovementsTableReferences),
      FundingMovement,
      PrefetchHooks Function({bool fundId, bool accountId, bool commandId})
    >;
typedef $$AccountEligibilityAuditsTableCreateCompanionBuilder =
    AccountEligibilityAuditsCompanion Function({
      required String id,
      required String accountId,
      required bool previousIsEligible,
      required bool newIsEligible,
      Value<String?> reason,
      required String effectiveLocalDate,
      required String timezone,
      required String postedAtUtc,
      required String commandId,
      Value<int> rowid,
    });
typedef $$AccountEligibilityAuditsTableUpdateCompanionBuilder =
    AccountEligibilityAuditsCompanion Function({
      Value<String> id,
      Value<String> accountId,
      Value<bool> previousIsEligible,
      Value<bool> newIsEligible,
      Value<String?> reason,
      Value<String> effectiveLocalDate,
      Value<String> timezone,
      Value<String> postedAtUtc,
      Value<String> commandId,
      Value<int> rowid,
    });

final class $$AccountEligibilityAuditsTableReferences
    extends
        BaseReferences<
          _$BadyetDatabase,
          $AccountEligibilityAuditsTable,
          AccountEligibilityAudit
        > {
  $$AccountEligibilityAuditsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FinancialAccountsTable _accountIdTable(_$BadyetDatabase db) =>
      db.financialAccounts.createAlias(
        'account_eligibility_audits__account_id__financial_accounts__id',
      );

  $$FinancialAccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$FinancialAccountsTableTableManager(
      $_db,
      $_db.financialAccounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CommandReceiptsTable _commandIdTable(_$BadyetDatabase db) =>
      db.commandReceipts.createAlias(
        'account_eligibility_audits__command_id__command_receipts__command_id',
      );

  $$CommandReceiptsTableProcessedTableManager get commandId {
    final $_column = $_itemColumn<String>('command_id')!;

    final manager = $$CommandReceiptsTableTableManager(
      $_db,
      $_db.commandReceipts,
    ).filter((f) => f.commandId.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_commandIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AccountEligibilityAuditsTableFilterComposer
    extends Composer<_$BadyetDatabase, $AccountEligibilityAuditsTable> {
  $$AccountEligibilityAuditsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get previousIsEligible => $composableBuilder(
    column: $table.previousIsEligible,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get newIsEligible => $composableBuilder(
    column: $table.newIsEligible,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  $$FinancialAccountsTableFilterComposer get accountId {
    final $$FinancialAccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.financialAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FinancialAccountsTableFilterComposer(
            $db: $db,
            $table: $db.financialAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CommandReceiptsTableFilterComposer get commandId {
    final $$CommandReceiptsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableFilterComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountEligibilityAuditsTableOrderingComposer
    extends Composer<_$BadyetDatabase, $AccountEligibilityAuditsTable> {
  $$AccountEligibilityAuditsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get previousIsEligible => $composableBuilder(
    column: $table.previousIsEligible,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get newIsEligible => $composableBuilder(
    column: $table.newIsEligible,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  $$FinancialAccountsTableOrderingComposer get accountId {
    final $$FinancialAccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.financialAccounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FinancialAccountsTableOrderingComposer(
            $db: $db,
            $table: $db.financialAccounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CommandReceiptsTableOrderingComposer get commandId {
    final $$CommandReceiptsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableOrderingComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountEligibilityAuditsTableAnnotationComposer
    extends Composer<_$BadyetDatabase, $AccountEligibilityAuditsTable> {
  $$AccountEligibilityAuditsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get previousIsEligible => $composableBuilder(
    column: $table.previousIsEligible,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get newIsEligible => $composableBuilder(
    column: $table.newIsEligible,
    builder: (column) => column,
  );

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<String> get effectiveLocalDate => $composableBuilder(
    column: $table.effectiveLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get postedAtUtc => $composableBuilder(
    column: $table.postedAtUtc,
    builder: (column) => column,
  );

  $$FinancialAccountsTableAnnotationComposer get accountId {
    final $$FinancialAccountsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.accountId,
          referencedTable: $db.financialAccounts,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$FinancialAccountsTableAnnotationComposer(
                $db: $db,
                $table: $db.financialAccounts,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$CommandReceiptsTableAnnotationComposer get commandId {
    final $$CommandReceiptsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commandId,
      referencedTable: $db.commandReceipts,
      getReferencedColumn: (t) => t.commandId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommandReceiptsTableAnnotationComposer(
            $db: $db,
            $table: $db.commandReceipts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountEligibilityAuditsTableTableManager
    extends
        RootTableManager<
          _$BadyetDatabase,
          $AccountEligibilityAuditsTable,
          AccountEligibilityAudit,
          $$AccountEligibilityAuditsTableFilterComposer,
          $$AccountEligibilityAuditsTableOrderingComposer,
          $$AccountEligibilityAuditsTableAnnotationComposer,
          $$AccountEligibilityAuditsTableCreateCompanionBuilder,
          $$AccountEligibilityAuditsTableUpdateCompanionBuilder,
          (AccountEligibilityAudit, $$AccountEligibilityAuditsTableReferences),
          AccountEligibilityAudit,
          PrefetchHooks Function({bool accountId, bool commandId})
        > {
  $$AccountEligibilityAuditsTableTableManager(
    _$BadyetDatabase db,
    $AccountEligibilityAuditsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountEligibilityAuditsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AccountEligibilityAuditsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AccountEligibilityAuditsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<bool> previousIsEligible = const Value.absent(),
                Value<bool> newIsEligible = const Value.absent(),
                Value<String?> reason = const Value.absent(),
                Value<String> effectiveLocalDate = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String> postedAtUtc = const Value.absent(),
                Value<String> commandId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountEligibilityAuditsCompanion(
                id: id,
                accountId: accountId,
                previousIsEligible: previousIsEligible,
                newIsEligible: newIsEligible,
                reason: reason,
                effectiveLocalDate: effectiveLocalDate,
                timezone: timezone,
                postedAtUtc: postedAtUtc,
                commandId: commandId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String accountId,
                required bool previousIsEligible,
                required bool newIsEligible,
                Value<String?> reason = const Value.absent(),
                required String effectiveLocalDate,
                required String timezone,
                required String postedAtUtc,
                required String commandId,
                Value<int> rowid = const Value.absent(),
              }) => AccountEligibilityAuditsCompanion.insert(
                id: id,
                accountId: accountId,
                previousIsEligible: previousIsEligible,
                newIsEligible: newIsEligible,
                reason: reason,
                effectiveLocalDate: effectiveLocalDate,
                timezone: timezone,
                postedAtUtc: postedAtUtc,
                commandId: commandId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AccountEligibilityAuditsTable,
                    AccountEligibilityAudit
                  >(table),
                  $$AccountEligibilityAuditsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({accountId = false, commandId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable:
                            $$AccountEligibilityAuditsTableReferences
                                ._accountIdTable(db),
                        referencedColumn:
                            $$AccountEligibilityAuditsTableReferences
                                ._accountIdTable(db)
                                .id,
                      ) as T;
                    }
                    if (commandId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.commandId,
                        referencedTable:
                            $$AccountEligibilityAuditsTableReferences
                                ._commandIdTable(db),
                        referencedColumn:
                            $$AccountEligibilityAuditsTableReferences
                                ._commandIdTable(db)
                                .commandId,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AccountEligibilityAuditsTableProcessedTableManager =
    ProcessedTableManager<
      _$BadyetDatabase,
      $AccountEligibilityAuditsTable,
      AccountEligibilityAudit,
      $$AccountEligibilityAuditsTableFilterComposer,
      $$AccountEligibilityAuditsTableOrderingComposer,
      $$AccountEligibilityAuditsTableAnnotationComposer,
      $$AccountEligibilityAuditsTableCreateCompanionBuilder,
      $$AccountEligibilityAuditsTableUpdateCompanionBuilder,
      (AccountEligibilityAudit, $$AccountEligibilityAuditsTableReferences),
      AccountEligibilityAudit,
      PrefetchHooks Function({bool accountId, bool commandId})
    >;

class $BadyetDatabaseManager {
  final _$BadyetDatabase _db;
  $BadyetDatabaseManager(this._db);
  $$LedgerRevisionsTableTableManager get ledgerRevisions =>
      $$LedgerRevisionsTableTableManager(_db, _db.ledgerRevisions);
  $$CommandReceiptsTableTableManager get commandReceipts =>
      $$CommandReceiptsTableTableManager(_db, _db.commandReceipts);
  $$FinancialAccountsTableTableManager get financialAccounts =>
      $$FinancialAccountsTableTableManager(_db, _db.financialAccounts);
  $$OpeningCheckpointsTableTableManager get openingCheckpoints =>
      $$OpeningCheckpointsTableTableManager(_db, _db.openingCheckpoints);
  $$SpendingCategoriesTableTableManager get spendingCategories =>
      $$SpendingCategoriesTableTableManager(_db, _db.spendingCategories);
  $$IncomeSourcesTableTableManager get incomeSources =>
      $$IncomeSourcesTableTableManager(_db, _db.incomeSources);
  $$LedgerEventsTableTableManager get ledgerEvents =>
      $$LedgerEventsTableTableManager(_db, _db.ledgerEvents);
  $$CashEffectsTableTableManager get cashEffects =>
      $$CashEffectsTableTableManager(_db, _db.cashEffects);
  $$LiabilitiesTableTableManager get liabilities =>
      $$LiabilitiesTableTableManager(_db, _db.liabilities);
  $$DebtEffectsTableTableManager get debtEffects =>
      $$DebtEffectsTableTableManager(_db, _db.debtEffects);
  $$ObligationTemplatesTableTableManager get obligationTemplates =>
      $$ObligationTemplatesTableTableManager(_db, _db.obligationTemplates);
  $$ObligationOccurrencesTableTableManager get obligationOccurrences =>
      $$ObligationOccurrencesTableTableManager(_db, _db.obligationOccurrences);
  $$PaymentApplicationsTableTableManager get paymentApplications =>
      $$PaymentApplicationsTableTableManager(_db, _db.paymentApplications);
  $$ReservationMovementsTableTableManager get reservationMovements =>
      $$ReservationMovementsTableTableManager(_db, _db.reservationMovements);
  $$FinancialRhythmsTableTableManager get financialRhythms =>
      $$FinancialRhythmsTableTableManager(_db, _db.financialRhythms);
  $$SavingsFundsTableTableManager get savingsFunds =>
      $$SavingsFundsTableTableManager(_db, _db.savingsFunds);
  $$SavingsTargetsTableTableManager get savingsTargets =>
      $$SavingsTargetsTableTableManager(_db, _db.savingsTargets);
  $$FundingMovementsTableTableManager get fundingMovements =>
      $$FundingMovementsTableTableManager(_db, _db.fundingMovements);
  $$AccountEligibilityAuditsTableTableManager get accountEligibilityAudits =>
      $$AccountEligibilityAuditsTableTableManager(
        _db,
        _db.accountEligibilityAudits,
      );
}
