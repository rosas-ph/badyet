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
              ({openingCheckpointsRefs = false, ledgerEventsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (openingCheckpointsRefs) db.openingCheckpoints,
                    if (ledgerEventsRefs) db.ledgerEvents,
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
              ({openingCheckpointsRefs = false, cashEffectsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (openingCheckpointsRefs) db.openingCheckpoints,
                    if (cashEffectsRefs) db.cashEffects,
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
          PrefetchHooks Function({bool ledgerEventsRefs})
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
          prefetchHooksCallback: ({ledgerEventsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (ledgerEventsRefs) db.ledgerEvents],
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
      PrefetchHooks Function({bool ledgerEventsRefs})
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
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cashEffectsRefs) db.cashEffects,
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
}
