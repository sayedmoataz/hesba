// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CyclesTable extends Cycles with TableInfo<$CyclesTable, CycleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CyclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _startingBalancePiastersMeta =
      const VerificationMeta('startingBalancePiasters');
  @override
  late final GeneratedColumn<int> startingBalancePiasters =
      GeneratedColumn<int>(
        'starting_balance_piasters',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _balanceRecordedOnMeta = const VerificationMeta(
    'balanceRecordedOn',
  );
  @override
  late final GeneratedColumn<DateTime> balanceRecordedOn =
      GeneratedColumn<DateTime>(
        'balance_recorded_on',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _nextSalaryDateMeta = const VerificationMeta(
    'nextSalaryDate',
  );
  @override
  late final GeneratedColumn<DateTime> nextSalaryDate =
      GeneratedColumn<DateTime>(
        'next_salary_date',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _emergencyBufferPiastersMeta =
      const VerificationMeta('emergencyBufferPiasters');
  @override
  late final GeneratedColumn<int> emergencyBufferPiasters =
      GeneratedColumn<int>(
        'emergency_buffer_piasters',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _savingsPotPiastersMeta =
      const VerificationMeta('savingsPotPiasters');
  @override
  late final GeneratedColumn<int> savingsPotPiasters = GeneratedColumn<int>(
    'savings_pot_piasters',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startingBalancePiasters,
    startDate,
    balanceRecordedOn,
    nextSalaryDate,
    emergencyBufferPiasters,
    savingsPotPiasters,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycles';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('starting_balance_piasters')) {
      context.handle(
        _startingBalancePiastersMeta,
        startingBalancePiasters.isAcceptableOrUnknown(
          data['starting_balance_piasters']!,
          _startingBalancePiastersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_startingBalancePiastersMeta);
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('balance_recorded_on')) {
      context.handle(
        _balanceRecordedOnMeta,
        balanceRecordedOn.isAcceptableOrUnknown(
          data['balance_recorded_on']!,
          _balanceRecordedOnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_balanceRecordedOnMeta);
    }
    if (data.containsKey('next_salary_date')) {
      context.handle(
        _nextSalaryDateMeta,
        nextSalaryDate.isAcceptableOrUnknown(
          data['next_salary_date']!,
          _nextSalaryDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_nextSalaryDateMeta);
    }
    if (data.containsKey('emergency_buffer_piasters')) {
      context.handle(
        _emergencyBufferPiastersMeta,
        emergencyBufferPiasters.isAcceptableOrUnknown(
          data['emergency_buffer_piasters']!,
          _emergencyBufferPiastersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_emergencyBufferPiastersMeta);
    }
    if (data.containsKey('savings_pot_piasters')) {
      context.handle(
        _savingsPotPiastersMeta,
        savingsPotPiasters.isAcceptableOrUnknown(
          data['savings_pot_piasters']!,
          _savingsPotPiastersMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CycleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startingBalancePiasters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}starting_balance_piasters'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      balanceRecordedOn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}balance_recorded_on'],
      )!,
      nextSalaryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_salary_date'],
      )!,
      emergencyBufferPiasters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}emergency_buffer_piasters'],
      )!,
      savingsPotPiasters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}savings_pot_piasters'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CyclesTable createAlias(String alias) {
    return $CyclesTable(attachedDatabase, alias);
  }
}

class CycleRow extends DataClass implements Insertable<CycleRow> {
  final int id;
  final int startingBalancePiasters;
  final DateTime startDate;
  final DateTime balanceRecordedOn;
  final DateTime nextSalaryDate;
  final int emergencyBufferPiasters;
  final int savingsPotPiasters;
  final DateTime createdAt;
  const CycleRow({
    required this.id,
    required this.startingBalancePiasters,
    required this.startDate,
    required this.balanceRecordedOn,
    required this.nextSalaryDate,
    required this.emergencyBufferPiasters,
    required this.savingsPotPiasters,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['starting_balance_piasters'] = Variable<int>(startingBalancePiasters);
    map['start_date'] = Variable<DateTime>(startDate);
    map['balance_recorded_on'] = Variable<DateTime>(balanceRecordedOn);
    map['next_salary_date'] = Variable<DateTime>(nextSalaryDate);
    map['emergency_buffer_piasters'] = Variable<int>(emergencyBufferPiasters);
    map['savings_pot_piasters'] = Variable<int>(savingsPotPiasters);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CyclesCompanion toCompanion(bool nullToAbsent) {
    return CyclesCompanion(
      id: Value(id),
      startingBalancePiasters: Value(startingBalancePiasters),
      startDate: Value(startDate),
      balanceRecordedOn: Value(balanceRecordedOn),
      nextSalaryDate: Value(nextSalaryDate),
      emergencyBufferPiasters: Value(emergencyBufferPiasters),
      savingsPotPiasters: Value(savingsPotPiasters),
      createdAt: Value(createdAt),
    );
  }

  factory CycleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleRow(
      id: serializer.fromJson<int>(json['id']),
      startingBalancePiasters: serializer.fromJson<int>(
        json['startingBalancePiasters'],
      ),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      balanceRecordedOn: serializer.fromJson<DateTime>(
        json['balanceRecordedOn'],
      ),
      nextSalaryDate: serializer.fromJson<DateTime>(json['nextSalaryDate']),
      emergencyBufferPiasters: serializer.fromJson<int>(
        json['emergencyBufferPiasters'],
      ),
      savingsPotPiasters: serializer.fromJson<int>(json['savingsPotPiasters']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startingBalancePiasters': serializer.toJson<int>(
        startingBalancePiasters,
      ),
      'startDate': serializer.toJson<DateTime>(startDate),
      'balanceRecordedOn': serializer.toJson<DateTime>(balanceRecordedOn),
      'nextSalaryDate': serializer.toJson<DateTime>(nextSalaryDate),
      'emergencyBufferPiasters': serializer.toJson<int>(
        emergencyBufferPiasters,
      ),
      'savingsPotPiasters': serializer.toJson<int>(savingsPotPiasters),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CycleRow copyWith({
    int? id,
    int? startingBalancePiasters,
    DateTime? startDate,
    DateTime? balanceRecordedOn,
    DateTime? nextSalaryDate,
    int? emergencyBufferPiasters,
    int? savingsPotPiasters,
    DateTime? createdAt,
  }) => CycleRow(
    id: id ?? this.id,
    startingBalancePiasters:
        startingBalancePiasters ?? this.startingBalancePiasters,
    startDate: startDate ?? this.startDate,
    balanceRecordedOn: balanceRecordedOn ?? this.balanceRecordedOn,
    nextSalaryDate: nextSalaryDate ?? this.nextSalaryDate,
    emergencyBufferPiasters:
        emergencyBufferPiasters ?? this.emergencyBufferPiasters,
    savingsPotPiasters: savingsPotPiasters ?? this.savingsPotPiasters,
    createdAt: createdAt ?? this.createdAt,
  );
  CycleRow copyWithCompanion(CyclesCompanion data) {
    return CycleRow(
      id: data.id.present ? data.id.value : this.id,
      startingBalancePiasters: data.startingBalancePiasters.present
          ? data.startingBalancePiasters.value
          : this.startingBalancePiasters,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      balanceRecordedOn: data.balanceRecordedOn.present
          ? data.balanceRecordedOn.value
          : this.balanceRecordedOn,
      nextSalaryDate: data.nextSalaryDate.present
          ? data.nextSalaryDate.value
          : this.nextSalaryDate,
      emergencyBufferPiasters: data.emergencyBufferPiasters.present
          ? data.emergencyBufferPiasters.value
          : this.emergencyBufferPiasters,
      savingsPotPiasters: data.savingsPotPiasters.present
          ? data.savingsPotPiasters.value
          : this.savingsPotPiasters,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleRow(')
          ..write('id: $id, ')
          ..write('startingBalancePiasters: $startingBalancePiasters, ')
          ..write('startDate: $startDate, ')
          ..write('balanceRecordedOn: $balanceRecordedOn, ')
          ..write('nextSalaryDate: $nextSalaryDate, ')
          ..write('emergencyBufferPiasters: $emergencyBufferPiasters, ')
          ..write('savingsPotPiasters: $savingsPotPiasters, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startingBalancePiasters,
    startDate,
    balanceRecordedOn,
    nextSalaryDate,
    emergencyBufferPiasters,
    savingsPotPiasters,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleRow &&
          other.id == this.id &&
          other.startingBalancePiasters == this.startingBalancePiasters &&
          other.startDate == this.startDate &&
          other.balanceRecordedOn == this.balanceRecordedOn &&
          other.nextSalaryDate == this.nextSalaryDate &&
          other.emergencyBufferPiasters == this.emergencyBufferPiasters &&
          other.savingsPotPiasters == this.savingsPotPiasters &&
          other.createdAt == this.createdAt);
}

class CyclesCompanion extends UpdateCompanion<CycleRow> {
  final Value<int> id;
  final Value<int> startingBalancePiasters;
  final Value<DateTime> startDate;
  final Value<DateTime> balanceRecordedOn;
  final Value<DateTime> nextSalaryDate;
  final Value<int> emergencyBufferPiasters;
  final Value<int> savingsPotPiasters;
  final Value<DateTime> createdAt;
  const CyclesCompanion({
    this.id = const Value.absent(),
    this.startingBalancePiasters = const Value.absent(),
    this.startDate = const Value.absent(),
    this.balanceRecordedOn = const Value.absent(),
    this.nextSalaryDate = const Value.absent(),
    this.emergencyBufferPiasters = const Value.absent(),
    this.savingsPotPiasters = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CyclesCompanion.insert({
    this.id = const Value.absent(),
    required int startingBalancePiasters,
    required DateTime startDate,
    required DateTime balanceRecordedOn,
    required DateTime nextSalaryDate,
    required int emergencyBufferPiasters,
    this.savingsPotPiasters = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : startingBalancePiasters = Value(startingBalancePiasters),
       startDate = Value(startDate),
       balanceRecordedOn = Value(balanceRecordedOn),
       nextSalaryDate = Value(nextSalaryDate),
       emergencyBufferPiasters = Value(emergencyBufferPiasters);
  static Insertable<CycleRow> custom({
    Expression<int>? id,
    Expression<int>? startingBalancePiasters,
    Expression<DateTime>? startDate,
    Expression<DateTime>? balanceRecordedOn,
    Expression<DateTime>? nextSalaryDate,
    Expression<int>? emergencyBufferPiasters,
    Expression<int>? savingsPotPiasters,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startingBalancePiasters != null)
        'starting_balance_piasters': startingBalancePiasters,
      if (startDate != null) 'start_date': startDate,
      if (balanceRecordedOn != null) 'balance_recorded_on': balanceRecordedOn,
      if (nextSalaryDate != null) 'next_salary_date': nextSalaryDate,
      if (emergencyBufferPiasters != null)
        'emergency_buffer_piasters': emergencyBufferPiasters,
      if (savingsPotPiasters != null)
        'savings_pot_piasters': savingsPotPiasters,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CyclesCompanion copyWith({
    Value<int>? id,
    Value<int>? startingBalancePiasters,
    Value<DateTime>? startDate,
    Value<DateTime>? balanceRecordedOn,
    Value<DateTime>? nextSalaryDate,
    Value<int>? emergencyBufferPiasters,
    Value<int>? savingsPotPiasters,
    Value<DateTime>? createdAt,
  }) {
    return CyclesCompanion(
      id: id ?? this.id,
      startingBalancePiasters:
          startingBalancePiasters ?? this.startingBalancePiasters,
      startDate: startDate ?? this.startDate,
      balanceRecordedOn: balanceRecordedOn ?? this.balanceRecordedOn,
      nextSalaryDate: nextSalaryDate ?? this.nextSalaryDate,
      emergencyBufferPiasters:
          emergencyBufferPiasters ?? this.emergencyBufferPiasters,
      savingsPotPiasters: savingsPotPiasters ?? this.savingsPotPiasters,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startingBalancePiasters.present) {
      map['starting_balance_piasters'] = Variable<int>(
        startingBalancePiasters.value,
      );
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (balanceRecordedOn.present) {
      map['balance_recorded_on'] = Variable<DateTime>(balanceRecordedOn.value);
    }
    if (nextSalaryDate.present) {
      map['next_salary_date'] = Variable<DateTime>(nextSalaryDate.value);
    }
    if (emergencyBufferPiasters.present) {
      map['emergency_buffer_piasters'] = Variable<int>(
        emergencyBufferPiasters.value,
      );
    }
    if (savingsPotPiasters.present) {
      map['savings_pot_piasters'] = Variable<int>(savingsPotPiasters.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CyclesCompanion(')
          ..write('id: $id, ')
          ..write('startingBalancePiasters: $startingBalancePiasters, ')
          ..write('startDate: $startDate, ')
          ..write('balanceRecordedOn: $balanceRecordedOn, ')
          ..write('nextSalaryDate: $nextSalaryDate, ')
          ..write('emergencyBufferPiasters: $emergencyBufferPiasters, ')
          ..write('savingsPotPiasters: $savingsPotPiasters, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $CommitmentsTable extends Commitments
    with TableInfo<$CommitmentsTable, CommitmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CommitmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cycleIdMeta = const VerificationMeta(
    'cycleId',
  );
  @override
  late final GeneratedColumn<int> cycleId = GeneratedColumn<int>(
    'cycle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cycles (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountPiastersMeta = const VerificationMeta(
    'amountPiasters',
  );
  @override
  late final GeneratedColumn<int> amountPiasters = GeneratedColumn<int>(
    'amount_piasters',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isPaidMeta = const VerificationMeta('isPaid');
  @override
  late final GeneratedColumn<bool> isPaid = GeneratedColumn<bool>(
    'is_paid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_paid" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cycleId,
    title,
    amountPiasters,
    isPaid,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'commitments';
  @override
  VerificationContext validateIntegrity(
    Insertable<CommitmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cycle_id')) {
      context.handle(
        _cycleIdMeta,
        cycleId.isAcceptableOrUnknown(data['cycle_id']!, _cycleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('amount_piasters')) {
      context.handle(
        _amountPiastersMeta,
        amountPiasters.isAcceptableOrUnknown(
          data['amount_piasters']!,
          _amountPiastersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPiastersMeta);
    }
    if (data.containsKey('is_paid')) {
      context.handle(
        _isPaidMeta,
        isPaid.isAcceptableOrUnknown(data['is_paid']!, _isPaidMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CommitmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CommitmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cycleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      amountPiasters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_piasters'],
      )!,
      isPaid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_paid'],
      )!,
    );
  }

  @override
  $CommitmentsTable createAlias(String alias) {
    return $CommitmentsTable(attachedDatabase, alias);
  }
}

class CommitmentRow extends DataClass implements Insertable<CommitmentRow> {
  final int id;
  final int cycleId;
  final String title;
  final int amountPiasters;
  final bool isPaid;
  const CommitmentRow({
    required this.id,
    required this.cycleId,
    required this.title,
    required this.amountPiasters,
    required this.isPaid,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cycle_id'] = Variable<int>(cycleId);
    map['title'] = Variable<String>(title);
    map['amount_piasters'] = Variable<int>(amountPiasters);
    map['is_paid'] = Variable<bool>(isPaid);
    return map;
  }

  CommitmentsCompanion toCompanion(bool nullToAbsent) {
    return CommitmentsCompanion(
      id: Value(id),
      cycleId: Value(cycleId),
      title: Value(title),
      amountPiasters: Value(amountPiasters),
      isPaid: Value(isPaid),
    );
  }

  factory CommitmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CommitmentRow(
      id: serializer.fromJson<int>(json['id']),
      cycleId: serializer.fromJson<int>(json['cycleId']),
      title: serializer.fromJson<String>(json['title']),
      amountPiasters: serializer.fromJson<int>(json['amountPiasters']),
      isPaid: serializer.fromJson<bool>(json['isPaid']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cycleId': serializer.toJson<int>(cycleId),
      'title': serializer.toJson<String>(title),
      'amountPiasters': serializer.toJson<int>(amountPiasters),
      'isPaid': serializer.toJson<bool>(isPaid),
    };
  }

  CommitmentRow copyWith({
    int? id,
    int? cycleId,
    String? title,
    int? amountPiasters,
    bool? isPaid,
  }) => CommitmentRow(
    id: id ?? this.id,
    cycleId: cycleId ?? this.cycleId,
    title: title ?? this.title,
    amountPiasters: amountPiasters ?? this.amountPiasters,
    isPaid: isPaid ?? this.isPaid,
  );
  CommitmentRow copyWithCompanion(CommitmentsCompanion data) {
    return CommitmentRow(
      id: data.id.present ? data.id.value : this.id,
      cycleId: data.cycleId.present ? data.cycleId.value : this.cycleId,
      title: data.title.present ? data.title.value : this.title,
      amountPiasters: data.amountPiasters.present
          ? data.amountPiasters.value
          : this.amountPiasters,
      isPaid: data.isPaid.present ? data.isPaid.value : this.isPaid,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CommitmentRow(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('title: $title, ')
          ..write('amountPiasters: $amountPiasters, ')
          ..write('isPaid: $isPaid')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cycleId, title, amountPiasters, isPaid);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CommitmentRow &&
          other.id == this.id &&
          other.cycleId == this.cycleId &&
          other.title == this.title &&
          other.amountPiasters == this.amountPiasters &&
          other.isPaid == this.isPaid);
}

class CommitmentsCompanion extends UpdateCompanion<CommitmentRow> {
  final Value<int> id;
  final Value<int> cycleId;
  final Value<String> title;
  final Value<int> amountPiasters;
  final Value<bool> isPaid;
  const CommitmentsCompanion({
    this.id = const Value.absent(),
    this.cycleId = const Value.absent(),
    this.title = const Value.absent(),
    this.amountPiasters = const Value.absent(),
    this.isPaid = const Value.absent(),
  });
  CommitmentsCompanion.insert({
    this.id = const Value.absent(),
    required int cycleId,
    required String title,
    required int amountPiasters,
    this.isPaid = const Value.absent(),
  }) : cycleId = Value(cycleId),
       title = Value(title),
       amountPiasters = Value(amountPiasters);
  static Insertable<CommitmentRow> custom({
    Expression<int>? id,
    Expression<int>? cycleId,
    Expression<String>? title,
    Expression<int>? amountPiasters,
    Expression<bool>? isPaid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cycleId != null) 'cycle_id': cycleId,
      if (title != null) 'title': title,
      if (amountPiasters != null) 'amount_piasters': amountPiasters,
      if (isPaid != null) 'is_paid': isPaid,
    });
  }

  CommitmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? cycleId,
    Value<String>? title,
    Value<int>? amountPiasters,
    Value<bool>? isPaid,
  }) {
    return CommitmentsCompanion(
      id: id ?? this.id,
      cycleId: cycleId ?? this.cycleId,
      title: title ?? this.title,
      amountPiasters: amountPiasters ?? this.amountPiasters,
      isPaid: isPaid ?? this.isPaid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cycleId.present) {
      map['cycle_id'] = Variable<int>(cycleId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amountPiasters.present) {
      map['amount_piasters'] = Variable<int>(amountPiasters.value);
    }
    if (isPaid.present) {
      map['is_paid'] = Variable<bool>(isPaid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CommitmentsCompanion(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('title: $title, ')
          ..write('amountPiasters: $amountPiasters, ')
          ..write('isPaid: $isPaid')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses
    with TableInfo<$ExpensesTable, ExpenseRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _amountPiastersMeta = const VerificationMeta(
    'amountPiasters',
  );
  @override
  late final GeneratedColumn<int> amountPiasters = GeneratedColumn<int>(
    'amount_piasters',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('amount_piasters > 0'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _spentAtMeta = const VerificationMeta(
    'spentAt',
  );
  @override
  late final GeneratedColumn<DateTime> spentAt = GeneratedColumn<DateTime>(
    'spent_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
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
  List<GeneratedColumn> get $columns => [id, amountPiasters, spentAt, note];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('amount_piasters')) {
      context.handle(
        _amountPiastersMeta,
        amountPiasters.isAcceptableOrUnknown(
          data['amount_piasters']!,
          _amountPiastersMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountPiastersMeta);
    }
    if (data.containsKey('spent_at')) {
      context.handle(
        _spentAtMeta,
        spentAt.isAcceptableOrUnknown(data['spent_at']!, _spentAtMeta),
      );
    } else if (isInserting) {
      context.missing(_spentAtMeta);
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
  ExpenseRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      amountPiasters: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_piasters'],
      )!,
      spentAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}spent_at'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class ExpenseRow extends DataClass implements Insertable<ExpenseRow> {
  final int id;
  final int amountPiasters;
  final DateTime spentAt;
  final String? note;
  const ExpenseRow({
    required this.id,
    required this.amountPiasters,
    required this.spentAt,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount_piasters'] = Variable<int>(amountPiasters);
    map['spent_at'] = Variable<DateTime>(spentAt);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      amountPiasters: Value(amountPiasters),
      spentAt: Value(spentAt),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory ExpenseRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseRow(
      id: serializer.fromJson<int>(json['id']),
      amountPiasters: serializer.fromJson<int>(json['amountPiasters']),
      spentAt: serializer.fromJson<DateTime>(json['spentAt']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amountPiasters': serializer.toJson<int>(amountPiasters),
      'spentAt': serializer.toJson<DateTime>(spentAt),
      'note': serializer.toJson<String?>(note),
    };
  }

  ExpenseRow copyWith({
    int? id,
    int? amountPiasters,
    DateTime? spentAt,
    Value<String?> note = const Value.absent(),
  }) => ExpenseRow(
    id: id ?? this.id,
    amountPiasters: amountPiasters ?? this.amountPiasters,
    spentAt: spentAt ?? this.spentAt,
    note: note.present ? note.value : this.note,
  );
  ExpenseRow copyWithCompanion(ExpensesCompanion data) {
    return ExpenseRow(
      id: data.id.present ? data.id.value : this.id,
      amountPiasters: data.amountPiasters.present
          ? data.amountPiasters.value
          : this.amountPiasters,
      spentAt: data.spentAt.present ? data.spentAt.value : this.spentAt,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseRow(')
          ..write('id: $id, ')
          ..write('amountPiasters: $amountPiasters, ')
          ..write('spentAt: $spentAt, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, amountPiasters, spentAt, note);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseRow &&
          other.id == this.id &&
          other.amountPiasters == this.amountPiasters &&
          other.spentAt == this.spentAt &&
          other.note == this.note);
}

class ExpensesCompanion extends UpdateCompanion<ExpenseRow> {
  final Value<int> id;
  final Value<int> amountPiasters;
  final Value<DateTime> spentAt;
  final Value<String?> note;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.amountPiasters = const Value.absent(),
    this.spentAt = const Value.absent(),
    this.note = const Value.absent(),
  });
  ExpensesCompanion.insert({
    this.id = const Value.absent(),
    required int amountPiasters,
    required DateTime spentAt,
    this.note = const Value.absent(),
  }) : amountPiasters = Value(amountPiasters),
       spentAt = Value(spentAt);
  static Insertable<ExpenseRow> custom({
    Expression<int>? id,
    Expression<int>? amountPiasters,
    Expression<DateTime>? spentAt,
    Expression<String>? note,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amountPiasters != null) 'amount_piasters': amountPiasters,
      if (spentAt != null) 'spent_at': spentAt,
      if (note != null) 'note': note,
    });
  }

  ExpensesCompanion copyWith({
    Value<int>? id,
    Value<int>? amountPiasters,
    Value<DateTime>? spentAt,
    Value<String?>? note,
  }) {
    return ExpensesCompanion(
      id: id ?? this.id,
      amountPiasters: amountPiasters ?? this.amountPiasters,
      spentAt: spentAt ?? this.spentAt,
      note: note ?? this.note,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amountPiasters.present) {
      map['amount_piasters'] = Variable<int>(amountPiasters.value);
    }
    if (spentAt.present) {
      map['spent_at'] = Variable<DateTime>(spentAt.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('amountPiasters: $amountPiasters, ')
          ..write('spentAt: $spentAt, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  AppSettingRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingRow(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingRow extends DataClass implements Insertable<AppSettingRow> {
  final String key;
  final String value;
  const AppSettingRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSettingRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  AppSettingRow copyWith({String? key, String? value}) =>
      AppSettingRow(key: key ?? this.key, value: value ?? this.value);
  AppSettingRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingRow &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSettingRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BudgetCyclesTable extends BudgetCycles
    with TableInfo<$BudgetCyclesTable, BudgetCycleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetCyclesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<DateTime> startDate = GeneratedColumn<DateTime>(
    'start_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _salaryDateMeta = const VerificationMeta(
    'salaryDate',
  );
  @override
  late final GeneratedColumn<DateTime> salaryDate = GeneratedColumn<DateTime>(
    'salary_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _openingBalanceMeta = const VerificationMeta(
    'openingBalance',
  );
  @override
  late final GeneratedColumn<int> openingBalance = GeneratedColumn<int>(
    'opening_balance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emergencyBufferMeta = const VerificationMeta(
    'emergencyBuffer',
  );
  @override
  late final GeneratedColumn<int> emergencyBuffer = GeneratedColumn<int>(
    'emergency_buffer',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('emergency_buffer >= 0'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startDate,
    salaryDate,
    openingBalance,
    emergencyBuffer,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_cycles';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetCycleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    } else if (isInserting) {
      context.missing(_startDateMeta);
    }
    if (data.containsKey('salary_date')) {
      context.handle(
        _salaryDateMeta,
        salaryDate.isAcceptableOrUnknown(data['salary_date']!, _salaryDateMeta),
      );
    } else if (isInserting) {
      context.missing(_salaryDateMeta);
    }
    if (data.containsKey('opening_balance')) {
      context.handle(
        _openingBalanceMeta,
        openingBalance.isAcceptableOrUnknown(
          data['opening_balance']!,
          _openingBalanceMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_openingBalanceMeta);
    }
    if (data.containsKey('emergency_buffer')) {
      context.handle(
        _emergencyBufferMeta,
        emergencyBuffer.isAcceptableOrUnknown(
          data['emergency_buffer']!,
          _emergencyBufferMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_emergencyBufferMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BudgetCycleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetCycleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_date'],
      )!,
      salaryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}salary_date'],
      )!,
      openingBalance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opening_balance'],
      )!,
      emergencyBuffer: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}emergency_buffer'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BudgetCyclesTable createAlias(String alias) {
    return $BudgetCyclesTable(attachedDatabase, alias);
  }
}

class BudgetCycleRow extends DataClass implements Insertable<BudgetCycleRow> {
  final int id;

  /// First day of the cycle, date only (UTC midnight).
  final DateTime startDate;

  /// Salary date entered at setup, date only. Later changes are events.
  final DateTime salaryDate;
  final int openingBalance;
  final int emergencyBuffer;
  final DateTime createdAt;
  const BudgetCycleRow({
    required this.id,
    required this.startDate,
    required this.salaryDate,
    required this.openingBalance,
    required this.emergencyBuffer,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['start_date'] = Variable<DateTime>(startDate);
    map['salary_date'] = Variable<DateTime>(salaryDate);
    map['opening_balance'] = Variable<int>(openingBalance);
    map['emergency_buffer'] = Variable<int>(emergencyBuffer);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BudgetCyclesCompanion toCompanion(bool nullToAbsent) {
    return BudgetCyclesCompanion(
      id: Value(id),
      startDate: Value(startDate),
      salaryDate: Value(salaryDate),
      openingBalance: Value(openingBalance),
      emergencyBuffer: Value(emergencyBuffer),
      createdAt: Value(createdAt),
    );
  }

  factory BudgetCycleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetCycleRow(
      id: serializer.fromJson<int>(json['id']),
      startDate: serializer.fromJson<DateTime>(json['startDate']),
      salaryDate: serializer.fromJson<DateTime>(json['salaryDate']),
      openingBalance: serializer.fromJson<int>(json['openingBalance']),
      emergencyBuffer: serializer.fromJson<int>(json['emergencyBuffer']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startDate': serializer.toJson<DateTime>(startDate),
      'salaryDate': serializer.toJson<DateTime>(salaryDate),
      'openingBalance': serializer.toJson<int>(openingBalance),
      'emergencyBuffer': serializer.toJson<int>(emergencyBuffer),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BudgetCycleRow copyWith({
    int? id,
    DateTime? startDate,
    DateTime? salaryDate,
    int? openingBalance,
    int? emergencyBuffer,
    DateTime? createdAt,
  }) => BudgetCycleRow(
    id: id ?? this.id,
    startDate: startDate ?? this.startDate,
    salaryDate: salaryDate ?? this.salaryDate,
    openingBalance: openingBalance ?? this.openingBalance,
    emergencyBuffer: emergencyBuffer ?? this.emergencyBuffer,
    createdAt: createdAt ?? this.createdAt,
  );
  BudgetCycleRow copyWithCompanion(BudgetCyclesCompanion data) {
    return BudgetCycleRow(
      id: data.id.present ? data.id.value : this.id,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      salaryDate: data.salaryDate.present
          ? data.salaryDate.value
          : this.salaryDate,
      openingBalance: data.openingBalance.present
          ? data.openingBalance.value
          : this.openingBalance,
      emergencyBuffer: data.emergencyBuffer.present
          ? data.emergencyBuffer.value
          : this.emergencyBuffer,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetCycleRow(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('salaryDate: $salaryDate, ')
          ..write('openingBalance: $openingBalance, ')
          ..write('emergencyBuffer: $emergencyBuffer, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startDate,
    salaryDate,
    openingBalance,
    emergencyBuffer,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetCycleRow &&
          other.id == this.id &&
          other.startDate == this.startDate &&
          other.salaryDate == this.salaryDate &&
          other.openingBalance == this.openingBalance &&
          other.emergencyBuffer == this.emergencyBuffer &&
          other.createdAt == this.createdAt);
}

class BudgetCyclesCompanion extends UpdateCompanion<BudgetCycleRow> {
  final Value<int> id;
  final Value<DateTime> startDate;
  final Value<DateTime> salaryDate;
  final Value<int> openingBalance;
  final Value<int> emergencyBuffer;
  final Value<DateTime> createdAt;
  const BudgetCyclesCompanion({
    this.id = const Value.absent(),
    this.startDate = const Value.absent(),
    this.salaryDate = const Value.absent(),
    this.openingBalance = const Value.absent(),
    this.emergencyBuffer = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BudgetCyclesCompanion.insert({
    this.id = const Value.absent(),
    required DateTime startDate,
    required DateTime salaryDate,
    required int openingBalance,
    required int emergencyBuffer,
    this.createdAt = const Value.absent(),
  }) : startDate = Value(startDate),
       salaryDate = Value(salaryDate),
       openingBalance = Value(openingBalance),
       emergencyBuffer = Value(emergencyBuffer);
  static Insertable<BudgetCycleRow> custom({
    Expression<int>? id,
    Expression<DateTime>? startDate,
    Expression<DateTime>? salaryDate,
    Expression<int>? openingBalance,
    Expression<int>? emergencyBuffer,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startDate != null) 'start_date': startDate,
      if (salaryDate != null) 'salary_date': salaryDate,
      if (openingBalance != null) 'opening_balance': openingBalance,
      if (emergencyBuffer != null) 'emergency_buffer': emergencyBuffer,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BudgetCyclesCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? startDate,
    Value<DateTime>? salaryDate,
    Value<int>? openingBalance,
    Value<int>? emergencyBuffer,
    Value<DateTime>? createdAt,
  }) {
    return BudgetCyclesCompanion(
      id: id ?? this.id,
      startDate: startDate ?? this.startDate,
      salaryDate: salaryDate ?? this.salaryDate,
      openingBalance: openingBalance ?? this.openingBalance,
      emergencyBuffer: emergencyBuffer ?? this.emergencyBuffer,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<DateTime>(startDate.value);
    }
    if (salaryDate.present) {
      map['salary_date'] = Variable<DateTime>(salaryDate.value);
    }
    if (openingBalance.present) {
      map['opening_balance'] = Variable<int>(openingBalance.value);
    }
    if (emergencyBuffer.present) {
      map['emergency_buffer'] = Variable<int>(emergencyBuffer.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetCyclesCompanion(')
          ..write('id: $id, ')
          ..write('startDate: $startDate, ')
          ..write('salaryDate: $salaryDate, ')
          ..write('openingBalance: $openingBalance, ')
          ..write('emergencyBuffer: $emergencyBuffer, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BudgetCommitmentsTable extends BudgetCommitments
    with TableInfo<$BudgetCommitmentsTable, BudgetCommitmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetCommitmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cycleIdMeta = const VerificationMeta(
    'cycleId',
  );
  @override
  late final GeneratedColumn<int> cycleId = GeneratedColumn<int>(
    'cycle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES budget_cycles (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('amount >= 0'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromStartMeta = const VerificationMeta(
    'fromStart',
  );
  @override
  late final GeneratedColumn<bool> fromStart = GeneratedColumn<bool>(
    'from_start',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("from_start" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _carriedFromIdMeta = const VerificationMeta(
    'carriedFromId',
  );
  @override
  late final GeneratedColumn<int> carriedFromId = GeneratedColumn<int>(
    'carried_from_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES budget_commitments (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cycleId,
    title,
    amount,
    fromStart,
    carriedFromId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_commitments';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetCommitmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cycle_id')) {
      context.handle(
        _cycleIdMeta,
        cycleId.isAcceptableOrUnknown(data['cycle_id']!, _cycleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('from_start')) {
      context.handle(
        _fromStartMeta,
        fromStart.isAcceptableOrUnknown(data['from_start']!, _fromStartMeta),
      );
    }
    if (data.containsKey('carried_from_id')) {
      context.handle(
        _carriedFromIdMeta,
        carriedFromId.isAcceptableOrUnknown(
          data['carried_from_id']!,
          _carriedFromIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BudgetCommitmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetCommitmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cycleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      fromStart: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}from_start'],
      )!,
      carriedFromId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}carried_from_id'],
      ),
    );
  }

  @override
  $BudgetCommitmentsTable createAlias(String alias) {
    return $BudgetCommitmentsTable(attachedDatabase, alias);
  }
}

class BudgetCommitmentRow extends DataClass
    implements Insertable<BudgetCommitmentRow> {
  final int id;
  final int cycleId;
  final String title;
  final int amount;

  /// True when reserved from the cycle's first day. False when added later
  /// with a [BudgetEventKind.commitmentAdded] event.
  final bool fromStart;

  /// The previous cycle's commitment this one was carried over from.
  final int? carriedFromId;
  const BudgetCommitmentRow({
    required this.id,
    required this.cycleId,
    required this.title,
    required this.amount,
    required this.fromStart,
    this.carriedFromId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cycle_id'] = Variable<int>(cycleId);
    map['title'] = Variable<String>(title);
    map['amount'] = Variable<int>(amount);
    map['from_start'] = Variable<bool>(fromStart);
    if (!nullToAbsent || carriedFromId != null) {
      map['carried_from_id'] = Variable<int>(carriedFromId);
    }
    return map;
  }

  BudgetCommitmentsCompanion toCompanion(bool nullToAbsent) {
    return BudgetCommitmentsCompanion(
      id: Value(id),
      cycleId: Value(cycleId),
      title: Value(title),
      amount: Value(amount),
      fromStart: Value(fromStart),
      carriedFromId: carriedFromId == null && nullToAbsent
          ? const Value.absent()
          : Value(carriedFromId),
    );
  }

  factory BudgetCommitmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetCommitmentRow(
      id: serializer.fromJson<int>(json['id']),
      cycleId: serializer.fromJson<int>(json['cycleId']),
      title: serializer.fromJson<String>(json['title']),
      amount: serializer.fromJson<int>(json['amount']),
      fromStart: serializer.fromJson<bool>(json['fromStart']),
      carriedFromId: serializer.fromJson<int?>(json['carriedFromId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cycleId': serializer.toJson<int>(cycleId),
      'title': serializer.toJson<String>(title),
      'amount': serializer.toJson<int>(amount),
      'fromStart': serializer.toJson<bool>(fromStart),
      'carriedFromId': serializer.toJson<int?>(carriedFromId),
    };
  }

  BudgetCommitmentRow copyWith({
    int? id,
    int? cycleId,
    String? title,
    int? amount,
    bool? fromStart,
    Value<int?> carriedFromId = const Value.absent(),
  }) => BudgetCommitmentRow(
    id: id ?? this.id,
    cycleId: cycleId ?? this.cycleId,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    fromStart: fromStart ?? this.fromStart,
    carriedFromId: carriedFromId.present
        ? carriedFromId.value
        : this.carriedFromId,
  );
  BudgetCommitmentRow copyWithCompanion(BudgetCommitmentsCompanion data) {
    return BudgetCommitmentRow(
      id: data.id.present ? data.id.value : this.id,
      cycleId: data.cycleId.present ? data.cycleId.value : this.cycleId,
      title: data.title.present ? data.title.value : this.title,
      amount: data.amount.present ? data.amount.value : this.amount,
      fromStart: data.fromStart.present ? data.fromStart.value : this.fromStart,
      carriedFromId: data.carriedFromId.present
          ? data.carriedFromId.value
          : this.carriedFromId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetCommitmentRow(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('fromStart: $fromStart, ')
          ..write('carriedFromId: $carriedFromId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, cycleId, title, amount, fromStart, carriedFromId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetCommitmentRow &&
          other.id == this.id &&
          other.cycleId == this.cycleId &&
          other.title == this.title &&
          other.amount == this.amount &&
          other.fromStart == this.fromStart &&
          other.carriedFromId == this.carriedFromId);
}

class BudgetCommitmentsCompanion extends UpdateCompanion<BudgetCommitmentRow> {
  final Value<int> id;
  final Value<int> cycleId;
  final Value<String> title;
  final Value<int> amount;
  final Value<bool> fromStart;
  final Value<int?> carriedFromId;
  const BudgetCommitmentsCompanion({
    this.id = const Value.absent(),
    this.cycleId = const Value.absent(),
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.fromStart = const Value.absent(),
    this.carriedFromId = const Value.absent(),
  });
  BudgetCommitmentsCompanion.insert({
    this.id = const Value.absent(),
    required int cycleId,
    required String title,
    required int amount,
    this.fromStart = const Value.absent(),
    this.carriedFromId = const Value.absent(),
  }) : cycleId = Value(cycleId),
       title = Value(title),
       amount = Value(amount);
  static Insertable<BudgetCommitmentRow> custom({
    Expression<int>? id,
    Expression<int>? cycleId,
    Expression<String>? title,
    Expression<int>? amount,
    Expression<bool>? fromStart,
    Expression<int>? carriedFromId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cycleId != null) 'cycle_id': cycleId,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (fromStart != null) 'from_start': fromStart,
      if (carriedFromId != null) 'carried_from_id': carriedFromId,
    });
  }

  BudgetCommitmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? cycleId,
    Value<String>? title,
    Value<int>? amount,
    Value<bool>? fromStart,
    Value<int?>? carriedFromId,
  }) {
    return BudgetCommitmentsCompanion(
      id: id ?? this.id,
      cycleId: cycleId ?? this.cycleId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      fromStart: fromStart ?? this.fromStart,
      carriedFromId: carriedFromId ?? this.carriedFromId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cycleId.present) {
      map['cycle_id'] = Variable<int>(cycleId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (fromStart.present) {
      map['from_start'] = Variable<bool>(fromStart.value);
    }
    if (carriedFromId.present) {
      map['carried_from_id'] = Variable<int>(carriedFromId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetCommitmentsCompanion(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('fromStart: $fromStart, ')
          ..write('carriedFromId: $carriedFromId')
          ..write(')'))
        .toString();
  }
}

class $BudgetEventsTable extends BudgetEvents
    with TableInfo<$BudgetEventsTable, BudgetEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BudgetEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _cycleIdMeta = const VerificationMeta(
    'cycleId',
  );
  @override
  late final GeneratedColumn<int> cycleId = GeneratedColumn<int>(
    'cycle_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES budget_cycles (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<BudgetEventKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<BudgetEventKind>($BudgetEventsTable.$converterkind);
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<DateTime> at = GeneratedColumn<DateTime>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _commitmentIdMeta = const VerificationMeta(
    'commitmentId',
  );
  @override
  late final GeneratedColumn<int> commitmentId = GeneratedColumn<int>(
    'commitment_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES budget_commitments (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<StoredIncomeMode?, String>
  incomeMode = GeneratedColumn<String>(
    'income_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<StoredIncomeMode?>($BudgetEventsTable.$converterincomeModen);
  static const VerificationMeta _newSalaryDateMeta = const VerificationMeta(
    'newSalaryDate',
  );
  @override
  late final GeneratedColumn<DateTime> newSalaryDate =
      GeneratedColumn<DateTime>(
        'new_salary_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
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
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cycleId,
    kind,
    at,
    amount,
    commitmentId,
    incomeMode,
    newSalaryDate,
    note,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'budget_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<BudgetEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('cycle_id')) {
      context.handle(
        _cycleIdMeta,
        cycleId.isAcceptableOrUnknown(data['cycle_id']!, _cycleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('commitment_id')) {
      context.handle(
        _commitmentIdMeta,
        commitmentId.isAcceptableOrUnknown(
          data['commitment_id']!,
          _commitmentIdMeta,
        ),
      );
    }
    if (data.containsKey('new_salary_date')) {
      context.handle(
        _newSalaryDateMeta,
        newSalaryDate.isAcceptableOrUnknown(
          data['new_salary_date']!,
          _newSalaryDateMeta,
        ),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BudgetEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BudgetEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cycleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_id'],
      )!,
      kind: $BudgetEventsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}at'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      commitmentId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}commitment_id'],
      ),
      incomeMode: $BudgetEventsTable.$converterincomeModen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}income_mode'],
        ),
      ),
      newSalaryDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}new_salary_date'],
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BudgetEventsTable createAlias(String alias) {
    return $BudgetEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<BudgetEventKind, String, String> $converterkind =
      const EnumNameConverter<BudgetEventKind>(BudgetEventKind.values);
  static JsonTypeConverter2<StoredIncomeMode, String, String>
  $converterincomeMode = const EnumNameConverter<StoredIncomeMode>(
    StoredIncomeMode.values,
  );
  static JsonTypeConverter2<StoredIncomeMode?, String?, String?>
  $converterincomeModen = JsonTypeConverter2.asNullable($converterincomeMode);
}

class BudgetEventRow extends DataClass implements Insertable<BudgetEventRow> {
  final int id;
  final int cycleId;
  final BudgetEventKind kind;
  final DateTime at;

  /// Expense amount, paid amount, income amount, or the actual balance for a
  /// correction. Null for the other kinds.
  final int? amount;
  final int? commitmentId;
  final StoredIncomeMode? incomeMode;
  final DateTime? newSalaryDate;
  final String? note;
  final DateTime createdAt;
  const BudgetEventRow({
    required this.id,
    required this.cycleId,
    required this.kind,
    required this.at,
    this.amount,
    this.commitmentId,
    this.incomeMode,
    this.newSalaryDate,
    this.note,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['cycle_id'] = Variable<int>(cycleId);
    {
      map['kind'] = Variable<String>(
        $BudgetEventsTable.$converterkind.toSql(kind),
      );
    }
    map['at'] = Variable<DateTime>(at);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    if (!nullToAbsent || commitmentId != null) {
      map['commitment_id'] = Variable<int>(commitmentId);
    }
    if (!nullToAbsent || incomeMode != null) {
      map['income_mode'] = Variable<String>(
        $BudgetEventsTable.$converterincomeModen.toSql(incomeMode),
      );
    }
    if (!nullToAbsent || newSalaryDate != null) {
      map['new_salary_date'] = Variable<DateTime>(newSalaryDate);
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BudgetEventsCompanion toCompanion(bool nullToAbsent) {
    return BudgetEventsCompanion(
      id: Value(id),
      cycleId: Value(cycleId),
      kind: Value(kind),
      at: Value(at),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      commitmentId: commitmentId == null && nullToAbsent
          ? const Value.absent()
          : Value(commitmentId),
      incomeMode: incomeMode == null && nullToAbsent
          ? const Value.absent()
          : Value(incomeMode),
      newSalaryDate: newSalaryDate == null && nullToAbsent
          ? const Value.absent()
          : Value(newSalaryDate),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      createdAt: Value(createdAt),
    );
  }

  factory BudgetEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BudgetEventRow(
      id: serializer.fromJson<int>(json['id']),
      cycleId: serializer.fromJson<int>(json['cycleId']),
      kind: $BudgetEventsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      at: serializer.fromJson<DateTime>(json['at']),
      amount: serializer.fromJson<int?>(json['amount']),
      commitmentId: serializer.fromJson<int?>(json['commitmentId']),
      incomeMode: $BudgetEventsTable.$converterincomeModen.fromJson(
        serializer.fromJson<String?>(json['incomeMode']),
      ),
      newSalaryDate: serializer.fromJson<DateTime?>(json['newSalaryDate']),
      note: serializer.fromJson<String?>(json['note']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cycleId': serializer.toJson<int>(cycleId),
      'kind': serializer.toJson<String>(
        $BudgetEventsTable.$converterkind.toJson(kind),
      ),
      'at': serializer.toJson<DateTime>(at),
      'amount': serializer.toJson<int?>(amount),
      'commitmentId': serializer.toJson<int?>(commitmentId),
      'incomeMode': serializer.toJson<String?>(
        $BudgetEventsTable.$converterincomeModen.toJson(incomeMode),
      ),
      'newSalaryDate': serializer.toJson<DateTime?>(newSalaryDate),
      'note': serializer.toJson<String?>(note),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BudgetEventRow copyWith({
    int? id,
    int? cycleId,
    BudgetEventKind? kind,
    DateTime? at,
    Value<int?> amount = const Value.absent(),
    Value<int?> commitmentId = const Value.absent(),
    Value<StoredIncomeMode?> incomeMode = const Value.absent(),
    Value<DateTime?> newSalaryDate = const Value.absent(),
    Value<String?> note = const Value.absent(),
    DateTime? createdAt,
  }) => BudgetEventRow(
    id: id ?? this.id,
    cycleId: cycleId ?? this.cycleId,
    kind: kind ?? this.kind,
    at: at ?? this.at,
    amount: amount.present ? amount.value : this.amount,
    commitmentId: commitmentId.present ? commitmentId.value : this.commitmentId,
    incomeMode: incomeMode.present ? incomeMode.value : this.incomeMode,
    newSalaryDate: newSalaryDate.present
        ? newSalaryDate.value
        : this.newSalaryDate,
    note: note.present ? note.value : this.note,
    createdAt: createdAt ?? this.createdAt,
  );
  BudgetEventRow copyWithCompanion(BudgetEventsCompanion data) {
    return BudgetEventRow(
      id: data.id.present ? data.id.value : this.id,
      cycleId: data.cycleId.present ? data.cycleId.value : this.cycleId,
      kind: data.kind.present ? data.kind.value : this.kind,
      at: data.at.present ? data.at.value : this.at,
      amount: data.amount.present ? data.amount.value : this.amount,
      commitmentId: data.commitmentId.present
          ? data.commitmentId.value
          : this.commitmentId,
      incomeMode: data.incomeMode.present
          ? data.incomeMode.value
          : this.incomeMode,
      newSalaryDate: data.newSalaryDate.present
          ? data.newSalaryDate.value
          : this.newSalaryDate,
      note: data.note.present ? data.note.value : this.note,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BudgetEventRow(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('kind: $kind, ')
          ..write('at: $at, ')
          ..write('amount: $amount, ')
          ..write('commitmentId: $commitmentId, ')
          ..write('incomeMode: $incomeMode, ')
          ..write('newSalaryDate: $newSalaryDate, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cycleId,
    kind,
    at,
    amount,
    commitmentId,
    incomeMode,
    newSalaryDate,
    note,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetEventRow &&
          other.id == this.id &&
          other.cycleId == this.cycleId &&
          other.kind == this.kind &&
          other.at == this.at &&
          other.amount == this.amount &&
          other.commitmentId == this.commitmentId &&
          other.incomeMode == this.incomeMode &&
          other.newSalaryDate == this.newSalaryDate &&
          other.note == this.note &&
          other.createdAt == this.createdAt);
}

class BudgetEventsCompanion extends UpdateCompanion<BudgetEventRow> {
  final Value<int> id;
  final Value<int> cycleId;
  final Value<BudgetEventKind> kind;
  final Value<DateTime> at;
  final Value<int?> amount;
  final Value<int?> commitmentId;
  final Value<StoredIncomeMode?> incomeMode;
  final Value<DateTime?> newSalaryDate;
  final Value<String?> note;
  final Value<DateTime> createdAt;
  const BudgetEventsCompanion({
    this.id = const Value.absent(),
    this.cycleId = const Value.absent(),
    this.kind = const Value.absent(),
    this.at = const Value.absent(),
    this.amount = const Value.absent(),
    this.commitmentId = const Value.absent(),
    this.incomeMode = const Value.absent(),
    this.newSalaryDate = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BudgetEventsCompanion.insert({
    this.id = const Value.absent(),
    required int cycleId,
    required BudgetEventKind kind,
    required DateTime at,
    this.amount = const Value.absent(),
    this.commitmentId = const Value.absent(),
    this.incomeMode = const Value.absent(),
    this.newSalaryDate = const Value.absent(),
    this.note = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : cycleId = Value(cycleId),
       kind = Value(kind),
       at = Value(at);
  static Insertable<BudgetEventRow> custom({
    Expression<int>? id,
    Expression<int>? cycleId,
    Expression<String>? kind,
    Expression<DateTime>? at,
    Expression<int>? amount,
    Expression<int>? commitmentId,
    Expression<String>? incomeMode,
    Expression<DateTime>? newSalaryDate,
    Expression<String>? note,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cycleId != null) 'cycle_id': cycleId,
      if (kind != null) 'kind': kind,
      if (at != null) 'at': at,
      if (amount != null) 'amount': amount,
      if (commitmentId != null) 'commitment_id': commitmentId,
      if (incomeMode != null) 'income_mode': incomeMode,
      if (newSalaryDate != null) 'new_salary_date': newSalaryDate,
      if (note != null) 'note': note,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BudgetEventsCompanion copyWith({
    Value<int>? id,
    Value<int>? cycleId,
    Value<BudgetEventKind>? kind,
    Value<DateTime>? at,
    Value<int?>? amount,
    Value<int?>? commitmentId,
    Value<StoredIncomeMode?>? incomeMode,
    Value<DateTime?>? newSalaryDate,
    Value<String?>? note,
    Value<DateTime>? createdAt,
  }) {
    return BudgetEventsCompanion(
      id: id ?? this.id,
      cycleId: cycleId ?? this.cycleId,
      kind: kind ?? this.kind,
      at: at ?? this.at,
      amount: amount ?? this.amount,
      commitmentId: commitmentId ?? this.commitmentId,
      incomeMode: incomeMode ?? this.incomeMode,
      newSalaryDate: newSalaryDate ?? this.newSalaryDate,
      note: note ?? this.note,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cycleId.present) {
      map['cycle_id'] = Variable<int>(cycleId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $BudgetEventsTable.$converterkind.toSql(kind.value),
      );
    }
    if (at.present) {
      map['at'] = Variable<DateTime>(at.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (commitmentId.present) {
      map['commitment_id'] = Variable<int>(commitmentId.value);
    }
    if (incomeMode.present) {
      map['income_mode'] = Variable<String>(
        $BudgetEventsTable.$converterincomeModen.toSql(incomeMode.value),
      );
    }
    if (newSalaryDate.present) {
      map['new_salary_date'] = Variable<DateTime>(newSalaryDate.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BudgetEventsCompanion(')
          ..write('id: $id, ')
          ..write('cycleId: $cycleId, ')
          ..write('kind: $kind, ')
          ..write('at: $at, ')
          ..write('amount: $amount, ')
          ..write('commitmentId: $commitmentId, ')
          ..write('incomeMode: $incomeMode, ')
          ..write('newSalaryDate: $newSalaryDate, ')
          ..write('note: $note, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CyclesTable cycles = $CyclesTable(this);
  late final $CommitmentsTable commitments = $CommitmentsTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $BudgetCyclesTable budgetCycles = $BudgetCyclesTable(this);
  late final $BudgetCommitmentsTable budgetCommitments =
      $BudgetCommitmentsTable(this);
  late final $BudgetEventsTable budgetEvents = $BudgetEventsTable(this);
  late final Index budgetEventsByCycle = Index(
    'budget_events_by_cycle',
    'CREATE INDEX budget_events_by_cycle ON budget_events (cycle_id, at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cycles,
    commitments,
    expenses,
    appSettings,
    budgetCycles,
    budgetCommitments,
    budgetEvents,
    budgetEventsByCycle,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cycles',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('commitments', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$CyclesTableCreateCompanionBuilder = CyclesCompanion Function({
  Value<int> id,
  required int startingBalancePiasters,
  required DateTime startDate,
  required DateTime balanceRecordedOn,
  required DateTime nextSalaryDate,
  required int emergencyBufferPiasters,
  Value<int> savingsPotPiasters,
  Value<DateTime> createdAt,
});
typedef $$CyclesTableUpdateCompanionBuilder = CyclesCompanion Function({
  Value<int> id,
  Value<int> startingBalancePiasters,
  Value<DateTime> startDate,
  Value<DateTime> balanceRecordedOn,
  Value<DateTime> nextSalaryDate,
  Value<int> emergencyBufferPiasters,
  Value<int> savingsPotPiasters,
  Value<DateTime> createdAt,
});

final class $$CyclesTableReferences
    extends BaseReferences<_$AppDatabase, $CyclesTable, CycleRow> {
  $$CyclesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CommitmentsTable, List<CommitmentRow>>
  _commitmentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.commitments,
    aliasName: 'cycles__id__commitments__cycle_id',
  );

  $$CommitmentsTableProcessedTableManager get commitmentsRefs {
    final manager = $$CommitmentsTableTableManager(
      $_db,
      $_db.commitments,
    ).filter((f) => f.cycleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_commitmentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CyclesTableFilterComposer
    extends Composer<_$AppDatabase, $CyclesTable> {
  $$CyclesTableFilterComposer({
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

  ColumnFilters<int> get startingBalancePiasters => $composableBuilder(
    column: $table.startingBalancePiasters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get balanceRecordedOn => $composableBuilder(
    column: $table.balanceRecordedOn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextSalaryDate => $composableBuilder(
    column: $table.nextSalaryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get emergencyBufferPiasters => $composableBuilder(
    column: $table.emergencyBufferPiasters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get savingsPotPiasters => $composableBuilder(
    column: $table.savingsPotPiasters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> commitmentsRefs(
    Expression<bool> Function($$CommitmentsTableFilterComposer f) f,
  ) {
    final $$CommitmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.commitments,
      getReferencedColumn: (t) => t.cycleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommitmentsTableFilterComposer(
            $db: $db,
            $table: $db.commitments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CyclesTableOrderingComposer
    extends Composer<_$AppDatabase, $CyclesTable> {
  $$CyclesTableOrderingComposer({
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

  ColumnOrderings<int> get startingBalancePiasters => $composableBuilder(
    column: $table.startingBalancePiasters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get balanceRecordedOn => $composableBuilder(
    column: $table.balanceRecordedOn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextSalaryDate => $composableBuilder(
    column: $table.nextSalaryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get emergencyBufferPiasters => $composableBuilder(
    column: $table.emergencyBufferPiasters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get savingsPotPiasters => $composableBuilder(
    column: $table.savingsPotPiasters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CyclesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CyclesTable> {
  $$CyclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get startingBalancePiasters => $composableBuilder(
    column: $table.startingBalancePiasters,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get balanceRecordedOn => $composableBuilder(
    column: $table.balanceRecordedOn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextSalaryDate => $composableBuilder(
    column: $table.nextSalaryDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get emergencyBufferPiasters => $composableBuilder(
    column: $table.emergencyBufferPiasters,
    builder: (column) => column,
  );

  GeneratedColumn<int> get savingsPotPiasters => $composableBuilder(
    column: $table.savingsPotPiasters,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> commitmentsRefs<T extends Object>(
    Expression<T> Function($$CommitmentsTableAnnotationComposer a) f,
  ) {
    final $$CommitmentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.commitments,
      getReferencedColumn: (t) => t.cycleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CommitmentsTableAnnotationComposer(
            $db: $db,
            $table: $db.commitments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CyclesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CyclesTable,
          CycleRow,
          $$CyclesTableFilterComposer,
          $$CyclesTableOrderingComposer,
          $$CyclesTableAnnotationComposer,
          $$CyclesTableCreateCompanionBuilder,
          $$CyclesTableUpdateCompanionBuilder,
          (CycleRow, $$CyclesTableReferences),
          CycleRow,
          PrefetchHooks Function({bool commitmentsRefs})
        > {
  $$CyclesTableTableManager(_$AppDatabase db, $CyclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CyclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CyclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CyclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> startingBalancePiasters = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> balanceRecordedOn = const Value.absent(),
                Value<DateTime> nextSalaryDate = const Value.absent(),
                Value<int> emergencyBufferPiasters = const Value.absent(),
                Value<int> savingsPotPiasters = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CyclesCompanion(
                id: id,
                startingBalancePiasters: startingBalancePiasters,
                startDate: startDate,
                balanceRecordedOn: balanceRecordedOn,
                nextSalaryDate: nextSalaryDate,
                emergencyBufferPiasters: emergencyBufferPiasters,
                savingsPotPiasters: savingsPotPiasters,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int startingBalancePiasters,
                required DateTime startDate,
                required DateTime balanceRecordedOn,
                required DateTime nextSalaryDate,
                required int emergencyBufferPiasters,
                Value<int> savingsPotPiasters = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CyclesCompanion.insert(
                id: id,
                startingBalancePiasters: startingBalancePiasters,
                startDate: startDate,
                balanceRecordedOn: balanceRecordedOn,
                nextSalaryDate: nextSalaryDate,
                emergencyBufferPiasters: emergencyBufferPiasters,
                savingsPotPiasters: savingsPotPiasters,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CyclesTable, CycleRow>(table),
                  $$CyclesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({commitmentsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (commitmentsRefs) db.commitments],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (commitmentsRefs)
                    await $_getPrefetchedDataByColumns<
                      CycleRow,
                      $CyclesTable,
                      CommitmentRow,
                      $CommitmentsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CyclesTableReferences
                          ._commitmentsRefsTable(db),
                      managerFromTypedResult: (p0) => $$CyclesTableReferences(
                        db,
                        table,
                        p0,
                      ).commitmentsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'cycle_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CyclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CyclesTable,
      CycleRow,
      $$CyclesTableFilterComposer,
      $$CyclesTableOrderingComposer,
      $$CyclesTableAnnotationComposer,
      $$CyclesTableCreateCompanionBuilder,
      $$CyclesTableUpdateCompanionBuilder,
      (CycleRow, $$CyclesTableReferences),
      CycleRow,
      PrefetchHooks Function({bool commitmentsRefs})
    >;
typedef $$CommitmentsTableCreateCompanionBuilder =
    CommitmentsCompanion Function({
      Value<int> id,
      required int cycleId,
      required String title,
      required int amountPiasters,
      Value<bool> isPaid,
    });
typedef $$CommitmentsTableUpdateCompanionBuilder =
    CommitmentsCompanion Function({
      Value<int> id,
      Value<int> cycleId,
      Value<String> title,
      Value<int> amountPiasters,
      Value<bool> isPaid,
    });

final class $$CommitmentsTableReferences
    extends BaseReferences<_$AppDatabase, $CommitmentsTable, CommitmentRow> {
  $$CommitmentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CyclesTable _cycleIdTable(_$AppDatabase db) =>
      db.cycles.createAlias('commitments__cycle_id__cycles__id');

  $$CyclesTableProcessedTableManager get cycleId {
    final $_column = $_itemColumn<int>('cycle_id')!;

    final manager = $$CyclesTableTableManager(
      $_db,
      $_db.cycles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cycleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CommitmentsTableFilterComposer
    extends Composer<_$AppDatabase, $CommitmentsTable> {
  $$CommitmentsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountPiasters => $composableBuilder(
    column: $table.amountPiasters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPaid => $composableBuilder(
    column: $table.isPaid,
    builder: (column) => ColumnFilters(column),
  );

  $$CyclesTableFilterComposer get cycleId {
    final $$CyclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CyclesTableFilterComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CommitmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $CommitmentsTable> {
  $$CommitmentsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountPiasters => $composableBuilder(
    column: $table.amountPiasters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPaid => $composableBuilder(
    column: $table.isPaid,
    builder: (column) => ColumnOrderings(column),
  );

  $$CyclesTableOrderingComposer get cycleId {
    final $$CyclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CyclesTableOrderingComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CommitmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CommitmentsTable> {
  $$CommitmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get amountPiasters => $composableBuilder(
    column: $table.amountPiasters,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPaid =>
      $composableBuilder(column: $table.isPaid, builder: (column) => column);

  $$CyclesTableAnnotationComposer get cycleId {
    final $$CyclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.cycles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CyclesTableAnnotationComposer(
            $db: $db,
            $table: $db.cycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CommitmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CommitmentsTable,
          CommitmentRow,
          $$CommitmentsTableFilterComposer,
          $$CommitmentsTableOrderingComposer,
          $$CommitmentsTableAnnotationComposer,
          $$CommitmentsTableCreateCompanionBuilder,
          $$CommitmentsTableUpdateCompanionBuilder,
          (CommitmentRow, $$CommitmentsTableReferences),
          CommitmentRow,
          PrefetchHooks Function({bool cycleId})
        > {
  $$CommitmentsTableTableManager(_$AppDatabase db, $CommitmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CommitmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CommitmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CommitmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cycleId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> amountPiasters = const Value.absent(),
                Value<bool> isPaid = const Value.absent(),
              }) => CommitmentsCompanion(
                id: id,
                cycleId: cycleId,
                title: title,
                amountPiasters: amountPiasters,
                isPaid: isPaid,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cycleId,
                required String title,
                required int amountPiasters,
                Value<bool> isPaid = const Value.absent(),
              }) => CommitmentsCompanion.insert(
                id: id,
                cycleId: cycleId,
                title: title,
                amountPiasters: amountPiasters,
                isPaid: isPaid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CommitmentsTable, CommitmentRow>(table),
                  $$CommitmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cycleId = false}) {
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
                    if (cycleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cycleId,
                        referencedTable: $$CommitmentsTableReferences
                            ._cycleIdTable(db),
                        referencedColumn: $$CommitmentsTableReferences
                            ._cycleIdTable(db)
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

typedef $$CommitmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CommitmentsTable,
      CommitmentRow,
      $$CommitmentsTableFilterComposer,
      $$CommitmentsTableOrderingComposer,
      $$CommitmentsTableAnnotationComposer,
      $$CommitmentsTableCreateCompanionBuilder,
      $$CommitmentsTableUpdateCompanionBuilder,
      (CommitmentRow, $$CommitmentsTableReferences),
      CommitmentRow,
      PrefetchHooks Function({bool cycleId})
    >;
typedef $$ExpensesTableCreateCompanionBuilder = ExpensesCompanion Function({
  Value<int> id,
  required int amountPiasters,
  required DateTime spentAt,
  Value<String?> note,
});
typedef $$ExpensesTableUpdateCompanionBuilder = ExpensesCompanion Function({
  Value<int> id,
  Value<int> amountPiasters,
  Value<DateTime> spentAt,
  Value<String?> note,
});

class $$ExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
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

  ColumnFilters<int> get amountPiasters => $composableBuilder(
    column: $table.amountPiasters,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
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

  ColumnOrderings<int> get amountPiasters => $composableBuilder(
    column: $table.amountPiasters,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get spentAt => $composableBuilder(
    column: $table.spentAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amountPiasters => $composableBuilder(
    column: $table.amountPiasters,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get spentAt =>
      $composableBuilder(column: $table.spentAt, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$ExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpensesTable,
          ExpenseRow,
          $$ExpensesTableFilterComposer,
          $$ExpensesTableOrderingComposer,
          $$ExpensesTableAnnotationComposer,
          $$ExpensesTableCreateCompanionBuilder,
          $$ExpensesTableUpdateCompanionBuilder,
          (
            ExpenseRow,
            BaseReferences<_$AppDatabase, $ExpensesTable, ExpenseRow>,
          ),
          ExpenseRow,
          PrefetchHooks Function()
        > {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> amountPiasters = const Value.absent(),
                Value<DateTime> spentAt = const Value.absent(),
                Value<String?> note = const Value.absent(),
              }) => ExpensesCompanion(
                id: id,
                amountPiasters: amountPiasters,
                spentAt: spentAt,
                note: note,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int amountPiasters,
                required DateTime spentAt,
                Value<String?> note = const Value.absent(),
              }) => ExpensesCompanion.insert(
                id: id,
                amountPiasters: amountPiasters,
                spentAt: spentAt,
                note: note,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpensesTable, ExpenseRow>(table),
                  BaseReferences<_$AppDatabase, $ExpensesTable, ExpenseRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpensesTable,
      ExpenseRow,
      $$ExpensesTableFilterComposer,
      $$ExpensesTableOrderingComposer,
      $$ExpensesTableAnnotationComposer,
      $$ExpensesTableCreateCompanionBuilder,
      $$ExpensesTableUpdateCompanionBuilder,
      (ExpenseRow, BaseReferences<_$AppDatabase, $ExpensesTable, ExpenseRow>),
      ExpenseRow,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
          ),
          AppSettingRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingRow>,
      ),
      AppSettingRow,
      PrefetchHooks Function()
    >;
typedef $$BudgetCyclesTableCreateCompanionBuilder =
    BudgetCyclesCompanion Function({
      Value<int> id,
      required DateTime startDate,
      required DateTime salaryDate,
      required int openingBalance,
      required int emergencyBuffer,
      Value<DateTime> createdAt,
    });
typedef $$BudgetCyclesTableUpdateCompanionBuilder =
    BudgetCyclesCompanion Function({
      Value<int> id,
      Value<DateTime> startDate,
      Value<DateTime> salaryDate,
      Value<int> openingBalance,
      Value<int> emergencyBuffer,
      Value<DateTime> createdAt,
    });

final class $$BudgetCyclesTableReferences
    extends BaseReferences<_$AppDatabase, $BudgetCyclesTable, BudgetCycleRow> {
  $$BudgetCyclesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BudgetCommitmentsTable, List<BudgetCommitmentRow>>
  _budgetCommitmentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.budgetCommitments,
        aliasName: 'budget_cycles__id__budget_commitments__cycle_id',
      );

  $$BudgetCommitmentsTableProcessedTableManager get budgetCommitmentsRefs {
    final manager = $$BudgetCommitmentsTableTableManager(
      $_db,
      $_db.budgetCommitments,
    ).filter((f) => f.cycleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _budgetCommitmentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BudgetEventsTable, List<BudgetEventRow>>
  _budgetEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.budgetEvents,
    aliasName: 'budget_cycles__id__budget_events__cycle_id',
  );

  $$BudgetEventsTableProcessedTableManager get budgetEventsRefs {
    final manager = $$BudgetEventsTableTableManager(
      $_db,
      $_db.budgetEvents,
    ).filter((f) => f.cycleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_budgetEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BudgetCyclesTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetCyclesTable> {
  $$BudgetCyclesTableFilterComposer({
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

  ColumnFilters<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get salaryDate => $composableBuilder(
    column: $table.salaryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get openingBalance => $composableBuilder(
    column: $table.openingBalance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get emergencyBuffer => $composableBuilder(
    column: $table.emergencyBuffer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> budgetCommitmentsRefs(
    Expression<bool> Function($$BudgetCommitmentsTableFilterComposer f) f,
  ) {
    final $$BudgetCommitmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgetCommitments,
      getReferencedColumn: (t) => t.cycleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetCommitmentsTableFilterComposer(
            $db: $db,
            $table: $db.budgetCommitments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> budgetEventsRefs(
    Expression<bool> Function($$BudgetEventsTableFilterComposer f) f,
  ) {
    final $$BudgetEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgetEvents,
      getReferencedColumn: (t) => t.cycleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetEventsTableFilterComposer(
            $db: $db,
            $table: $db.budgetEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BudgetCyclesTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetCyclesTable> {
  $$BudgetCyclesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get salaryDate => $composableBuilder(
    column: $table.salaryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get openingBalance => $composableBuilder(
    column: $table.openingBalance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get emergencyBuffer => $composableBuilder(
    column: $table.emergencyBuffer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BudgetCyclesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetCyclesTable> {
  $$BudgetCyclesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<DateTime> get salaryDate => $composableBuilder(
    column: $table.salaryDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get openingBalance => $composableBuilder(
    column: $table.openingBalance,
    builder: (column) => column,
  );

  GeneratedColumn<int> get emergencyBuffer => $composableBuilder(
    column: $table.emergencyBuffer,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> budgetCommitmentsRefs<T extends Object>(
    Expression<T> Function($$BudgetCommitmentsTableAnnotationComposer a) f,
  ) {
    final $$BudgetCommitmentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.budgetCommitments,
          getReferencedColumn: (t) => t.cycleId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BudgetCommitmentsTableAnnotationComposer(
                $db: $db,
                $table: $db.budgetCommitments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> budgetEventsRefs<T extends Object>(
    Expression<T> Function($$BudgetEventsTableAnnotationComposer a) f,
  ) {
    final $$BudgetEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgetEvents,
      getReferencedColumn: (t) => t.cycleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.budgetEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BudgetCyclesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetCyclesTable,
          BudgetCycleRow,
          $$BudgetCyclesTableFilterComposer,
          $$BudgetCyclesTableOrderingComposer,
          $$BudgetCyclesTableAnnotationComposer,
          $$BudgetCyclesTableCreateCompanionBuilder,
          $$BudgetCyclesTableUpdateCompanionBuilder,
          (BudgetCycleRow, $$BudgetCyclesTableReferences),
          BudgetCycleRow,
          PrefetchHooks Function({
            bool budgetCommitmentsRefs,
            bool budgetEventsRefs,
          })
        > {
  $$BudgetCyclesTableTableManager(_$AppDatabase db, $BudgetCyclesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetCyclesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetCyclesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetCyclesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> startDate = const Value.absent(),
                Value<DateTime> salaryDate = const Value.absent(),
                Value<int> openingBalance = const Value.absent(),
                Value<int> emergencyBuffer = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BudgetCyclesCompanion(
                id: id,
                startDate: startDate,
                salaryDate: salaryDate,
                openingBalance: openingBalance,
                emergencyBuffer: emergencyBuffer,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime startDate,
                required DateTime salaryDate,
                required int openingBalance,
                required int emergencyBuffer,
                Value<DateTime> createdAt = const Value.absent(),
              }) => BudgetCyclesCompanion.insert(
                id: id,
                startDate: startDate,
                salaryDate: salaryDate,
                openingBalance: openingBalance,
                emergencyBuffer: emergencyBuffer,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetCyclesTable, BudgetCycleRow>(table),
                  $$BudgetCyclesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({budgetCommitmentsRefs = false, budgetEventsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (budgetCommitmentsRefs) db.budgetCommitments,
                    if (budgetEventsRefs) db.budgetEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (budgetCommitmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          BudgetCycleRow,
                          $BudgetCyclesTable,
                          BudgetCommitmentRow,
                          $BudgetCommitmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BudgetCyclesTableReferences
                              ._budgetCommitmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BudgetCyclesTableReferences(
                                db,
                                table,
                                p0,
                              ).budgetCommitmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cycle_id',
                          typedResults: items,
                        ),
                      if (budgetEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          BudgetCycleRow,
                          $BudgetCyclesTable,
                          BudgetEventRow,
                          $BudgetEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BudgetCyclesTableReferences
                              ._budgetEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BudgetCyclesTableReferences(
                                db,
                                table,
                                p0,
                              ).budgetEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cycle_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BudgetCyclesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetCyclesTable,
      BudgetCycleRow,
      $$BudgetCyclesTableFilterComposer,
      $$BudgetCyclesTableOrderingComposer,
      $$BudgetCyclesTableAnnotationComposer,
      $$BudgetCyclesTableCreateCompanionBuilder,
      $$BudgetCyclesTableUpdateCompanionBuilder,
      (BudgetCycleRow, $$BudgetCyclesTableReferences),
      BudgetCycleRow,
      PrefetchHooks Function({
        bool budgetCommitmentsRefs,
        bool budgetEventsRefs,
      })
    >;
typedef $$BudgetCommitmentsTableCreateCompanionBuilder =
    BudgetCommitmentsCompanion Function({
      Value<int> id,
      required int cycleId,
      required String title,
      required int amount,
      Value<bool> fromStart,
      Value<int?> carriedFromId,
    });
typedef $$BudgetCommitmentsTableUpdateCompanionBuilder =
    BudgetCommitmentsCompanion Function({
      Value<int> id,
      Value<int> cycleId,
      Value<String> title,
      Value<int> amount,
      Value<bool> fromStart,
      Value<int?> carriedFromId,
    });

final class $$BudgetCommitmentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BudgetCommitmentsTable,
          BudgetCommitmentRow
        > {
  $$BudgetCommitmentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BudgetCyclesTable _cycleIdTable(_$AppDatabase db) => db.budgetCycles
      .createAlias('budget_commitments__cycle_id__budget_cycles__id');

  $$BudgetCyclesTableProcessedTableManager get cycleId {
    final $_column = $_itemColumn<int>('cycle_id')!;

    final manager = $$BudgetCyclesTableTableManager(
      $_db,
      $_db.budgetCycles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cycleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BudgetCommitmentsTable _carriedFromIdTable(_$AppDatabase db) =>
      db.budgetCommitments.createAlias(
        'budget_commitments__carried_from_id__budget_commitments__id',
      );

  $$BudgetCommitmentsTableProcessedTableManager? get carriedFromId {
    final $_column = $_itemColumn<int>('carried_from_id');
    if ($_column == null) return null;
    final manager = $$BudgetCommitmentsTableTableManager(
      $_db,
      $_db.budgetCommitments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_carriedFromIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$BudgetEventsTable, List<BudgetEventRow>>
  _budgetEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.budgetEvents,
    aliasName: 'budget_commitments__id__budget_events__commitment_id',
  );

  $$BudgetEventsTableProcessedTableManager get budgetEventsRefs {
    final manager = $$BudgetEventsTableTableManager(
      $_db,
      $_db.budgetEvents,
    ).filter((f) => f.commitmentId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_budgetEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BudgetCommitmentsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetCommitmentsTable> {
  $$BudgetCommitmentsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fromStart => $composableBuilder(
    column: $table.fromStart,
    builder: (column) => ColumnFilters(column),
  );

  $$BudgetCyclesTableFilterComposer get cycleId {
    final $$BudgetCyclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.budgetCycles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetCyclesTableFilterComposer(
            $db: $db,
            $table: $db.budgetCycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BudgetCommitmentsTableFilterComposer get carriedFromId {
    final $$BudgetCommitmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carriedFromId,
      referencedTable: $db.budgetCommitments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetCommitmentsTableFilterComposer(
            $db: $db,
            $table: $db.budgetCommitments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> budgetEventsRefs(
    Expression<bool> Function($$BudgetEventsTableFilterComposer f) f,
  ) {
    final $$BudgetEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgetEvents,
      getReferencedColumn: (t) => t.commitmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetEventsTableFilterComposer(
            $db: $db,
            $table: $db.budgetEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BudgetCommitmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetCommitmentsTable> {
  $$BudgetCommitmentsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fromStart => $composableBuilder(
    column: $table.fromStart,
    builder: (column) => ColumnOrderings(column),
  );

  $$BudgetCyclesTableOrderingComposer get cycleId {
    final $$BudgetCyclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.budgetCycles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetCyclesTableOrderingComposer(
            $db: $db,
            $table: $db.budgetCycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BudgetCommitmentsTableOrderingComposer get carriedFromId {
    final $$BudgetCommitmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.carriedFromId,
      referencedTable: $db.budgetCommitments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetCommitmentsTableOrderingComposer(
            $db: $db,
            $table: $db.budgetCommitments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BudgetCommitmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetCommitmentsTable> {
  $$BudgetCommitmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<bool> get fromStart =>
      $composableBuilder(column: $table.fromStart, builder: (column) => column);

  $$BudgetCyclesTableAnnotationComposer get cycleId {
    final $$BudgetCyclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.budgetCycles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetCyclesTableAnnotationComposer(
            $db: $db,
            $table: $db.budgetCycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BudgetCommitmentsTableAnnotationComposer get carriedFromId {
    final $$BudgetCommitmentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.carriedFromId,
          referencedTable: $db.budgetCommitments,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BudgetCommitmentsTableAnnotationComposer(
                $db: $db,
                $table: $db.budgetCommitments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> budgetEventsRefs<T extends Object>(
    Expression<T> Function($$BudgetEventsTableAnnotationComposer a) f,
  ) {
    final $$BudgetEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgetEvents,
      getReferencedColumn: (t) => t.commitmentId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.budgetEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BudgetCommitmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetCommitmentsTable,
          BudgetCommitmentRow,
          $$BudgetCommitmentsTableFilterComposer,
          $$BudgetCommitmentsTableOrderingComposer,
          $$BudgetCommitmentsTableAnnotationComposer,
          $$BudgetCommitmentsTableCreateCompanionBuilder,
          $$BudgetCommitmentsTableUpdateCompanionBuilder,
          (BudgetCommitmentRow, $$BudgetCommitmentsTableReferences),
          BudgetCommitmentRow,
          PrefetchHooks Function({
            bool cycleId,
            bool carriedFromId,
            bool budgetEventsRefs,
          })
        > {
  $$BudgetCommitmentsTableTableManager(
    _$AppDatabase db,
    $BudgetCommitmentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetCommitmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetCommitmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetCommitmentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cycleId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<bool> fromStart = const Value.absent(),
                Value<int?> carriedFromId = const Value.absent(),
              }) => BudgetCommitmentsCompanion(
                id: id,
                cycleId: cycleId,
                title: title,
                amount: amount,
                fromStart: fromStart,
                carriedFromId: carriedFromId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cycleId,
                required String title,
                required int amount,
                Value<bool> fromStart = const Value.absent(),
                Value<int?> carriedFromId = const Value.absent(),
              }) => BudgetCommitmentsCompanion.insert(
                id: id,
                cycleId: cycleId,
                title: title,
                amount: amount,
                fromStart: fromStart,
                carriedFromId: carriedFromId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetCommitmentsTable, BudgetCommitmentRow>(
                    table,
                  ),
                  $$BudgetCommitmentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cycleId = false,
                carriedFromId = false,
                budgetEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (budgetEventsRefs) db.budgetEvents,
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
                        if (cycleId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cycleId,
                            referencedTable: $$BudgetCommitmentsTableReferences
                                ._cycleIdTable(db),
                            referencedColumn: $$BudgetCommitmentsTableReferences
                                ._cycleIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (carriedFromId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.carriedFromId,
                            referencedTable: $$BudgetCommitmentsTableReferences
                                ._carriedFromIdTable(db),
                            referencedColumn: $$BudgetCommitmentsTableReferences
                                ._carriedFromIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (budgetEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          BudgetCommitmentRow,
                          $BudgetCommitmentsTable,
                          BudgetEventRow,
                          $BudgetEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BudgetCommitmentsTableReferences
                              ._budgetEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BudgetCommitmentsTableReferences(
                                db,
                                table,
                                p0,
                              ).budgetEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'commitment_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BudgetCommitmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetCommitmentsTable,
      BudgetCommitmentRow,
      $$BudgetCommitmentsTableFilterComposer,
      $$BudgetCommitmentsTableOrderingComposer,
      $$BudgetCommitmentsTableAnnotationComposer,
      $$BudgetCommitmentsTableCreateCompanionBuilder,
      $$BudgetCommitmentsTableUpdateCompanionBuilder,
      (BudgetCommitmentRow, $$BudgetCommitmentsTableReferences),
      BudgetCommitmentRow,
      PrefetchHooks Function({
        bool cycleId,
        bool carriedFromId,
        bool budgetEventsRefs,
      })
    >;
typedef $$BudgetEventsTableCreateCompanionBuilder =
    BudgetEventsCompanion Function({
      Value<int> id,
      required int cycleId,
      required BudgetEventKind kind,
      required DateTime at,
      Value<int?> amount,
      Value<int?> commitmentId,
      Value<StoredIncomeMode?> incomeMode,
      Value<DateTime?> newSalaryDate,
      Value<String?> note,
      Value<DateTime> createdAt,
    });
typedef $$BudgetEventsTableUpdateCompanionBuilder =
    BudgetEventsCompanion Function({
      Value<int> id,
      Value<int> cycleId,
      Value<BudgetEventKind> kind,
      Value<DateTime> at,
      Value<int?> amount,
      Value<int?> commitmentId,
      Value<StoredIncomeMode?> incomeMode,
      Value<DateTime?> newSalaryDate,
      Value<String?> note,
      Value<DateTime> createdAt,
    });

final class $$BudgetEventsTableReferences
    extends BaseReferences<_$AppDatabase, $BudgetEventsTable, BudgetEventRow> {
  $$BudgetEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BudgetCyclesTable _cycleIdTable(_$AppDatabase db) =>
      db.budgetCycles.createAlias('budget_events__cycle_id__budget_cycles__id');

  $$BudgetCyclesTableProcessedTableManager get cycleId {
    final $_column = $_itemColumn<int>('cycle_id')!;

    final manager = $$BudgetCyclesTableTableManager(
      $_db,
      $_db.budgetCycles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cycleIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BudgetCommitmentsTable _commitmentIdTable(_$AppDatabase db) => db
      .budgetCommitments
      .createAlias('budget_events__commitment_id__budget_commitments__id');

  $$BudgetCommitmentsTableProcessedTableManager? get commitmentId {
    final $_column = $_itemColumn<int>('commitment_id');
    if ($_column == null) return null;
    final manager = $$BudgetCommitmentsTableTableManager(
      $_db,
      $_db.budgetCommitments,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_commitmentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BudgetEventsTableFilterComposer
    extends Composer<_$AppDatabase, $BudgetEventsTable> {
  $$BudgetEventsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<BudgetEventKind, BudgetEventKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StoredIncomeMode?, StoredIncomeMode, String>
  get incomeMode => $composableBuilder(
    column: $table.incomeMode,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get newSalaryDate => $composableBuilder(
    column: $table.newSalaryDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BudgetCyclesTableFilterComposer get cycleId {
    final $$BudgetCyclesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.budgetCycles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetCyclesTableFilterComposer(
            $db: $db,
            $table: $db.budgetCycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BudgetCommitmentsTableFilterComposer get commitmentId {
    final $$BudgetCommitmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commitmentId,
      referencedTable: $db.budgetCommitments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetCommitmentsTableFilterComposer(
            $db: $db,
            $table: $db.budgetCommitments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BudgetEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $BudgetEventsTable> {
  $$BudgetEventsTableOrderingComposer({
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

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get incomeMode => $composableBuilder(
    column: $table.incomeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get newSalaryDate => $composableBuilder(
    column: $table.newSalaryDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BudgetCyclesTableOrderingComposer get cycleId {
    final $$BudgetCyclesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.budgetCycles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetCyclesTableOrderingComposer(
            $db: $db,
            $table: $db.budgetCycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BudgetCommitmentsTableOrderingComposer get commitmentId {
    final $$BudgetCommitmentsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.commitmentId,
      referencedTable: $db.budgetCommitments,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetCommitmentsTableOrderingComposer(
            $db: $db,
            $table: $db.budgetCommitments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BudgetEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BudgetEventsTable> {
  $$BudgetEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<BudgetEventKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StoredIncomeMode?, String> get incomeMode =>
      $composableBuilder(
        column: $table.incomeMode,
        builder: (column) => column,
      );

  GeneratedColumn<DateTime> get newSalaryDate => $composableBuilder(
    column: $table.newSalaryDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BudgetCyclesTableAnnotationComposer get cycleId {
    final $$BudgetCyclesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cycleId,
      referencedTable: $db.budgetCycles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BudgetCyclesTableAnnotationComposer(
            $db: $db,
            $table: $db.budgetCycles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BudgetCommitmentsTableAnnotationComposer get commitmentId {
    final $$BudgetCommitmentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.commitmentId,
          referencedTable: $db.budgetCommitments,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BudgetCommitmentsTableAnnotationComposer(
                $db: $db,
                $table: $db.budgetCommitments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$BudgetEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BudgetEventsTable,
          BudgetEventRow,
          $$BudgetEventsTableFilterComposer,
          $$BudgetEventsTableOrderingComposer,
          $$BudgetEventsTableAnnotationComposer,
          $$BudgetEventsTableCreateCompanionBuilder,
          $$BudgetEventsTableUpdateCompanionBuilder,
          (BudgetEventRow, $$BudgetEventsTableReferences),
          BudgetEventRow,
          PrefetchHooks Function({bool cycleId, bool commitmentId})
        > {
  $$BudgetEventsTableTableManager(_$AppDatabase db, $BudgetEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BudgetEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BudgetEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BudgetEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cycleId = const Value.absent(),
                Value<BudgetEventKind> kind = const Value.absent(),
                Value<DateTime> at = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<int?> commitmentId = const Value.absent(),
                Value<StoredIncomeMode?> incomeMode = const Value.absent(),
                Value<DateTime?> newSalaryDate = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BudgetEventsCompanion(
                id: id,
                cycleId: cycleId,
                kind: kind,
                at: at,
                amount: amount,
                commitmentId: commitmentId,
                incomeMode: incomeMode,
                newSalaryDate: newSalaryDate,
                note: note,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cycleId,
                required BudgetEventKind kind,
                required DateTime at,
                Value<int?> amount = const Value.absent(),
                Value<int?> commitmentId = const Value.absent(),
                Value<StoredIncomeMode?> incomeMode = const Value.absent(),
                Value<DateTime?> newSalaryDate = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BudgetEventsCompanion.insert(
                id: id,
                cycleId: cycleId,
                kind: kind,
                at: at,
                amount: amount,
                commitmentId: commitmentId,
                incomeMode: incomeMode,
                newSalaryDate: newSalaryDate,
                note: note,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BudgetEventsTable, BudgetEventRow>(table),
                  $$BudgetEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cycleId = false, commitmentId = false}) {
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
                    if (cycleId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cycleId,
                        referencedTable: $$BudgetEventsTableReferences
                            ._cycleIdTable(db),
                        referencedColumn: $$BudgetEventsTableReferences
                            ._cycleIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (commitmentId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.commitmentId,
                        referencedTable: $$BudgetEventsTableReferences
                            ._commitmentIdTable(db),
                        referencedColumn: $$BudgetEventsTableReferences
                            ._commitmentIdTable(db)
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

typedef $$BudgetEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BudgetEventsTable,
      BudgetEventRow,
      $$BudgetEventsTableFilterComposer,
      $$BudgetEventsTableOrderingComposer,
      $$BudgetEventsTableAnnotationComposer,
      $$BudgetEventsTableCreateCompanionBuilder,
      $$BudgetEventsTableUpdateCompanionBuilder,
      (BudgetEventRow, $$BudgetEventsTableReferences),
      BudgetEventRow,
      PrefetchHooks Function({bool cycleId, bool commitmentId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CyclesTableTableManager get cycles =>
      $$CyclesTableTableManager(_db, _db.cycles);
  $$CommitmentsTableTableManager get commitments =>
      $$CommitmentsTableTableManager(_db, _db.commitments);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$BudgetCyclesTableTableManager get budgetCycles =>
      $$BudgetCyclesTableTableManager(_db, _db.budgetCycles);
  $$BudgetCommitmentsTableTableManager get budgetCommitments =>
      $$BudgetCommitmentsTableTableManager(_db, _db.budgetCommitments);
  $$BudgetEventsTableTableManager get budgetEvents =>
      $$BudgetEventsTableTableManager(_db, _db.budgetEvents);
}
