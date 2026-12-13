// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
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

class $CreditCardsTable extends CreditCards
    with TableInfo<$CreditCardsTable, CreditCardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CreditCardsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statementDayMeta = const VerificationMeta(
    'statementDay',
  );
  @override
  late final GeneratedColumn<int> statementDay = GeneratedColumn<int>(
    'statement_day',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('statement_day BETWEEN 1 AND 31'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('due_day BETWEEN 1 AND 31'),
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
    name,
    statementDay,
    dueDay,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'credit_cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CreditCardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('statement_day')) {
      context.handle(
        _statementDayMeta,
        statementDay.isAcceptableOrUnknown(
          data['statement_day']!,
          _statementDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_statementDayMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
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
  CreditCardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CreditCardRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      statementDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}statement_day'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CreditCardsTable createAlias(String alias) {
    return $CreditCardsTable(attachedDatabase, alias);
  }
}

class CreditCardRow extends DataClass implements Insertable<CreditCardRow> {
  final int id;
  final String name;
  final int statementDay;
  final int dueDay;
  final DateTime createdAt;
  const CreditCardRow({
    required this.id,
    required this.name,
    required this.statementDay,
    required this.dueDay,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['statement_day'] = Variable<int>(statementDay);
    map['due_day'] = Variable<int>(dueDay);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CreditCardsCompanion toCompanion(bool nullToAbsent) {
    return CreditCardsCompanion(
      id: Value(id),
      name: Value(name),
      statementDay: Value(statementDay),
      dueDay: Value(dueDay),
      createdAt: Value(createdAt),
    );
  }

  factory CreditCardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CreditCardRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      statementDay: serializer.fromJson<int>(json['statementDay']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'statementDay': serializer.toJson<int>(statementDay),
      'dueDay': serializer.toJson<int>(dueDay),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  CreditCardRow copyWith({
    int? id,
    String? name,
    int? statementDay,
    int? dueDay,
    DateTime? createdAt,
  }) => CreditCardRow(
    id: id ?? this.id,
    name: name ?? this.name,
    statementDay: statementDay ?? this.statementDay,
    dueDay: dueDay ?? this.dueDay,
    createdAt: createdAt ?? this.createdAt,
  );
  CreditCardRow copyWithCompanion(CreditCardsCompanion data) {
    return CreditCardRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      statementDay: data.statementDay.present
          ? data.statementDay.value
          : this.statementDay,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CreditCardRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('statementDay: $statementDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, statementDay, dueDay, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CreditCardRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.statementDay == this.statementDay &&
          other.dueDay == this.dueDay &&
          other.createdAt == this.createdAt);
}

class CreditCardsCompanion extends UpdateCompanion<CreditCardRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> statementDay;
  final Value<int> dueDay;
  final Value<DateTime> createdAt;
  const CreditCardsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.statementDay = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CreditCardsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int statementDay,
    required int dueDay,
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       statementDay = Value(statementDay),
       dueDay = Value(dueDay);
  static Insertable<CreditCardRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? statementDay,
    Expression<int>? dueDay,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (statementDay != null) 'statement_day': statementDay,
      if (dueDay != null) 'due_day': dueDay,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CreditCardsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? statementDay,
    Value<int>? dueDay,
    Value<DateTime>? createdAt,
  }) {
    return CreditCardsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      statementDay: statementDay ?? this.statementDay,
      dueDay: dueDay ?? this.dueDay,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (statementDay.present) {
      map['statement_day'] = Variable<int>(statementDay.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CreditCardsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('statementDay: $statementDay, ')
          ..write('dueDay: $dueDay, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $RecurringTemplatesTable extends RecurringTemplates
    with TableInfo<$RecurringTemplatesTable, RecurringTemplateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecurringTemplatesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 80,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StoredRecurringType, String>
  type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<StoredRecurringType>($RecurringTemplatesTable.$convertertype);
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
  static const VerificationMeta _dueDayMeta = const VerificationMeta('dueDay');
  @override
  late final GeneratedColumn<int> dueDay = GeneratedColumn<int>(
    'due_day',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('due_day BETWEEN 1 AND 31'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstDueMonthMeta = const VerificationMeta(
    'firstDueMonth',
  );
  @override
  late final GeneratedColumn<DateTime> firstDueMonth =
      GeneratedColumn<DateTime>(
        'first_due_month',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _trackedFromMeta = const VerificationMeta(
    'trackedFrom',
  );
  @override
  late final GeneratedColumn<DateTime> trackedFrom = GeneratedColumn<DateTime>(
    'tracked_from',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthsMeta = const VerificationMeta('months');
  @override
  late final GeneratedColumn<int> months = GeneratedColumn<int>(
    'months',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alreadyPaidMeta = const VerificationMeta(
    'alreadyPaid',
  );
  @override
  late final GeneratedColumn<int> alreadyPaid = GeneratedColumn<int>(
    'already_paid',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _payoutMonthMeta = const VerificationMeta(
    'payoutMonth',
  );
  @override
  late final GeneratedColumn<DateTime> payoutMonth = GeneratedColumn<DateTime>(
    'payout_month',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payoutAmountMeta = const VerificationMeta(
    'payoutAmount',
  );
  @override
  late final GeneratedColumn<int> payoutAmount = GeneratedColumn<int>(
    'payout_amount',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payoutAlreadyReceivedMeta =
      const VerificationMeta('payoutAlreadyReceived');
  @override
  late final GeneratedColumn<bool> payoutAlreadyReceived =
      GeneratedColumn<bool>(
        'payout_already_received',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("payout_already_received" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _endedMeta = const VerificationMeta('ended');
  @override
  late final GeneratedColumn<bool> ended = GeneratedColumn<bool>(
    'ended',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ended" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _externalIdMeta = const VerificationMeta(
    'externalId',
  );
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (id)',
    ),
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
    name,
    type,
    amount,
    dueDay,
    firstDueMonth,
    trackedFrom,
    months,
    alreadyPaid,
    payoutMonth,
    payoutAmount,
    payoutAlreadyReceived,
    ended,
    externalId,
    cardId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recurring_templates';
  @override
  VerificationContext validateIntegrity(
    Insertable<RecurringTemplateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('due_day')) {
      context.handle(
        _dueDayMeta,
        dueDay.isAcceptableOrUnknown(data['due_day']!, _dueDayMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDayMeta);
    }
    if (data.containsKey('first_due_month')) {
      context.handle(
        _firstDueMonthMeta,
        firstDueMonth.isAcceptableOrUnknown(
          data['first_due_month']!,
          _firstDueMonthMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstDueMonthMeta);
    }
    if (data.containsKey('tracked_from')) {
      context.handle(
        _trackedFromMeta,
        trackedFrom.isAcceptableOrUnknown(
          data['tracked_from']!,
          _trackedFromMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_trackedFromMeta);
    }
    if (data.containsKey('months')) {
      context.handle(
        _monthsMeta,
        months.isAcceptableOrUnknown(data['months']!, _monthsMeta),
      );
    }
    if (data.containsKey('already_paid')) {
      context.handle(
        _alreadyPaidMeta,
        alreadyPaid.isAcceptableOrUnknown(
          data['already_paid']!,
          _alreadyPaidMeta,
        ),
      );
    }
    if (data.containsKey('payout_month')) {
      context.handle(
        _payoutMonthMeta,
        payoutMonth.isAcceptableOrUnknown(
          data['payout_month']!,
          _payoutMonthMeta,
        ),
      );
    }
    if (data.containsKey('payout_amount')) {
      context.handle(
        _payoutAmountMeta,
        payoutAmount.isAcceptableOrUnknown(
          data['payout_amount']!,
          _payoutAmountMeta,
        ),
      );
    }
    if (data.containsKey('payout_already_received')) {
      context.handle(
        _payoutAlreadyReceivedMeta,
        payoutAlreadyReceived.isAcceptableOrUnknown(
          data['payout_already_received']!,
          _payoutAlreadyReceivedMeta,
        ),
      );
    }
    if (data.containsKey('ended')) {
      context.handle(
        _endedMeta,
        ended.isAcceptableOrUnknown(data['ended']!, _endedMeta),
      );
    }
    if (data.containsKey('external_id')) {
      context.handle(
        _externalIdMeta,
        externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta),
      );
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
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
  RecurringTemplateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RecurringTemplateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      type: $RecurringTemplatesTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      dueDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_day'],
      )!,
      firstDueMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}first_due_month'],
      )!,
      trackedFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}tracked_from'],
      )!,
      months: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}months'],
      ),
      alreadyPaid: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}already_paid'],
      )!,
      payoutMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}payout_month'],
      ),
      payoutAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payout_amount'],
      ),
      payoutAlreadyReceived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}payout_already_received'],
      )!,
      ended: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ended'],
      )!,
      externalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_id'],
      ),
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RecurringTemplatesTable createAlias(String alias) {
    return $RecurringTemplatesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<StoredRecurringType, String, String>
  $convertertype = const EnumNameConverter<StoredRecurringType>(
    StoredRecurringType.values,
  );
}

class RecurringTemplateRow extends DataClass
    implements Insertable<RecurringTemplateRow> {
  final int id;
  final String name;
  final StoredRecurringType type;
  final int amount;
  final int dueDay;

  /// First of the month of the first tracked payment (UTC midnight).
  final DateTime firstDueMonth;

  /// Due dates before this day are never put in a cycle.
  final DateTime trackedFrom;
  final int? months;
  final int alreadyPaid;
  final DateTime? payoutMonth;
  final int? payoutAmount;
  final bool payoutAlreadyReceived;
  final bool ended;

  /// The id from an imported JSON file, so a second import adds nothing.
  final String? externalId;

  /// An installment bought on this card (v6).
  final int? cardId;
  final DateTime createdAt;
  const RecurringTemplateRow({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.dueDay,
    required this.firstDueMonth,
    required this.trackedFrom,
    this.months,
    required this.alreadyPaid,
    this.payoutMonth,
    this.payoutAmount,
    required this.payoutAlreadyReceived,
    required this.ended,
    this.externalId,
    this.cardId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['type'] = Variable<String>(
        $RecurringTemplatesTable.$convertertype.toSql(type),
      );
    }
    map['amount'] = Variable<int>(amount);
    map['due_day'] = Variable<int>(dueDay);
    map['first_due_month'] = Variable<DateTime>(firstDueMonth);
    map['tracked_from'] = Variable<DateTime>(trackedFrom);
    if (!nullToAbsent || months != null) {
      map['months'] = Variable<int>(months);
    }
    map['already_paid'] = Variable<int>(alreadyPaid);
    if (!nullToAbsent || payoutMonth != null) {
      map['payout_month'] = Variable<DateTime>(payoutMonth);
    }
    if (!nullToAbsent || payoutAmount != null) {
      map['payout_amount'] = Variable<int>(payoutAmount);
    }
    map['payout_already_received'] = Variable<bool>(payoutAlreadyReceived);
    map['ended'] = Variable<bool>(ended);
    if (!nullToAbsent || externalId != null) {
      map['external_id'] = Variable<String>(externalId);
    }
    if (!nullToAbsent || cardId != null) {
      map['card_id'] = Variable<int>(cardId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RecurringTemplatesCompanion toCompanion(bool nullToAbsent) {
    return RecurringTemplatesCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      amount: Value(amount),
      dueDay: Value(dueDay),
      firstDueMonth: Value(firstDueMonth),
      trackedFrom: Value(trackedFrom),
      months: months == null && nullToAbsent
          ? const Value.absent()
          : Value(months),
      alreadyPaid: Value(alreadyPaid),
      payoutMonth: payoutMonth == null && nullToAbsent
          ? const Value.absent()
          : Value(payoutMonth),
      payoutAmount: payoutAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(payoutAmount),
      payoutAlreadyReceived: Value(payoutAlreadyReceived),
      ended: Value(ended),
      externalId: externalId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalId),
      cardId: cardId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardId),
      createdAt: Value(createdAt),
    );
  }

  factory RecurringTemplateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RecurringTemplateRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: $RecurringTemplatesTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      amount: serializer.fromJson<int>(json['amount']),
      dueDay: serializer.fromJson<int>(json['dueDay']),
      firstDueMonth: serializer.fromJson<DateTime>(json['firstDueMonth']),
      trackedFrom: serializer.fromJson<DateTime>(json['trackedFrom']),
      months: serializer.fromJson<int?>(json['months']),
      alreadyPaid: serializer.fromJson<int>(json['alreadyPaid']),
      payoutMonth: serializer.fromJson<DateTime?>(json['payoutMonth']),
      payoutAmount: serializer.fromJson<int?>(json['payoutAmount']),
      payoutAlreadyReceived: serializer.fromJson<bool>(
        json['payoutAlreadyReceived'],
      ),
      ended: serializer.fromJson<bool>(json['ended']),
      externalId: serializer.fromJson<String?>(json['externalId']),
      cardId: serializer.fromJson<int?>(json['cardId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(
        $RecurringTemplatesTable.$convertertype.toJson(type),
      ),
      'amount': serializer.toJson<int>(amount),
      'dueDay': serializer.toJson<int>(dueDay),
      'firstDueMonth': serializer.toJson<DateTime>(firstDueMonth),
      'trackedFrom': serializer.toJson<DateTime>(trackedFrom),
      'months': serializer.toJson<int?>(months),
      'alreadyPaid': serializer.toJson<int>(alreadyPaid),
      'payoutMonth': serializer.toJson<DateTime?>(payoutMonth),
      'payoutAmount': serializer.toJson<int?>(payoutAmount),
      'payoutAlreadyReceived': serializer.toJson<bool>(payoutAlreadyReceived),
      'ended': serializer.toJson<bool>(ended),
      'externalId': serializer.toJson<String?>(externalId),
      'cardId': serializer.toJson<int?>(cardId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RecurringTemplateRow copyWith({
    int? id,
    String? name,
    StoredRecurringType? type,
    int? amount,
    int? dueDay,
    DateTime? firstDueMonth,
    DateTime? trackedFrom,
    Value<int?> months = const Value.absent(),
    int? alreadyPaid,
    Value<DateTime?> payoutMonth = const Value.absent(),
    Value<int?> payoutAmount = const Value.absent(),
    bool? payoutAlreadyReceived,
    bool? ended,
    Value<String?> externalId = const Value.absent(),
    Value<int?> cardId = const Value.absent(),
    DateTime? createdAt,
  }) => RecurringTemplateRow(
    id: id ?? this.id,
    name: name ?? this.name,
    type: type ?? this.type,
    amount: amount ?? this.amount,
    dueDay: dueDay ?? this.dueDay,
    firstDueMonth: firstDueMonth ?? this.firstDueMonth,
    trackedFrom: trackedFrom ?? this.trackedFrom,
    months: months.present ? months.value : this.months,
    alreadyPaid: alreadyPaid ?? this.alreadyPaid,
    payoutMonth: payoutMonth.present ? payoutMonth.value : this.payoutMonth,
    payoutAmount: payoutAmount.present ? payoutAmount.value : this.payoutAmount,
    payoutAlreadyReceived: payoutAlreadyReceived ?? this.payoutAlreadyReceived,
    ended: ended ?? this.ended,
    externalId: externalId.present ? externalId.value : this.externalId,
    cardId: cardId.present ? cardId.value : this.cardId,
    createdAt: createdAt ?? this.createdAt,
  );
  RecurringTemplateRow copyWithCompanion(RecurringTemplatesCompanion data) {
    return RecurringTemplateRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      amount: data.amount.present ? data.amount.value : this.amount,
      dueDay: data.dueDay.present ? data.dueDay.value : this.dueDay,
      firstDueMonth: data.firstDueMonth.present
          ? data.firstDueMonth.value
          : this.firstDueMonth,
      trackedFrom: data.trackedFrom.present
          ? data.trackedFrom.value
          : this.trackedFrom,
      months: data.months.present ? data.months.value : this.months,
      alreadyPaid: data.alreadyPaid.present
          ? data.alreadyPaid.value
          : this.alreadyPaid,
      payoutMonth: data.payoutMonth.present
          ? data.payoutMonth.value
          : this.payoutMonth,
      payoutAmount: data.payoutAmount.present
          ? data.payoutAmount.value
          : this.payoutAmount,
      payoutAlreadyReceived: data.payoutAlreadyReceived.present
          ? data.payoutAlreadyReceived.value
          : this.payoutAlreadyReceived,
      ended: data.ended.present ? data.ended.value : this.ended,
      externalId: data.externalId.present
          ? data.externalId.value
          : this.externalId,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTemplateRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('dueDay: $dueDay, ')
          ..write('firstDueMonth: $firstDueMonth, ')
          ..write('trackedFrom: $trackedFrom, ')
          ..write('months: $months, ')
          ..write('alreadyPaid: $alreadyPaid, ')
          ..write('payoutMonth: $payoutMonth, ')
          ..write('payoutAmount: $payoutAmount, ')
          ..write('payoutAlreadyReceived: $payoutAlreadyReceived, ')
          ..write('ended: $ended, ')
          ..write('externalId: $externalId, ')
          ..write('cardId: $cardId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    amount,
    dueDay,
    firstDueMonth,
    trackedFrom,
    months,
    alreadyPaid,
    payoutMonth,
    payoutAmount,
    payoutAlreadyReceived,
    ended,
    externalId,
    cardId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RecurringTemplateRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.amount == this.amount &&
          other.dueDay == this.dueDay &&
          other.firstDueMonth == this.firstDueMonth &&
          other.trackedFrom == this.trackedFrom &&
          other.months == this.months &&
          other.alreadyPaid == this.alreadyPaid &&
          other.payoutMonth == this.payoutMonth &&
          other.payoutAmount == this.payoutAmount &&
          other.payoutAlreadyReceived == this.payoutAlreadyReceived &&
          other.ended == this.ended &&
          other.externalId == this.externalId &&
          other.cardId == this.cardId &&
          other.createdAt == this.createdAt);
}

class RecurringTemplatesCompanion
    extends UpdateCompanion<RecurringTemplateRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<StoredRecurringType> type;
  final Value<int> amount;
  final Value<int> dueDay;
  final Value<DateTime> firstDueMonth;
  final Value<DateTime> trackedFrom;
  final Value<int?> months;
  final Value<int> alreadyPaid;
  final Value<DateTime?> payoutMonth;
  final Value<int?> payoutAmount;
  final Value<bool> payoutAlreadyReceived;
  final Value<bool> ended;
  final Value<String?> externalId;
  final Value<int?> cardId;
  final Value<DateTime> createdAt;
  const RecurringTemplatesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.amount = const Value.absent(),
    this.dueDay = const Value.absent(),
    this.firstDueMonth = const Value.absent(),
    this.trackedFrom = const Value.absent(),
    this.months = const Value.absent(),
    this.alreadyPaid = const Value.absent(),
    this.payoutMonth = const Value.absent(),
    this.payoutAmount = const Value.absent(),
    this.payoutAlreadyReceived = const Value.absent(),
    this.ended = const Value.absent(),
    this.externalId = const Value.absent(),
    this.cardId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  RecurringTemplatesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required StoredRecurringType type,
    required int amount,
    required int dueDay,
    required DateTime firstDueMonth,
    required DateTime trackedFrom,
    this.months = const Value.absent(),
    this.alreadyPaid = const Value.absent(),
    this.payoutMonth = const Value.absent(),
    this.payoutAmount = const Value.absent(),
    this.payoutAlreadyReceived = const Value.absent(),
    this.ended = const Value.absent(),
    this.externalId = const Value.absent(),
    this.cardId = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       type = Value(type),
       amount = Value(amount),
       dueDay = Value(dueDay),
       firstDueMonth = Value(firstDueMonth),
       trackedFrom = Value(trackedFrom);
  static Insertable<RecurringTemplateRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<int>? amount,
    Expression<int>? dueDay,
    Expression<DateTime>? firstDueMonth,
    Expression<DateTime>? trackedFrom,
    Expression<int>? months,
    Expression<int>? alreadyPaid,
    Expression<DateTime>? payoutMonth,
    Expression<int>? payoutAmount,
    Expression<bool>? payoutAlreadyReceived,
    Expression<bool>? ended,
    Expression<String>? externalId,
    Expression<int>? cardId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (amount != null) 'amount': amount,
      if (dueDay != null) 'due_day': dueDay,
      if (firstDueMonth != null) 'first_due_month': firstDueMonth,
      if (trackedFrom != null) 'tracked_from': trackedFrom,
      if (months != null) 'months': months,
      if (alreadyPaid != null) 'already_paid': alreadyPaid,
      if (payoutMonth != null) 'payout_month': payoutMonth,
      if (payoutAmount != null) 'payout_amount': payoutAmount,
      if (payoutAlreadyReceived != null)
        'payout_already_received': payoutAlreadyReceived,
      if (ended != null) 'ended': ended,
      if (externalId != null) 'external_id': externalId,
      if (cardId != null) 'card_id': cardId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  RecurringTemplatesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<StoredRecurringType>? type,
    Value<int>? amount,
    Value<int>? dueDay,
    Value<DateTime>? firstDueMonth,
    Value<DateTime>? trackedFrom,
    Value<int?>? months,
    Value<int>? alreadyPaid,
    Value<DateTime?>? payoutMonth,
    Value<int?>? payoutAmount,
    Value<bool>? payoutAlreadyReceived,
    Value<bool>? ended,
    Value<String?>? externalId,
    Value<int?>? cardId,
    Value<DateTime>? createdAt,
  }) {
    return RecurringTemplatesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      dueDay: dueDay ?? this.dueDay,
      firstDueMonth: firstDueMonth ?? this.firstDueMonth,
      trackedFrom: trackedFrom ?? this.trackedFrom,
      months: months ?? this.months,
      alreadyPaid: alreadyPaid ?? this.alreadyPaid,
      payoutMonth: payoutMonth ?? this.payoutMonth,
      payoutAmount: payoutAmount ?? this.payoutAmount,
      payoutAlreadyReceived:
          payoutAlreadyReceived ?? this.payoutAlreadyReceived,
      ended: ended ?? this.ended,
      externalId: externalId ?? this.externalId,
      cardId: cardId ?? this.cardId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $RecurringTemplatesTable.$convertertype.toSql(type.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (dueDay.present) {
      map['due_day'] = Variable<int>(dueDay.value);
    }
    if (firstDueMonth.present) {
      map['first_due_month'] = Variable<DateTime>(firstDueMonth.value);
    }
    if (trackedFrom.present) {
      map['tracked_from'] = Variable<DateTime>(trackedFrom.value);
    }
    if (months.present) {
      map['months'] = Variable<int>(months.value);
    }
    if (alreadyPaid.present) {
      map['already_paid'] = Variable<int>(alreadyPaid.value);
    }
    if (payoutMonth.present) {
      map['payout_month'] = Variable<DateTime>(payoutMonth.value);
    }
    if (payoutAmount.present) {
      map['payout_amount'] = Variable<int>(payoutAmount.value);
    }
    if (payoutAlreadyReceived.present) {
      map['payout_already_received'] = Variable<bool>(
        payoutAlreadyReceived.value,
      );
    }
    if (ended.present) {
      map['ended'] = Variable<bool>(ended.value);
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecurringTemplatesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('amount: $amount, ')
          ..write('dueDay: $dueDay, ')
          ..write('firstDueMonth: $firstDueMonth, ')
          ..write('trackedFrom: $trackedFrom, ')
          ..write('months: $months, ')
          ..write('alreadyPaid: $alreadyPaid, ')
          ..write('payoutMonth: $payoutMonth, ')
          ..write('payoutAmount: $payoutAmount, ')
          ..write('payoutAlreadyReceived: $payoutAlreadyReceived, ')
          ..write('ended: $ended, ')
          ..write('externalId: $externalId, ')
          ..write('cardId: $cardId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $StandalonePayoutsTable extends StandalonePayouts
    with TableInfo<$StandalonePayoutsTable, StandalonePayoutRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StandalonePayoutsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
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
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _handledBeforeMeta = const VerificationMeta(
    'handledBefore',
  );
  @override
  late final GeneratedColumn<bool> handledBefore = GeneratedColumn<bool>(
    'handled_before',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("handled_before" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _externalIdMeta = const VerificationMeta(
    'externalId',
  );
  @override
  late final GeneratedColumn<String> externalId = GeneratedColumn<String>(
    'external_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recurring_templates (id)',
    ),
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
    name,
    amount,
    date,
    handledBefore,
    externalId,
    templateId,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'standalone_payouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<StandalonePayoutRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('handled_before')) {
      context.handle(
        _handledBeforeMeta,
        handledBefore.isAcceptableOrUnknown(
          data['handled_before']!,
          _handledBeforeMeta,
        ),
      );
    }
    if (data.containsKey('external_id')) {
      context.handle(
        _externalIdMeta,
        externalId.isAcceptableOrUnknown(data['external_id']!, _externalIdMeta),
      );
    }
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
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
  StandalonePayoutRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StandalonePayoutRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      handledBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}handled_before'],
      )!,
      externalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_id'],
      ),
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StandalonePayoutsTable createAlias(String alias) {
    return $StandalonePayoutsTable(attachedDatabase, alias);
  }
}

class StandalonePayoutRow extends DataClass
    implements Insertable<StandalonePayoutRow> {
  final int id;
  final String name;
  final int amount;

  /// Date only (UTC midnight).
  final DateTime date;

  /// Already handled before the import: never expected.
  final bool handledBefore;
  final String? externalId;

  /// The gam3eya this payout was linked to (v8): it is that gam3eya's
  /// payout, with this amount and date.
  final int? templateId;
  final DateTime createdAt;
  const StandalonePayoutRow({
    required this.id,
    required this.name,
    required this.amount,
    required this.date,
    required this.handledBefore,
    this.externalId,
    this.templateId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['amount'] = Variable<int>(amount);
    map['date'] = Variable<DateTime>(date);
    map['handled_before'] = Variable<bool>(handledBefore);
    if (!nullToAbsent || externalId != null) {
      map['external_id'] = Variable<String>(externalId);
    }
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<int>(templateId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  StandalonePayoutsCompanion toCompanion(bool nullToAbsent) {
    return StandalonePayoutsCompanion(
      id: Value(id),
      name: Value(name),
      amount: Value(amount),
      date: Value(date),
      handledBefore: Value(handledBefore),
      externalId: externalId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalId),
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
      createdAt: Value(createdAt),
    );
  }

  factory StandalonePayoutRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StandalonePayoutRow(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<int>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      handledBefore: serializer.fromJson<bool>(json['handledBefore']),
      externalId: serializer.fromJson<String?>(json['externalId']),
      templateId: serializer.fromJson<int?>(json['templateId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<int>(amount),
      'date': serializer.toJson<DateTime>(date),
      'handledBefore': serializer.toJson<bool>(handledBefore),
      'externalId': serializer.toJson<String?>(externalId),
      'templateId': serializer.toJson<int?>(templateId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  StandalonePayoutRow copyWith({
    int? id,
    String? name,
    int? amount,
    DateTime? date,
    bool? handledBefore,
    Value<String?> externalId = const Value.absent(),
    Value<int?> templateId = const Value.absent(),
    DateTime? createdAt,
  }) => StandalonePayoutRow(
    id: id ?? this.id,
    name: name ?? this.name,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    handledBefore: handledBefore ?? this.handledBefore,
    externalId: externalId.present ? externalId.value : this.externalId,
    templateId: templateId.present ? templateId.value : this.templateId,
    createdAt: createdAt ?? this.createdAt,
  );
  StandalonePayoutRow copyWithCompanion(StandalonePayoutsCompanion data) {
    return StandalonePayoutRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      handledBefore: data.handledBefore.present
          ? data.handledBefore.value
          : this.handledBefore,
      externalId: data.externalId.present
          ? data.externalId.value
          : this.externalId,
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StandalonePayoutRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('handledBefore: $handledBefore, ')
          ..write('externalId: $externalId, ')
          ..write('templateId: $templateId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    amount,
    date,
    handledBefore,
    externalId,
    templateId,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StandalonePayoutRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.handledBefore == this.handledBefore &&
          other.externalId == this.externalId &&
          other.templateId == this.templateId &&
          other.createdAt == this.createdAt);
}

class StandalonePayoutsCompanion extends UpdateCompanion<StandalonePayoutRow> {
  final Value<int> id;
  final Value<String> name;
  final Value<int> amount;
  final Value<DateTime> date;
  final Value<bool> handledBefore;
  final Value<String?> externalId;
  final Value<int?> templateId;
  final Value<DateTime> createdAt;
  const StandalonePayoutsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.handledBefore = const Value.absent(),
    this.externalId = const Value.absent(),
    this.templateId = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StandalonePayoutsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required int amount,
    required DateTime date,
    this.handledBefore = const Value.absent(),
    this.externalId = const Value.absent(),
    this.templateId = const Value.absent(),
    this.createdAt = const Value.absent(),
  }) : name = Value(name),
       amount = Value(amount),
       date = Value(date);
  static Insertable<StandalonePayoutRow> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<int>? amount,
    Expression<DateTime>? date,
    Expression<bool>? handledBefore,
    Expression<String>? externalId,
    Expression<int>? templateId,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (handledBefore != null) 'handled_before': handledBefore,
      if (externalId != null) 'external_id': externalId,
      if (templateId != null) 'template_id': templateId,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StandalonePayoutsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<int>? amount,
    Value<DateTime>? date,
    Value<bool>? handledBefore,
    Value<String?>? externalId,
    Value<int?>? templateId,
    Value<DateTime>? createdAt,
  }) {
    return StandalonePayoutsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      handledBefore: handledBefore ?? this.handledBefore,
      externalId: externalId ?? this.externalId,
      templateId: templateId ?? this.templateId,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (handledBefore.present) {
      map['handled_before'] = Variable<bool>(handledBefore.value);
    }
    if (externalId.present) {
      map['external_id'] = Variable<String>(externalId.value);
    }
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StandalonePayoutsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('handledBefore: $handledBefore, ')
          ..write('externalId: $externalId, ')
          ..write('templateId: $templateId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ScheduleOverridesTable extends ScheduleOverrides
    with TableInfo<$ScheduleOverridesTable, ScheduleOverrideRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScheduleOverridesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recurring_templates (id)',
    ),
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<DateTime> slot = GeneratedColumn<DateTime>(
    'slot',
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
    check: () => const CustomExpression<bool>('amount IS NULL OR amount > 0'),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [templateId, slot, amount, dueDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'schedule_overrides';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScheduleOverrideRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    } else if (isInserting) {
      context.missing(_templateIdMeta);
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    } else if (isInserting) {
      context.missing(_slotMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {templateId, slot};
  @override
  ScheduleOverrideRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScheduleOverrideRow(
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      )!,
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}slot'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
    );
  }

  @override
  $ScheduleOverridesTable createAlias(String alias) {
    return $ScheduleOverridesTable(attachedDatabase, alias);
  }
}

class ScheduleOverrideRow extends DataClass
    implements Insertable<ScheduleOverrideRow> {
  final int templateId;

  /// First of the row's original month (UTC midnight).
  final DateTime slot;
  final int? amount;

  /// Date only (UTC midnight).
  final DateTime? dueDate;
  const ScheduleOverrideRow({
    required this.templateId,
    required this.slot,
    this.amount,
    this.dueDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['template_id'] = Variable<int>(templateId);
    map['slot'] = Variable<DateTime>(slot);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<int>(amount);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    return map;
  }

  ScheduleOverridesCompanion toCompanion(bool nullToAbsent) {
    return ScheduleOverridesCompanion(
      templateId: Value(templateId),
      slot: Value(slot),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
    );
  }

  factory ScheduleOverrideRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScheduleOverrideRow(
      templateId: serializer.fromJson<int>(json['templateId']),
      slot: serializer.fromJson<DateTime>(json['slot']),
      amount: serializer.fromJson<int?>(json['amount']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'templateId': serializer.toJson<int>(templateId),
      'slot': serializer.toJson<DateTime>(slot),
      'amount': serializer.toJson<int?>(amount),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
    };
  }

  ScheduleOverrideRow copyWith({
    int? templateId,
    DateTime? slot,
    Value<int?> amount = const Value.absent(),
    Value<DateTime?> dueDate = const Value.absent(),
  }) => ScheduleOverrideRow(
    templateId: templateId ?? this.templateId,
    slot: slot ?? this.slot,
    amount: amount.present ? amount.value : this.amount,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
  );
  ScheduleOverrideRow copyWithCompanion(ScheduleOverridesCompanion data) {
    return ScheduleOverrideRow(
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      slot: data.slot.present ? data.slot.value : this.slot,
      amount: data.amount.present ? data.amount.value : this.amount,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleOverrideRow(')
          ..write('templateId: $templateId, ')
          ..write('slot: $slot, ')
          ..write('amount: $amount, ')
          ..write('dueDate: $dueDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(templateId, slot, amount, dueDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScheduleOverrideRow &&
          other.templateId == this.templateId &&
          other.slot == this.slot &&
          other.amount == this.amount &&
          other.dueDate == this.dueDate);
}

class ScheduleOverridesCompanion extends UpdateCompanion<ScheduleOverrideRow> {
  final Value<int> templateId;
  final Value<DateTime> slot;
  final Value<int?> amount;
  final Value<DateTime?> dueDate;
  final Value<int> rowid;
  const ScheduleOverridesCompanion({
    this.templateId = const Value.absent(),
    this.slot = const Value.absent(),
    this.amount = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScheduleOverridesCompanion.insert({
    required int templateId,
    required DateTime slot,
    this.amount = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : templateId = Value(templateId),
       slot = Value(slot);
  static Insertable<ScheduleOverrideRow> custom({
    Expression<int>? templateId,
    Expression<DateTime>? slot,
    Expression<int>? amount,
    Expression<DateTime>? dueDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (templateId != null) 'template_id': templateId,
      if (slot != null) 'slot': slot,
      if (amount != null) 'amount': amount,
      if (dueDate != null) 'due_date': dueDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScheduleOverridesCompanion copyWith({
    Value<int>? templateId,
    Value<DateTime>? slot,
    Value<int?>? amount,
    Value<DateTime?>? dueDate,
    Value<int>? rowid,
  }) {
    return ScheduleOverridesCompanion(
      templateId: templateId ?? this.templateId,
      slot: slot ?? this.slot,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    if (slot.present) {
      map['slot'] = Variable<DateTime>(slot.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScheduleOverridesCompanion(')
          ..write('templateId: $templateId, ')
          ..write('slot: $slot, ')
          ..write('amount: $amount, ')
          ..write('dueDate: $dueDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExpenseCategoriesTable extends ExpenseCategories
    with TableInfo<$ExpenseCategoriesTable, ExpenseCategoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseCategoriesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _presetMeta = const VerificationMeta('preset');
  @override
  late final GeneratedColumn<String> preset = GeneratedColumn<String>(
    'preset',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 40,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usualAmountMeta = const VerificationMeta(
    'usualAmount',
  );
  @override
  late final GeneratedColumn<int> usualAmount = GeneratedColumn<int>(
    'usual_amount',
    aliasedName,
    true,
    check: () => const CustomExpression<bool>(
      'usual_amount IS NULL OR usual_amount > 0',
    ),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    preset,
    name,
    usualAmount,
    position,
    archived,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExpenseCategoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('preset')) {
      context.handle(
        _presetMeta,
        preset.isAcceptableOrUnknown(data['preset']!, _presetMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('usual_amount')) {
      context.handle(
        _usualAmountMeta,
        usualAmount.isAcceptableOrUnknown(
          data['usual_amount']!,
          _usualAmountMeta,
        ),
      );
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    }
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseCategoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseCategoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      preset: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preset'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      usualAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usual_amount'],
      ),
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
    );
  }

  @override
  $ExpenseCategoriesTable createAlias(String alias) {
    return $ExpenseCategoriesTable(attachedDatabase, alias);
  }
}

class ExpenseCategoryRow extends DataClass
    implements Insertable<ExpenseCategoryRow> {
  final int id;

  /// coffee, transport, food or home for the seeded ones.
  final String? preset;
  final String? name;

  /// Prefilled in quick add when the category is picked.
  final int? usualAmount;
  final int position;
  final bool archived;
  const ExpenseCategoryRow({
    required this.id,
    this.preset,
    this.name,
    this.usualAmount,
    required this.position,
    required this.archived,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || preset != null) {
      map['preset'] = Variable<String>(preset);
    }
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || usualAmount != null) {
      map['usual_amount'] = Variable<int>(usualAmount);
    }
    map['position'] = Variable<int>(position);
    map['archived'] = Variable<bool>(archived);
    return map;
  }

  ExpenseCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ExpenseCategoriesCompanion(
      id: Value(id),
      preset: preset == null && nullToAbsent
          ? const Value.absent()
          : Value(preset),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      usualAmount: usualAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(usualAmount),
      position: Value(position),
      archived: Value(archived),
    );
  }

  factory ExpenseCategoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseCategoryRow(
      id: serializer.fromJson<int>(json['id']),
      preset: serializer.fromJson<String?>(json['preset']),
      name: serializer.fromJson<String?>(json['name']),
      usualAmount: serializer.fromJson<int?>(json['usualAmount']),
      position: serializer.fromJson<int>(json['position']),
      archived: serializer.fromJson<bool>(json['archived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'preset': serializer.toJson<String?>(preset),
      'name': serializer.toJson<String?>(name),
      'usualAmount': serializer.toJson<int?>(usualAmount),
      'position': serializer.toJson<int>(position),
      'archived': serializer.toJson<bool>(archived),
    };
  }

  ExpenseCategoryRow copyWith({
    int? id,
    Value<String?> preset = const Value.absent(),
    Value<String?> name = const Value.absent(),
    Value<int?> usualAmount = const Value.absent(),
    int? position,
    bool? archived,
  }) => ExpenseCategoryRow(
    id: id ?? this.id,
    preset: preset.present ? preset.value : this.preset,
    name: name.present ? name.value : this.name,
    usualAmount: usualAmount.present ? usualAmount.value : this.usualAmount,
    position: position ?? this.position,
    archived: archived ?? this.archived,
  );
  ExpenseCategoryRow copyWithCompanion(ExpenseCategoriesCompanion data) {
    return ExpenseCategoryRow(
      id: data.id.present ? data.id.value : this.id,
      preset: data.preset.present ? data.preset.value : this.preset,
      name: data.name.present ? data.name.value : this.name,
      usualAmount: data.usualAmount.present
          ? data.usualAmount.value
          : this.usualAmount,
      position: data.position.present ? data.position.value : this.position,
      archived: data.archived.present ? data.archived.value : this.archived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoryRow(')
          ..write('id: $id, ')
          ..write('preset: $preset, ')
          ..write('name: $name, ')
          ..write('usualAmount: $usualAmount, ')
          ..write('position: $position, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, preset, name, usualAmount, position, archived);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseCategoryRow &&
          other.id == this.id &&
          other.preset == this.preset &&
          other.name == this.name &&
          other.usualAmount == this.usualAmount &&
          other.position == this.position &&
          other.archived == this.archived);
}

class ExpenseCategoriesCompanion extends UpdateCompanion<ExpenseCategoryRow> {
  final Value<int> id;
  final Value<String?> preset;
  final Value<String?> name;
  final Value<int?> usualAmount;
  final Value<int> position;
  final Value<bool> archived;
  const ExpenseCategoriesCompanion({
    this.id = const Value.absent(),
    this.preset = const Value.absent(),
    this.name = const Value.absent(),
    this.usualAmount = const Value.absent(),
    this.position = const Value.absent(),
    this.archived = const Value.absent(),
  });
  ExpenseCategoriesCompanion.insert({
    this.id = const Value.absent(),
    this.preset = const Value.absent(),
    this.name = const Value.absent(),
    this.usualAmount = const Value.absent(),
    this.position = const Value.absent(),
    this.archived = const Value.absent(),
  });
  static Insertable<ExpenseCategoryRow> custom({
    Expression<int>? id,
    Expression<String>? preset,
    Expression<String>? name,
    Expression<int>? usualAmount,
    Expression<int>? position,
    Expression<bool>? archived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (preset != null) 'preset': preset,
      if (name != null) 'name': name,
      if (usualAmount != null) 'usual_amount': usualAmount,
      if (position != null) 'position': position,
      if (archived != null) 'archived': archived,
    });
  }

  ExpenseCategoriesCompanion copyWith({
    Value<int>? id,
    Value<String?>? preset,
    Value<String?>? name,
    Value<int?>? usualAmount,
    Value<int>? position,
    Value<bool>? archived,
  }) {
    return ExpenseCategoriesCompanion(
      id: id ?? this.id,
      preset: preset ?? this.preset,
      name: name ?? this.name,
      usualAmount: usualAmount ?? this.usualAmount,
      position: position ?? this.position,
      archived: archived ?? this.archived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (preset.present) {
      map['preset'] = Variable<String>(preset.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (usualAmount.present) {
      map['usual_amount'] = Variable<int>(usualAmount.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('preset: $preset, ')
          ..write('name: $name, ')
          ..write('usualAmount: $usualAmount, ')
          ..write('position: $position, ')
          ..write('archived: $archived')
          ..write(')'))
        .toString();
  }
}

class $CategoryRemindersTable extends CategoryReminders
    with TableInfo<$CategoryRemindersTable, CategoryReminderRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CategoryRemindersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_categories (id)',
    ),
  );
  static const VerificationMeta _minuteOfDayMeta = const VerificationMeta(
    'minuteOfDay',
  );
  @override
  late final GeneratedColumn<int> minuteOfDay = GeneratedColumn<int>(
    'minute_of_day',
    aliasedName,
    false,
    check: () =>
        const CustomExpression<bool>('minute_of_day BETWEEN 0 AND 1439'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weekdaysMeta = const VerificationMeta(
    'weekdays',
  );
  @override
  late final GeneratedColumn<int> weekdays = GeneratedColumn<int>(
    'weekdays',
    aliasedName,
    false,
    check: () => const CustomExpression<bool>('weekdays BETWEEN 1 AND 127'),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, categoryId, minuteOfDay, weekdays];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'category_reminders';
  @override
  VerificationContext validateIntegrity(
    Insertable<CategoryReminderRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('minute_of_day')) {
      context.handle(
        _minuteOfDayMeta,
        minuteOfDay.isAcceptableOrUnknown(
          data['minute_of_day']!,
          _minuteOfDayMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_minuteOfDayMeta);
    }
    if (data.containsKey('weekdays')) {
      context.handle(
        _weekdaysMeta,
        weekdays.isAcceptableOrUnknown(data['weekdays']!, _weekdaysMeta),
      );
    } else if (isInserting) {
      context.missing(_weekdaysMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CategoryReminderRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CategoryReminderRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
      )!,
      minuteOfDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minute_of_day'],
      )!,
      weekdays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekdays'],
      )!,
    );
  }

  @override
  $CategoryRemindersTable createAlias(String alias) {
    return $CategoryRemindersTable(attachedDatabase, alias);
  }
}

class CategoryReminderRow extends DataClass
    implements Insertable<CategoryReminderRow> {
  final int id;
  final int categoryId;
  final int minuteOfDay;
  final int weekdays;
  const CategoryReminderRow({
    required this.id,
    required this.categoryId,
    required this.minuteOfDay,
    required this.weekdays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category_id'] = Variable<int>(categoryId);
    map['minute_of_day'] = Variable<int>(minuteOfDay);
    map['weekdays'] = Variable<int>(weekdays);
    return map;
  }

  CategoryRemindersCompanion toCompanion(bool nullToAbsent) {
    return CategoryRemindersCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      minuteOfDay: Value(minuteOfDay),
      weekdays: Value(weekdays),
    );
  }

  factory CategoryReminderRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CategoryReminderRow(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      minuteOfDay: serializer.fromJson<int>(json['minuteOfDay']),
      weekdays: serializer.fromJson<int>(json['weekdays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int>(categoryId),
      'minuteOfDay': serializer.toJson<int>(minuteOfDay),
      'weekdays': serializer.toJson<int>(weekdays),
    };
  }

  CategoryReminderRow copyWith({
    int? id,
    int? categoryId,
    int? minuteOfDay,
    int? weekdays,
  }) => CategoryReminderRow(
    id: id ?? this.id,
    categoryId: categoryId ?? this.categoryId,
    minuteOfDay: minuteOfDay ?? this.minuteOfDay,
    weekdays: weekdays ?? this.weekdays,
  );
  CategoryReminderRow copyWithCompanion(CategoryRemindersCompanion data) {
    return CategoryReminderRow(
      id: data.id.present ? data.id.value : this.id,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      minuteOfDay: data.minuteOfDay.present
          ? data.minuteOfDay.value
          : this.minuteOfDay,
      weekdays: data.weekdays.present ? data.weekdays.value : this.weekdays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CategoryReminderRow(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('weekdays: $weekdays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, categoryId, minuteOfDay, weekdays);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CategoryReminderRow &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.minuteOfDay == this.minuteOfDay &&
          other.weekdays == this.weekdays);
}

class CategoryRemindersCompanion extends UpdateCompanion<CategoryReminderRow> {
  final Value<int> id;
  final Value<int> categoryId;
  final Value<int> minuteOfDay;
  final Value<int> weekdays;
  const CategoryRemindersCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.minuteOfDay = const Value.absent(),
    this.weekdays = const Value.absent(),
  });
  CategoryRemindersCompanion.insert({
    this.id = const Value.absent(),
    required int categoryId,
    required int minuteOfDay,
    required int weekdays,
  }) : categoryId = Value(categoryId),
       minuteOfDay = Value(minuteOfDay),
       weekdays = Value(weekdays);
  static Insertable<CategoryReminderRow> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<int>? minuteOfDay,
    Expression<int>? weekdays,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (minuteOfDay != null) 'minute_of_day': minuteOfDay,
      if (weekdays != null) 'weekdays': weekdays,
    });
  }

  CategoryRemindersCompanion copyWith({
    Value<int>? id,
    Value<int>? categoryId,
    Value<int>? minuteOfDay,
    Value<int>? weekdays,
  }) {
    return CategoryRemindersCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      minuteOfDay: minuteOfDay ?? this.minuteOfDay,
      weekdays: weekdays ?? this.weekdays,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (minuteOfDay.present) {
      map['minute_of_day'] = Variable<int>(minuteOfDay.value);
    }
    if (weekdays.present) {
      map['weekdays'] = Variable<int>(weekdays.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CategoryRemindersCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('minuteOfDay: $minuteOfDay, ')
          ..write('weekdays: $weekdays')
          ..write(')'))
        .toString();
  }
}

class $CycleCardDuesTable extends CycleCardDues
    with TableInfo<$CycleCardDuesTable, CycleCardDueRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CycleCardDuesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (id)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cycleId, cardId, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cycle_card_dues';
  @override
  VerificationContext validateIntegrity(
    Insertable<CycleCardDueRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cycle_id')) {
      context.handle(
        _cycleIdMeta,
        cycleId.isAcceptableOrUnknown(data['cycle_id']!, _cycleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cycleIdMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cycleId, cardId};
  @override
  CycleCardDueRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CycleCardDueRow(
      cycleId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cycle_id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $CycleCardDuesTable createAlias(String alias) {
    return $CycleCardDuesTable(attachedDatabase, alias);
  }
}

class CycleCardDueRow extends DataClass implements Insertable<CycleCardDueRow> {
  final int cycleId;
  final int cardId;

  /// Negative when the card is in credit (schema v7).
  final int amount;
  const CycleCardDueRow({
    required this.cycleId,
    required this.cardId,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cycle_id'] = Variable<int>(cycleId);
    map['card_id'] = Variable<int>(cardId);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  CycleCardDuesCompanion toCompanion(bool nullToAbsent) {
    return CycleCardDuesCompanion(
      cycleId: Value(cycleId),
      cardId: Value(cardId),
      amount: Value(amount),
    );
  }

  factory CycleCardDueRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CycleCardDueRow(
      cycleId: serializer.fromJson<int>(json['cycleId']),
      cardId: serializer.fromJson<int>(json['cardId']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cycleId': serializer.toJson<int>(cycleId),
      'cardId': serializer.toJson<int>(cardId),
      'amount': serializer.toJson<int>(amount),
    };
  }

  CycleCardDueRow copyWith({int? cycleId, int? cardId, int? amount}) =>
      CycleCardDueRow(
        cycleId: cycleId ?? this.cycleId,
        cardId: cardId ?? this.cardId,
        amount: amount ?? this.amount,
      );
  CycleCardDueRow copyWithCompanion(CycleCardDuesCompanion data) {
    return CycleCardDueRow(
      cycleId: data.cycleId.present ? data.cycleId.value : this.cycleId,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CycleCardDueRow(')
          ..write('cycleId: $cycleId, ')
          ..write('cardId: $cardId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cycleId, cardId, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CycleCardDueRow &&
          other.cycleId == this.cycleId &&
          other.cardId == this.cardId &&
          other.amount == this.amount);
}

class CycleCardDuesCompanion extends UpdateCompanion<CycleCardDueRow> {
  final Value<int> cycleId;
  final Value<int> cardId;
  final Value<int> amount;
  final Value<int> rowid;
  const CycleCardDuesCompanion({
    this.cycleId = const Value.absent(),
    this.cardId = const Value.absent(),
    this.amount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CycleCardDuesCompanion.insert({
    required int cycleId,
    required int cardId,
    required int amount,
    this.rowid = const Value.absent(),
  }) : cycleId = Value(cycleId),
       cardId = Value(cardId),
       amount = Value(amount);
  static Insertable<CycleCardDueRow> custom({
    Expression<int>? cycleId,
    Expression<int>? cardId,
    Expression<int>? amount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cycleId != null) 'cycle_id': cycleId,
      if (cardId != null) 'card_id': cardId,
      if (amount != null) 'amount': amount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CycleCardDuesCompanion copyWith({
    Value<int>? cycleId,
    Value<int>? cardId,
    Value<int>? amount,
    Value<int>? rowid,
  }) {
    return CycleCardDuesCompanion(
      cycleId: cycleId ?? this.cycleId,
      cardId: cardId ?? this.cardId,
      amount: amount ?? this.amount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cycleId.present) {
      map['cycle_id'] = Variable<int>(cycleId.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CycleCardDuesCompanion(')
          ..write('cycleId: $cycleId, ')
          ..write('cardId: $cardId, ')
          ..write('amount: $amount, ')
          ..write('rowid: $rowid')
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
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recurring_templates (id)',
    ),
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sequenceTotalMeta = const VerificationMeta(
    'sequenceTotal',
  );
  @override
  late final GeneratedColumn<int> sequenceTotal = GeneratedColumn<int>(
    'sequence_total',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _skippedMeta = const VerificationMeta(
    'skipped',
  );
  @override
  late final GeneratedColumn<bool> skipped = GeneratedColumn<bool>(
    'skipped',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("skipped" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (id)',
    ),
  );
  static const VerificationMeta _slotMeta = const VerificationMeta('slot');
  @override
  late final GeneratedColumn<DateTime> slot = GeneratedColumn<DateTime>(
    'slot',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _movedMeta = const VerificationMeta('moved');
  @override
  late final GeneratedColumn<bool> moved = GeneratedColumn<bool>(
    'moved',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("moved" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cycleId,
    title,
    amount,
    fromStart,
    carriedFromId,
    templateId,
    dueDate,
    sequence,
    sequenceTotal,
    skipped,
    cardId,
    slot,
    moved,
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
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    }
    if (data.containsKey('sequence_total')) {
      context.handle(
        _sequenceTotalMeta,
        sequenceTotal.isAcceptableOrUnknown(
          data['sequence_total']!,
          _sequenceTotalMeta,
        ),
      );
    }
    if (data.containsKey('skipped')) {
      context.handle(
        _skippedMeta,
        skipped.isAcceptableOrUnknown(data['skipped']!, _skippedMeta),
      );
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    }
    if (data.containsKey('slot')) {
      context.handle(
        _slotMeta,
        slot.isAcceptableOrUnknown(data['slot']!, _slotMeta),
      );
    }
    if (data.containsKey('moved')) {
      context.handle(
        _movedMeta,
        moved.isAcceptableOrUnknown(data['moved']!, _movedMeta),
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
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      ),
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      ),
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      ),
      sequenceTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence_total'],
      ),
      skipped: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}skipped'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      ),
      slot: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}slot'],
      ),
      moved: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}moved'],
      )!,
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

  /// Set when the commitment is a due date of a recurring template.
  final int? templateId;
  final DateTime? dueDate;

  /// "3 of 12" for installments and gam3eyas.
  final int? sequence;
  final int? sequenceTotal;

  /// A due date the user removed while setting up the cycle. Never part of
  /// the budget; kept so the month isn't offered again.
  final bool skipped;

  /// A month of a card installment (v6): becomes card due on [dueDate].
  final int? cardId;

  /// The template row this is (v8): first of its original month.
  final DateTime? slot;

  /// Removed because its row moved out of the cycle (v8): the row lives
  /// on at its new date, unlike a removed or skipped month.
  final bool moved;
  const BudgetCommitmentRow({
    required this.id,
    required this.cycleId,
    required this.title,
    required this.amount,
    required this.fromStart,
    this.carriedFromId,
    this.templateId,
    this.dueDate,
    this.sequence,
    this.sequenceTotal,
    required this.skipped,
    this.cardId,
    this.slot,
    required this.moved,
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
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<int>(templateId);
    }
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    if (!nullToAbsent || sequence != null) {
      map['sequence'] = Variable<int>(sequence);
    }
    if (!nullToAbsent || sequenceTotal != null) {
      map['sequence_total'] = Variable<int>(sequenceTotal);
    }
    map['skipped'] = Variable<bool>(skipped);
    if (!nullToAbsent || cardId != null) {
      map['card_id'] = Variable<int>(cardId);
    }
    if (!nullToAbsent || slot != null) {
      map['slot'] = Variable<DateTime>(slot);
    }
    map['moved'] = Variable<bool>(moved);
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
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      sequence: sequence == null && nullToAbsent
          ? const Value.absent()
          : Value(sequence),
      sequenceTotal: sequenceTotal == null && nullToAbsent
          ? const Value.absent()
          : Value(sequenceTotal),
      skipped: Value(skipped),
      cardId: cardId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardId),
      slot: slot == null && nullToAbsent ? const Value.absent() : Value(slot),
      moved: Value(moved),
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
      templateId: serializer.fromJson<int?>(json['templateId']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      sequence: serializer.fromJson<int?>(json['sequence']),
      sequenceTotal: serializer.fromJson<int?>(json['sequenceTotal']),
      skipped: serializer.fromJson<bool>(json['skipped']),
      cardId: serializer.fromJson<int?>(json['cardId']),
      slot: serializer.fromJson<DateTime?>(json['slot']),
      moved: serializer.fromJson<bool>(json['moved']),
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
      'templateId': serializer.toJson<int?>(templateId),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'sequence': serializer.toJson<int?>(sequence),
      'sequenceTotal': serializer.toJson<int?>(sequenceTotal),
      'skipped': serializer.toJson<bool>(skipped),
      'cardId': serializer.toJson<int?>(cardId),
      'slot': serializer.toJson<DateTime?>(slot),
      'moved': serializer.toJson<bool>(moved),
    };
  }

  BudgetCommitmentRow copyWith({
    int? id,
    int? cycleId,
    String? title,
    int? amount,
    bool? fromStart,
    Value<int?> carriedFromId = const Value.absent(),
    Value<int?> templateId = const Value.absent(),
    Value<DateTime?> dueDate = const Value.absent(),
    Value<int?> sequence = const Value.absent(),
    Value<int?> sequenceTotal = const Value.absent(),
    bool? skipped,
    Value<int?> cardId = const Value.absent(),
    Value<DateTime?> slot = const Value.absent(),
    bool? moved,
  }) => BudgetCommitmentRow(
    id: id ?? this.id,
    cycleId: cycleId ?? this.cycleId,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    fromStart: fromStart ?? this.fromStart,
    carriedFromId: carriedFromId.present
        ? carriedFromId.value
        : this.carriedFromId,
    templateId: templateId.present ? templateId.value : this.templateId,
    dueDate: dueDate.present ? dueDate.value : this.dueDate,
    sequence: sequence.present ? sequence.value : this.sequence,
    sequenceTotal: sequenceTotal.present
        ? sequenceTotal.value
        : this.sequenceTotal,
    skipped: skipped ?? this.skipped,
    cardId: cardId.present ? cardId.value : this.cardId,
    slot: slot.present ? slot.value : this.slot,
    moved: moved ?? this.moved,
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
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      sequenceTotal: data.sequenceTotal.present
          ? data.sequenceTotal.value
          : this.sequenceTotal,
      skipped: data.skipped.present ? data.skipped.value : this.skipped,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      slot: data.slot.present ? data.slot.value : this.slot,
      moved: data.moved.present ? data.moved.value : this.moved,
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
          ..write('carriedFromId: $carriedFromId, ')
          ..write('templateId: $templateId, ')
          ..write('dueDate: $dueDate, ')
          ..write('sequence: $sequence, ')
          ..write('sequenceTotal: $sequenceTotal, ')
          ..write('skipped: $skipped, ')
          ..write('cardId: $cardId, ')
          ..write('slot: $slot, ')
          ..write('moved: $moved')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cycleId,
    title,
    amount,
    fromStart,
    carriedFromId,
    templateId,
    dueDate,
    sequence,
    sequenceTotal,
    skipped,
    cardId,
    slot,
    moved,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BudgetCommitmentRow &&
          other.id == this.id &&
          other.cycleId == this.cycleId &&
          other.title == this.title &&
          other.amount == this.amount &&
          other.fromStart == this.fromStart &&
          other.carriedFromId == this.carriedFromId &&
          other.templateId == this.templateId &&
          other.dueDate == this.dueDate &&
          other.sequence == this.sequence &&
          other.sequenceTotal == this.sequenceTotal &&
          other.skipped == this.skipped &&
          other.cardId == this.cardId &&
          other.slot == this.slot &&
          other.moved == this.moved);
}

class BudgetCommitmentsCompanion extends UpdateCompanion<BudgetCommitmentRow> {
  final Value<int> id;
  final Value<int> cycleId;
  final Value<String> title;
  final Value<int> amount;
  final Value<bool> fromStart;
  final Value<int?> carriedFromId;
  final Value<int?> templateId;
  final Value<DateTime?> dueDate;
  final Value<int?> sequence;
  final Value<int?> sequenceTotal;
  final Value<bool> skipped;
  final Value<int?> cardId;
  final Value<DateTime?> slot;
  final Value<bool> moved;
  const BudgetCommitmentsCompanion({
    this.id = const Value.absent(),
    this.cycleId = const Value.absent(),
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.fromStart = const Value.absent(),
    this.carriedFromId = const Value.absent(),
    this.templateId = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.sequence = const Value.absent(),
    this.sequenceTotal = const Value.absent(),
    this.skipped = const Value.absent(),
    this.cardId = const Value.absent(),
    this.slot = const Value.absent(),
    this.moved = const Value.absent(),
  });
  BudgetCommitmentsCompanion.insert({
    this.id = const Value.absent(),
    required int cycleId,
    required String title,
    required int amount,
    this.fromStart = const Value.absent(),
    this.carriedFromId = const Value.absent(),
    this.templateId = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.sequence = const Value.absent(),
    this.sequenceTotal = const Value.absent(),
    this.skipped = const Value.absent(),
    this.cardId = const Value.absent(),
    this.slot = const Value.absent(),
    this.moved = const Value.absent(),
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
    Expression<int>? templateId,
    Expression<DateTime>? dueDate,
    Expression<int>? sequence,
    Expression<int>? sequenceTotal,
    Expression<bool>? skipped,
    Expression<int>? cardId,
    Expression<DateTime>? slot,
    Expression<bool>? moved,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cycleId != null) 'cycle_id': cycleId,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (fromStart != null) 'from_start': fromStart,
      if (carriedFromId != null) 'carried_from_id': carriedFromId,
      if (templateId != null) 'template_id': templateId,
      if (dueDate != null) 'due_date': dueDate,
      if (sequence != null) 'sequence': sequence,
      if (sequenceTotal != null) 'sequence_total': sequenceTotal,
      if (skipped != null) 'skipped': skipped,
      if (cardId != null) 'card_id': cardId,
      if (slot != null) 'slot': slot,
      if (moved != null) 'moved': moved,
    });
  }

  BudgetCommitmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? cycleId,
    Value<String>? title,
    Value<int>? amount,
    Value<bool>? fromStart,
    Value<int?>? carriedFromId,
    Value<int?>? templateId,
    Value<DateTime?>? dueDate,
    Value<int?>? sequence,
    Value<int?>? sequenceTotal,
    Value<bool>? skipped,
    Value<int?>? cardId,
    Value<DateTime?>? slot,
    Value<bool>? moved,
  }) {
    return BudgetCommitmentsCompanion(
      id: id ?? this.id,
      cycleId: cycleId ?? this.cycleId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      fromStart: fromStart ?? this.fromStart,
      carriedFromId: carriedFromId ?? this.carriedFromId,
      templateId: templateId ?? this.templateId,
      dueDate: dueDate ?? this.dueDate,
      sequence: sequence ?? this.sequence,
      sequenceTotal: sequenceTotal ?? this.sequenceTotal,
      skipped: skipped ?? this.skipped,
      cardId: cardId ?? this.cardId,
      slot: slot ?? this.slot,
      moved: moved ?? this.moved,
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
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (sequenceTotal.present) {
      map['sequence_total'] = Variable<int>(sequenceTotal.value);
    }
    if (skipped.present) {
      map['skipped'] = Variable<bool>(skipped.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (slot.present) {
      map['slot'] = Variable<DateTime>(slot.value);
    }
    if (moved.present) {
      map['moved'] = Variable<bool>(moved.value);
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
          ..write('carriedFromId: $carriedFromId, ')
          ..write('templateId: $templateId, ')
          ..write('dueDate: $dueDate, ')
          ..write('sequence: $sequence, ')
          ..write('sequenceTotal: $sequenceTotal, ')
          ..write('skipped: $skipped, ')
          ..write('cardId: $cardId, ')
          ..write('slot: $slot, ')
          ..write('moved: $moved')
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
  static const VerificationMeta _templateIdMeta = const VerificationMeta(
    'templateId',
  );
  @override
  late final GeneratedColumn<int> templateId = GeneratedColumn<int>(
    'template_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES recurring_templates (id)',
    ),
  );
  static const VerificationMeta _payoutIdMeta = const VerificationMeta(
    'payoutId',
  );
  @override
  late final GeneratedColumn<int> payoutId = GeneratedColumn<int>(
    'payout_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES standalone_payouts (id)',
    ),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES credit_cards (id)',
    ),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES expense_categories (id)',
    ),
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
    templateId,
    payoutId,
    cardId,
    categoryId,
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
    if (data.containsKey('template_id')) {
      context.handle(
        _templateIdMeta,
        templateId.isAcceptableOrUnknown(data['template_id']!, _templateIdMeta),
      );
    }
    if (data.containsKey('payout_id')) {
      context.handle(
        _payoutIdMeta,
        payoutId.isAcceptableOrUnknown(data['payout_id']!, _payoutIdMeta),
      );
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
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
      templateId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}template_id'],
      ),
      payoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}payout_id'],
      ),
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}category_id'],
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

  /// Income only: the gam3eya whose payout this is.
  final int? templateId;

  /// Income only: the standalone payout this is.
  final int? payoutId;

  /// Card purchases and payments (v6).
  final int? cardId;

  /// Expenses and card purchases: what it was for (v9).
  final int? categoryId;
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
    this.templateId,
    this.payoutId,
    this.cardId,
    this.categoryId,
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
    if (!nullToAbsent || templateId != null) {
      map['template_id'] = Variable<int>(templateId);
    }
    if (!nullToAbsent || payoutId != null) {
      map['payout_id'] = Variable<int>(payoutId);
    }
    if (!nullToAbsent || cardId != null) {
      map['card_id'] = Variable<int>(cardId);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<int>(categoryId);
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
      templateId: templateId == null && nullToAbsent
          ? const Value.absent()
          : Value(templateId),
      payoutId: payoutId == null && nullToAbsent
          ? const Value.absent()
          : Value(payoutId),
      cardId: cardId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardId),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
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
      templateId: serializer.fromJson<int?>(json['templateId']),
      payoutId: serializer.fromJson<int?>(json['payoutId']),
      cardId: serializer.fromJson<int?>(json['cardId']),
      categoryId: serializer.fromJson<int?>(json['categoryId']),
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
      'templateId': serializer.toJson<int?>(templateId),
      'payoutId': serializer.toJson<int?>(payoutId),
      'cardId': serializer.toJson<int?>(cardId),
      'categoryId': serializer.toJson<int?>(categoryId),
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
    Value<int?> templateId = const Value.absent(),
    Value<int?> payoutId = const Value.absent(),
    Value<int?> cardId = const Value.absent(),
    Value<int?> categoryId = const Value.absent(),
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
    templateId: templateId.present ? templateId.value : this.templateId,
    payoutId: payoutId.present ? payoutId.value : this.payoutId,
    cardId: cardId.present ? cardId.value : this.cardId,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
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
      templateId: data.templateId.present
          ? data.templateId.value
          : this.templateId,
      payoutId: data.payoutId.present ? data.payoutId.value : this.payoutId,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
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
          ..write('templateId: $templateId, ')
          ..write('payoutId: $payoutId, ')
          ..write('cardId: $cardId, ')
          ..write('categoryId: $categoryId, ')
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
    templateId,
    payoutId,
    cardId,
    categoryId,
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
          other.templateId == this.templateId &&
          other.payoutId == this.payoutId &&
          other.cardId == this.cardId &&
          other.categoryId == this.categoryId &&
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
  final Value<int?> templateId;
  final Value<int?> payoutId;
  final Value<int?> cardId;
  final Value<int?> categoryId;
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
    this.templateId = const Value.absent(),
    this.payoutId = const Value.absent(),
    this.cardId = const Value.absent(),
    this.categoryId = const Value.absent(),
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
    this.templateId = const Value.absent(),
    this.payoutId = const Value.absent(),
    this.cardId = const Value.absent(),
    this.categoryId = const Value.absent(),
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
    Expression<int>? templateId,
    Expression<int>? payoutId,
    Expression<int>? cardId,
    Expression<int>? categoryId,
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
      if (templateId != null) 'template_id': templateId,
      if (payoutId != null) 'payout_id': payoutId,
      if (cardId != null) 'card_id': cardId,
      if (categoryId != null) 'category_id': categoryId,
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
    Value<int?>? templateId,
    Value<int?>? payoutId,
    Value<int?>? cardId,
    Value<int?>? categoryId,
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
      templateId: templateId ?? this.templateId,
      payoutId: payoutId ?? this.payoutId,
      cardId: cardId ?? this.cardId,
      categoryId: categoryId ?? this.categoryId,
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
    if (templateId.present) {
      map['template_id'] = Variable<int>(templateId.value);
    }
    if (payoutId.present) {
      map['payout_id'] = Variable<int>(payoutId.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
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
          ..write('templateId: $templateId, ')
          ..write('payoutId: $payoutId, ')
          ..write('cardId: $cardId, ')
          ..write('categoryId: $categoryId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $BudgetCyclesTable budgetCycles = $BudgetCyclesTable(this);
  late final $CreditCardsTable creditCards = $CreditCardsTable(this);
  late final $RecurringTemplatesTable recurringTemplates =
      $RecurringTemplatesTable(this);
  late final $StandalonePayoutsTable standalonePayouts =
      $StandalonePayoutsTable(this);
  late final $ScheduleOverridesTable scheduleOverrides =
      $ScheduleOverridesTable(this);
  late final $ExpenseCategoriesTable expenseCategories =
      $ExpenseCategoriesTable(this);
  late final $CategoryRemindersTable categoryReminders =
      $CategoryRemindersTable(this);
  late final $CycleCardDuesTable cycleCardDues = $CycleCardDuesTable(this);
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
    appSettings,
    budgetCycles,
    creditCards,
    recurringTemplates,
    standalonePayouts,
    scheduleOverrides,
    expenseCategories,
    categoryReminders,
    cycleCardDues,
    budgetCommitments,
    budgetEvents,
    budgetEventsByCycle,
  ];
}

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

  static MultiTypedResultKey<$CycleCardDuesTable, List<CycleCardDueRow>>
  _cycleCardDuesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cycleCardDues,
    aliasName: 'budget_cycles__id__cycle_card_dues__cycle_id',
  );

  $$CycleCardDuesTableProcessedTableManager get cycleCardDuesRefs {
    final manager = $$CycleCardDuesTableTableManager(
      $_db,
      $_db.cycleCardDues,
    ).filter((f) => f.cycleId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cycleCardDuesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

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

  Expression<bool> cycleCardDuesRefs(
    Expression<bool> Function($$CycleCardDuesTableFilterComposer f) f,
  ) {
    final $$CycleCardDuesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cycleCardDues,
      getReferencedColumn: (t) => t.cycleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CycleCardDuesTableFilterComposer(
            $db: $db,
            $table: $db.cycleCardDues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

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

  Expression<T> cycleCardDuesRefs<T extends Object>(
    Expression<T> Function($$CycleCardDuesTableAnnotationComposer a) f,
  ) {
    final $$CycleCardDuesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cycleCardDues,
      getReferencedColumn: (t) => t.cycleId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CycleCardDuesTableAnnotationComposer(
            $db: $db,
            $table: $db.cycleCardDues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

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
            bool cycleCardDuesRefs,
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
              ({
                cycleCardDuesRefs = false,
                budgetCommitmentsRefs = false,
                budgetEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cycleCardDuesRefs) db.cycleCardDues,
                    if (budgetCommitmentsRefs) db.budgetCommitments,
                    if (budgetEventsRefs) db.budgetEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (cycleCardDuesRefs)
                        await $_getPrefetchedDataByColumns<
                          BudgetCycleRow,
                          $BudgetCyclesTable,
                          CycleCardDueRow,
                          $CycleCardDuesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BudgetCyclesTableReferences
                              ._cycleCardDuesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BudgetCyclesTableReferences(
                                db,
                                table,
                                p0,
                              ).cycleCardDuesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cycle_id',
                          typedResults: items,
                        ),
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
        bool cycleCardDuesRefs,
        bool budgetCommitmentsRefs,
        bool budgetEventsRefs,
      })
    >;
typedef $$CreditCardsTableCreateCompanionBuilder =
    CreditCardsCompanion Function({
      Value<int> id,
      required String name,
      required int statementDay,
      required int dueDay,
      Value<DateTime> createdAt,
    });
typedef $$CreditCardsTableUpdateCompanionBuilder =
    CreditCardsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> statementDay,
      Value<int> dueDay,
      Value<DateTime> createdAt,
    });

final class $$CreditCardsTableReferences
    extends BaseReferences<_$AppDatabase, $CreditCardsTable, CreditCardRow> {
  $$CreditCardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $RecurringTemplatesTable,
    List<RecurringTemplateRow>
  >
  _recurringTemplatesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.recurringTemplates,
        aliasName: 'credit_cards__id__recurring_templates__card_id',
      );

  $$RecurringTemplatesTableProcessedTableManager get recurringTemplatesRefs {
    final manager = $$RecurringTemplatesTableTableManager(
      $_db,
      $_db.recurringTemplates,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _recurringTemplatesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CycleCardDuesTable, List<CycleCardDueRow>>
  _cycleCardDuesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cycleCardDues,
    aliasName: 'credit_cards__id__cycle_card_dues__card_id',
  );

  $$CycleCardDuesTableProcessedTableManager get cycleCardDuesRefs {
    final manager = $$CycleCardDuesTableTableManager(
      $_db,
      $_db.cycleCardDues,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cycleCardDuesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BudgetCommitmentsTable, List<BudgetCommitmentRow>>
  _budgetCommitmentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.budgetCommitments,
        aliasName: 'credit_cards__id__budget_commitments__card_id',
      );

  $$BudgetCommitmentsTableProcessedTableManager get budgetCommitmentsRefs {
    final manager = $$BudgetCommitmentsTableTableManager(
      $_db,
      $_db.budgetCommitments,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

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
    aliasName: 'credit_cards__id__budget_events__card_id',
  );

  $$BudgetEventsTableProcessedTableManager get budgetEventsRefs {
    final manager = $$BudgetEventsTableTableManager(
      $_db,
      $_db.budgetEvents,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_budgetEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CreditCardsTableFilterComposer
    extends Composer<_$AppDatabase, $CreditCardsTable> {
  $$CreditCardsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get statementDay => $composableBuilder(
    column: $table.statementDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recurringTemplatesRefs(
    Expression<bool> Function($$RecurringTemplatesTableFilterComposer f) f,
  ) {
    final $$RecurringTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recurringTemplates,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.recurringTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cycleCardDuesRefs(
    Expression<bool> Function($$CycleCardDuesTableFilterComposer f) f,
  ) {
    final $$CycleCardDuesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cycleCardDues,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CycleCardDuesTableFilterComposer(
            $db: $db,
            $table: $db.cycleCardDues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> budgetCommitmentsRefs(
    Expression<bool> Function($$BudgetCommitmentsTableFilterComposer f) f,
  ) {
    final $$BudgetCommitmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgetCommitments,
      getReferencedColumn: (t) => t.cardId,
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
      getReferencedColumn: (t) => t.cardId,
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

class $$CreditCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CreditCardsTable> {
  $$CreditCardsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get statementDay => $composableBuilder(
    column: $table.statementDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CreditCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CreditCardsTable> {
  $$CreditCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get statementDay => $composableBuilder(
    column: $table.statementDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> recurringTemplatesRefs<T extends Object>(
    Expression<T> Function($$RecurringTemplatesTableAnnotationComposer a) f,
  ) {
    final $$RecurringTemplatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.recurringTemplates,
          getReferencedColumn: (t) => t.cardId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTemplatesTableAnnotationComposer(
                $db: $db,
                $table: $db.recurringTemplates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> cycleCardDuesRefs<T extends Object>(
    Expression<T> Function($$CycleCardDuesTableAnnotationComposer a) f,
  ) {
    final $$CycleCardDuesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cycleCardDues,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CycleCardDuesTableAnnotationComposer(
            $db: $db,
            $table: $db.cycleCardDues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> budgetCommitmentsRefs<T extends Object>(
    Expression<T> Function($$BudgetCommitmentsTableAnnotationComposer a) f,
  ) {
    final $$BudgetCommitmentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.budgetCommitments,
          getReferencedColumn: (t) => t.cardId,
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
      getReferencedColumn: (t) => t.cardId,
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

class $$CreditCardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CreditCardsTable,
          CreditCardRow,
          $$CreditCardsTableFilterComposer,
          $$CreditCardsTableOrderingComposer,
          $$CreditCardsTableAnnotationComposer,
          $$CreditCardsTableCreateCompanionBuilder,
          $$CreditCardsTableUpdateCompanionBuilder,
          (CreditCardRow, $$CreditCardsTableReferences),
          CreditCardRow,
          PrefetchHooks Function({
            bool recurringTemplatesRefs,
            bool cycleCardDuesRefs,
            bool budgetCommitmentsRefs,
            bool budgetEventsRefs,
          })
        > {
  $$CreditCardsTableTableManager(_$AppDatabase db, $CreditCardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CreditCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CreditCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CreditCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> statementDay = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CreditCardsCompanion(
                id: id,
                name: name,
                statementDay: statementDay,
                dueDay: dueDay,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int statementDay,
                required int dueDay,
                Value<DateTime> createdAt = const Value.absent(),
              }) => CreditCardsCompanion.insert(
                id: id,
                name: name,
                statementDay: statementDay,
                dueDay: dueDay,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CreditCardsTable, CreditCardRow>(table),
                  $$CreditCardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                recurringTemplatesRefs = false,
                cycleCardDuesRefs = false,
                budgetCommitmentsRefs = false,
                budgetEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (recurringTemplatesRefs) db.recurringTemplates,
                    if (cycleCardDuesRefs) db.cycleCardDues,
                    if (budgetCommitmentsRefs) db.budgetCommitments,
                    if (budgetEventsRefs) db.budgetEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (recurringTemplatesRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCardRow,
                          $CreditCardsTable,
                          RecurringTemplateRow,
                          $RecurringTemplatesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._recurringTemplatesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).recurringTemplatesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                      if (cycleCardDuesRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCardRow,
                          $CreditCardsTable,
                          CycleCardDueRow,
                          $CycleCardDuesTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._cycleCardDuesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).cycleCardDuesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                      if (budgetCommitmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCardRow,
                          $CreditCardsTable,
                          BudgetCommitmentRow,
                          $BudgetCommitmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._budgetCommitmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).budgetCommitmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                      if (budgetEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          CreditCardRow,
                          $CreditCardsTable,
                          BudgetEventRow,
                          $BudgetEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CreditCardsTableReferences
                              ._budgetEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CreditCardsTableReferences(
                                db,
                                table,
                                p0,
                              ).budgetEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CreditCardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CreditCardsTable,
      CreditCardRow,
      $$CreditCardsTableFilterComposer,
      $$CreditCardsTableOrderingComposer,
      $$CreditCardsTableAnnotationComposer,
      $$CreditCardsTableCreateCompanionBuilder,
      $$CreditCardsTableUpdateCompanionBuilder,
      (CreditCardRow, $$CreditCardsTableReferences),
      CreditCardRow,
      PrefetchHooks Function({
        bool recurringTemplatesRefs,
        bool cycleCardDuesRefs,
        bool budgetCommitmentsRefs,
        bool budgetEventsRefs,
      })
    >;
typedef $$RecurringTemplatesTableCreateCompanionBuilder =
    RecurringTemplatesCompanion Function({
      Value<int> id,
      required String name,
      required StoredRecurringType type,
      required int amount,
      required int dueDay,
      required DateTime firstDueMonth,
      required DateTime trackedFrom,
      Value<int?> months,
      Value<int> alreadyPaid,
      Value<DateTime?> payoutMonth,
      Value<int?> payoutAmount,
      Value<bool> payoutAlreadyReceived,
      Value<bool> ended,
      Value<String?> externalId,
      Value<int?> cardId,
      Value<DateTime> createdAt,
    });
typedef $$RecurringTemplatesTableUpdateCompanionBuilder =
    RecurringTemplatesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<StoredRecurringType> type,
      Value<int> amount,
      Value<int> dueDay,
      Value<DateTime> firstDueMonth,
      Value<DateTime> trackedFrom,
      Value<int?> months,
      Value<int> alreadyPaid,
      Value<DateTime?> payoutMonth,
      Value<int?> payoutAmount,
      Value<bool> payoutAlreadyReceived,
      Value<bool> ended,
      Value<String?> externalId,
      Value<int?> cardId,
      Value<DateTime> createdAt,
    });

final class $$RecurringTemplatesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $RecurringTemplatesTable,
          RecurringTemplateRow
        > {
  $$RecurringTemplatesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $CreditCardsTable _cardIdTable(_$AppDatabase db) => db.creditCards
      .createAlias('recurring_templates__card_id__credit_cards__id');

  $$CreditCardsTableProcessedTableManager? get cardId {
    final $_column = $_itemColumn<int>('card_id');
    if ($_column == null) return null;
    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StandalonePayoutsTable, List<StandalonePayoutRow>>
  _standalonePayoutsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.standalonePayouts,
        aliasName: 'recurring_templates__id__standalone_payouts__template_id',
      );

  $$StandalonePayoutsTableProcessedTableManager get standalonePayoutsRefs {
    final manager = $$StandalonePayoutsTableTableManager(
      $_db,
      $_db.standalonePayouts,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _standalonePayoutsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ScheduleOverridesTable, List<ScheduleOverrideRow>>
  _scheduleOverridesRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scheduleOverrides,
        aliasName: 'recurring_templates__id__schedule_overrides__template_id',
      );

  $$ScheduleOverridesTableProcessedTableManager get scheduleOverridesRefs {
    final manager = $$ScheduleOverridesTableTableManager(
      $_db,
      $_db.scheduleOverrides,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _scheduleOverridesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BudgetCommitmentsTable, List<BudgetCommitmentRow>>
  _budgetCommitmentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.budgetCommitments,
        aliasName: 'recurring_templates__id__budget_commitments__template_id',
      );

  $$BudgetCommitmentsTableProcessedTableManager get budgetCommitmentsRefs {
    final manager = $$BudgetCommitmentsTableTableManager(
      $_db,
      $_db.budgetCommitments,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<int>('id')!));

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
    aliasName: 'recurring_templates__id__budget_events__template_id',
  );

  $$BudgetEventsTableProcessedTableManager get budgetEventsRefs {
    final manager = $$BudgetEventsTableTableManager(
      $_db,
      $_db.budgetEvents,
    ).filter((f) => f.templateId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_budgetEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RecurringTemplatesTableFilterComposer
    extends Composer<_$AppDatabase, $RecurringTemplatesTable> {
  $$RecurringTemplatesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    StoredRecurringType,
    StoredRecurringType,
    String
  >
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get firstDueMonth => $composableBuilder(
    column: $table.firstDueMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get trackedFrom => $composableBuilder(
    column: $table.trackedFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get months => $composableBuilder(
    column: $table.months,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get alreadyPaid => $composableBuilder(
    column: $table.alreadyPaid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get payoutMonth => $composableBuilder(
    column: $table.payoutMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get payoutAmount => $composableBuilder(
    column: $table.payoutAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get payoutAlreadyReceived => $composableBuilder(
    column: $table.payoutAlreadyReceived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ended => $composableBuilder(
    column: $table.ended,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CreditCardsTableFilterComposer get cardId {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> standalonePayoutsRefs(
    Expression<bool> Function($$StandalonePayoutsTableFilterComposer f) f,
  ) {
    final $$StandalonePayoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.standalonePayouts,
      getReferencedColumn: (t) => t.templateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StandalonePayoutsTableFilterComposer(
            $db: $db,
            $table: $db.standalonePayouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> scheduleOverridesRefs(
    Expression<bool> Function($$ScheduleOverridesTableFilterComposer f) f,
  ) {
    final $$ScheduleOverridesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scheduleOverrides,
      getReferencedColumn: (t) => t.templateId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScheduleOverridesTableFilterComposer(
            $db: $db,
            $table: $db.scheduleOverrides,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> budgetCommitmentsRefs(
    Expression<bool> Function($$BudgetCommitmentsTableFilterComposer f) f,
  ) {
    final $$BudgetCommitmentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.budgetCommitments,
      getReferencedColumn: (t) => t.templateId,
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
      getReferencedColumn: (t) => t.templateId,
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

class $$RecurringTemplatesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecurringTemplatesTable> {
  $$RecurringTemplatesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDay => $composableBuilder(
    column: $table.dueDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get firstDueMonth => $composableBuilder(
    column: $table.firstDueMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get trackedFrom => $composableBuilder(
    column: $table.trackedFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get months => $composableBuilder(
    column: $table.months,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get alreadyPaid => $composableBuilder(
    column: $table.alreadyPaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get payoutMonth => $composableBuilder(
    column: $table.payoutMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get payoutAmount => $composableBuilder(
    column: $table.payoutAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get payoutAlreadyReceived => $composableBuilder(
    column: $table.payoutAlreadyReceived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ended => $composableBuilder(
    column: $table.ended,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CreditCardsTableOrderingComposer get cardId {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecurringTemplatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecurringTemplatesTable> {
  $$RecurringTemplatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StoredRecurringType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<int> get dueDay =>
      $composableBuilder(column: $table.dueDay, builder: (column) => column);

  GeneratedColumn<DateTime> get firstDueMonth => $composableBuilder(
    column: $table.firstDueMonth,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get trackedFrom => $composableBuilder(
    column: $table.trackedFrom,
    builder: (column) => column,
  );

  GeneratedColumn<int> get months =>
      $composableBuilder(column: $table.months, builder: (column) => column);

  GeneratedColumn<int> get alreadyPaid => $composableBuilder(
    column: $table.alreadyPaid,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get payoutMonth => $composableBuilder(
    column: $table.payoutMonth,
    builder: (column) => column,
  );

  GeneratedColumn<int> get payoutAmount => $composableBuilder(
    column: $table.payoutAmount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get payoutAlreadyReceived => $composableBuilder(
    column: $table.payoutAlreadyReceived,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ended =>
      $composableBuilder(column: $table.ended, builder: (column) => column);

  GeneratedColumn<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$CreditCardsTableAnnotationComposer get cardId {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> standalonePayoutsRefs<T extends Object>(
    Expression<T> Function($$StandalonePayoutsTableAnnotationComposer a) f,
  ) {
    final $$StandalonePayoutsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.standalonePayouts,
          getReferencedColumn: (t) => t.templateId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StandalonePayoutsTableAnnotationComposer(
                $db: $db,
                $table: $db.standalonePayouts,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> scheduleOverridesRefs<T extends Object>(
    Expression<T> Function($$ScheduleOverridesTableAnnotationComposer a) f,
  ) {
    final $$ScheduleOverridesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scheduleOverrides,
          getReferencedColumn: (t) => t.templateId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScheduleOverridesTableAnnotationComposer(
                $db: $db,
                $table: $db.scheduleOverrides,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> budgetCommitmentsRefs<T extends Object>(
    Expression<T> Function($$BudgetCommitmentsTableAnnotationComposer a) f,
  ) {
    final $$BudgetCommitmentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.budgetCommitments,
          getReferencedColumn: (t) => t.templateId,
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
      getReferencedColumn: (t) => t.templateId,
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

class $$RecurringTemplatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecurringTemplatesTable,
          RecurringTemplateRow,
          $$RecurringTemplatesTableFilterComposer,
          $$RecurringTemplatesTableOrderingComposer,
          $$RecurringTemplatesTableAnnotationComposer,
          $$RecurringTemplatesTableCreateCompanionBuilder,
          $$RecurringTemplatesTableUpdateCompanionBuilder,
          (RecurringTemplateRow, $$RecurringTemplatesTableReferences),
          RecurringTemplateRow,
          PrefetchHooks Function({
            bool cardId,
            bool standalonePayoutsRefs,
            bool scheduleOverridesRefs,
            bool budgetCommitmentsRefs,
            bool budgetEventsRefs,
          })
        > {
  $$RecurringTemplatesTableTableManager(
    _$AppDatabase db,
    $RecurringTemplatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecurringTemplatesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecurringTemplatesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecurringTemplatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<StoredRecurringType> type = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> dueDay = const Value.absent(),
                Value<DateTime> firstDueMonth = const Value.absent(),
                Value<DateTime> trackedFrom = const Value.absent(),
                Value<int?> months = const Value.absent(),
                Value<int> alreadyPaid = const Value.absent(),
                Value<DateTime?> payoutMonth = const Value.absent(),
                Value<int?> payoutAmount = const Value.absent(),
                Value<bool> payoutAlreadyReceived = const Value.absent(),
                Value<bool> ended = const Value.absent(),
                Value<String?> externalId = const Value.absent(),
                Value<int?> cardId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RecurringTemplatesCompanion(
                id: id,
                name: name,
                type: type,
                amount: amount,
                dueDay: dueDay,
                firstDueMonth: firstDueMonth,
                trackedFrom: trackedFrom,
                months: months,
                alreadyPaid: alreadyPaid,
                payoutMonth: payoutMonth,
                payoutAmount: payoutAmount,
                payoutAlreadyReceived: payoutAlreadyReceived,
                ended: ended,
                externalId: externalId,
                cardId: cardId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required StoredRecurringType type,
                required int amount,
                required int dueDay,
                required DateTime firstDueMonth,
                required DateTime trackedFrom,
                Value<int?> months = const Value.absent(),
                Value<int> alreadyPaid = const Value.absent(),
                Value<DateTime?> payoutMonth = const Value.absent(),
                Value<int?> payoutAmount = const Value.absent(),
                Value<bool> payoutAlreadyReceived = const Value.absent(),
                Value<bool> ended = const Value.absent(),
                Value<String?> externalId = const Value.absent(),
                Value<int?> cardId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => RecurringTemplatesCompanion.insert(
                id: id,
                name: name,
                type: type,
                amount: amount,
                dueDay: dueDay,
                firstDueMonth: firstDueMonth,
                trackedFrom: trackedFrom,
                months: months,
                alreadyPaid: alreadyPaid,
                payoutMonth: payoutMonth,
                payoutAmount: payoutAmount,
                payoutAlreadyReceived: payoutAlreadyReceived,
                ended: ended,
                externalId: externalId,
                cardId: cardId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecurringTemplatesTable, RecurringTemplateRow>(
                    table,
                  ),
                  $$RecurringTemplatesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cardId = false,
                standalonePayoutsRefs = false,
                scheduleOverridesRefs = false,
                budgetCommitmentsRefs = false,
                budgetEventsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (standalonePayoutsRefs) db.standalonePayouts,
                    if (scheduleOverridesRefs) db.scheduleOverrides,
                    if (budgetCommitmentsRefs) db.budgetCommitments,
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
                        if (cardId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cardId,
                            referencedTable: $$RecurringTemplatesTableReferences
                                ._cardIdTable(db),
                            referencedColumn:
                                $$RecurringTemplatesTableReferences
                                    ._cardIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (standalonePayoutsRefs)
                        await $_getPrefetchedDataByColumns<
                          RecurringTemplateRow,
                          $RecurringTemplatesTable,
                          StandalonePayoutRow,
                          $StandalonePayoutsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecurringTemplatesTableReferences
                              ._standalonePayoutsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecurringTemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).standalonePayoutsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template_id',
                          typedResults: items,
                        ),
                      if (scheduleOverridesRefs)
                        await $_getPrefetchedDataByColumns<
                          RecurringTemplateRow,
                          $RecurringTemplatesTable,
                          ScheduleOverrideRow,
                          $ScheduleOverridesTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecurringTemplatesTableReferences
                              ._scheduleOverridesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecurringTemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).scheduleOverridesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template_id',
                          typedResults: items,
                        ),
                      if (budgetCommitmentsRefs)
                        await $_getPrefetchedDataByColumns<
                          RecurringTemplateRow,
                          $RecurringTemplatesTable,
                          BudgetCommitmentRow,
                          $BudgetCommitmentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecurringTemplatesTableReferences
                              ._budgetCommitmentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecurringTemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).budgetCommitmentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'template_id',
                          typedResults: items,
                        ),
                      if (budgetEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          RecurringTemplateRow,
                          $RecurringTemplatesTable,
                          BudgetEventRow,
                          $BudgetEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RecurringTemplatesTableReferences
                              ._budgetEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RecurringTemplatesTableReferences(
                                db,
                                table,
                                p0,
                              ).budgetEventsRefs,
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

typedef $$RecurringTemplatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecurringTemplatesTable,
      RecurringTemplateRow,
      $$RecurringTemplatesTableFilterComposer,
      $$RecurringTemplatesTableOrderingComposer,
      $$RecurringTemplatesTableAnnotationComposer,
      $$RecurringTemplatesTableCreateCompanionBuilder,
      $$RecurringTemplatesTableUpdateCompanionBuilder,
      (RecurringTemplateRow, $$RecurringTemplatesTableReferences),
      RecurringTemplateRow,
      PrefetchHooks Function({
        bool cardId,
        bool standalonePayoutsRefs,
        bool scheduleOverridesRefs,
        bool budgetCommitmentsRefs,
        bool budgetEventsRefs,
      })
    >;
typedef $$StandalonePayoutsTableCreateCompanionBuilder =
    StandalonePayoutsCompanion Function({
      Value<int> id,
      required String name,
      required int amount,
      required DateTime date,
      Value<bool> handledBefore,
      Value<String?> externalId,
      Value<int?> templateId,
      Value<DateTime> createdAt,
    });
typedef $$StandalonePayoutsTableUpdateCompanionBuilder =
    StandalonePayoutsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<int> amount,
      Value<DateTime> date,
      Value<bool> handledBefore,
      Value<String?> externalId,
      Value<int?> templateId,
      Value<DateTime> createdAt,
    });

final class $$StandalonePayoutsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $StandalonePayoutsTable,
          StandalonePayoutRow
        > {
  $$StandalonePayoutsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecurringTemplatesTable _templateIdTable(_$AppDatabase db) => db
      .recurringTemplates
      .createAlias('standalone_payouts__template_id__recurring_templates__id');

  $$RecurringTemplatesTableProcessedTableManager? get templateId {
    final $_column = $_itemColumn<int>('template_id');
    if ($_column == null) return null;
    final manager = $$RecurringTemplatesTableTableManager(
      $_db,
      $_db.recurringTemplates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$BudgetEventsTable, List<BudgetEventRow>>
  _budgetEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.budgetEvents,
    aliasName: 'standalone_payouts__id__budget_events__payout_id',
  );

  $$BudgetEventsTableProcessedTableManager get budgetEventsRefs {
    final manager = $$BudgetEventsTableTableManager(
      $_db,
      $_db.budgetEvents,
    ).filter((f) => f.payoutId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_budgetEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$StandalonePayoutsTableFilterComposer
    extends Composer<_$AppDatabase, $StandalonePayoutsTable> {
  $$StandalonePayoutsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get handledBefore => $composableBuilder(
    column: $table.handledBefore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$RecurringTemplatesTableFilterComposer get templateId {
    final $$RecurringTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.recurringTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.recurringTemplates,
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
      getReferencedColumn: (t) => t.payoutId,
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

class $$StandalonePayoutsTableOrderingComposer
    extends Composer<_$AppDatabase, $StandalonePayoutsTable> {
  $$StandalonePayoutsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get handledBefore => $composableBuilder(
    column: $table.handledBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecurringTemplatesTableOrderingComposer get templateId {
    final $$RecurringTemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.recurringTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringTemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.recurringTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StandalonePayoutsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StandalonePayoutsTable> {
  $$StandalonePayoutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<bool> get handledBefore => $composableBuilder(
    column: $table.handledBefore,
    builder: (column) => column,
  );

  GeneratedColumn<String> get externalId => $composableBuilder(
    column: $table.externalId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$RecurringTemplatesTableAnnotationComposer get templateId {
    final $$RecurringTemplatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.templateId,
          referencedTable: $db.recurringTemplates,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTemplatesTableAnnotationComposer(
                $db: $db,
                $table: $db.recurringTemplates,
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
      getReferencedColumn: (t) => t.payoutId,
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

class $$StandalonePayoutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StandalonePayoutsTable,
          StandalonePayoutRow,
          $$StandalonePayoutsTableFilterComposer,
          $$StandalonePayoutsTableOrderingComposer,
          $$StandalonePayoutsTableAnnotationComposer,
          $$StandalonePayoutsTableCreateCompanionBuilder,
          $$StandalonePayoutsTableUpdateCompanionBuilder,
          (StandalonePayoutRow, $$StandalonePayoutsTableReferences),
          StandalonePayoutRow,
          PrefetchHooks Function({bool templateId, bool budgetEventsRefs})
        > {
  $$StandalonePayoutsTableTableManager(
    _$AppDatabase db,
    $StandalonePayoutsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StandalonePayoutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StandalonePayoutsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StandalonePayoutsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<bool> handledBefore = const Value.absent(),
                Value<String?> externalId = const Value.absent(),
                Value<int?> templateId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StandalonePayoutsCompanion(
                id: id,
                name: name,
                amount: amount,
                date: date,
                handledBefore: handledBefore,
                externalId: externalId,
                templateId: templateId,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required int amount,
                required DateTime date,
                Value<bool> handledBefore = const Value.absent(),
                Value<String?> externalId = const Value.absent(),
                Value<int?> templateId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => StandalonePayoutsCompanion.insert(
                id: id,
                name: name,
                amount: amount,
                date: date,
                handledBefore: handledBefore,
                externalId: externalId,
                templateId: templateId,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StandalonePayoutsTable, StandalonePayoutRow>(
                    table,
                  ),
                  $$StandalonePayoutsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({templateId = false, budgetEventsRefs = false}) {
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
                        if (templateId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.templateId,
                            referencedTable: $$StandalonePayoutsTableReferences
                                ._templateIdTable(db),
                            referencedColumn: $$StandalonePayoutsTableReferences
                                ._templateIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (budgetEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          StandalonePayoutRow,
                          $StandalonePayoutsTable,
                          BudgetEventRow,
                          $BudgetEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$StandalonePayoutsTableReferences
                              ._budgetEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$StandalonePayoutsTableReferences(
                                db,
                                table,
                                p0,
                              ).budgetEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'payout_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$StandalonePayoutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StandalonePayoutsTable,
      StandalonePayoutRow,
      $$StandalonePayoutsTableFilterComposer,
      $$StandalonePayoutsTableOrderingComposer,
      $$StandalonePayoutsTableAnnotationComposer,
      $$StandalonePayoutsTableCreateCompanionBuilder,
      $$StandalonePayoutsTableUpdateCompanionBuilder,
      (StandalonePayoutRow, $$StandalonePayoutsTableReferences),
      StandalonePayoutRow,
      PrefetchHooks Function({bool templateId, bool budgetEventsRefs})
    >;
typedef $$ScheduleOverridesTableCreateCompanionBuilder =
    ScheduleOverridesCompanion Function({
      required int templateId,
      required DateTime slot,
      Value<int?> amount,
      Value<DateTime?> dueDate,
      Value<int> rowid,
    });
typedef $$ScheduleOverridesTableUpdateCompanionBuilder =
    ScheduleOverridesCompanion Function({
      Value<int> templateId,
      Value<DateTime> slot,
      Value<int?> amount,
      Value<DateTime?> dueDate,
      Value<int> rowid,
    });

final class $$ScheduleOverridesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ScheduleOverridesTable,
          ScheduleOverrideRow
        > {
  $$ScheduleOverridesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $RecurringTemplatesTable _templateIdTable(_$AppDatabase db) => db
      .recurringTemplates
      .createAlias('schedule_overrides__template_id__recurring_templates__id');

  $$RecurringTemplatesTableProcessedTableManager get templateId {
    final $_column = $_itemColumn<int>('template_id')!;

    final manager = $$RecurringTemplatesTableTableManager(
      $_db,
      $_db.recurringTemplates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScheduleOverridesTableFilterComposer
    extends Composer<_$AppDatabase, $ScheduleOverridesTable> {
  $$ScheduleOverridesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  $$RecurringTemplatesTableFilterComposer get templateId {
    final $$RecurringTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.recurringTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.recurringTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleOverridesTableOrderingComposer
    extends Composer<_$AppDatabase, $ScheduleOverridesTable> {
  $$ScheduleOverridesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  $$RecurringTemplatesTableOrderingComposer get templateId {
    final $$RecurringTemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.recurringTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringTemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.recurringTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScheduleOverridesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScheduleOverridesTable> {
  $$ScheduleOverridesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  $$RecurringTemplatesTableAnnotationComposer get templateId {
    final $$RecurringTemplatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.templateId,
          referencedTable: $db.recurringTemplates,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTemplatesTableAnnotationComposer(
                $db: $db,
                $table: $db.recurringTemplates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ScheduleOverridesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScheduleOverridesTable,
          ScheduleOverrideRow,
          $$ScheduleOverridesTableFilterComposer,
          $$ScheduleOverridesTableOrderingComposer,
          $$ScheduleOverridesTableAnnotationComposer,
          $$ScheduleOverridesTableCreateCompanionBuilder,
          $$ScheduleOverridesTableUpdateCompanionBuilder,
          (ScheduleOverrideRow, $$ScheduleOverridesTableReferences),
          ScheduleOverrideRow,
          PrefetchHooks Function({bool templateId})
        > {
  $$ScheduleOverridesTableTableManager(
    _$AppDatabase db,
    $ScheduleOverridesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScheduleOverridesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScheduleOverridesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScheduleOverridesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> templateId = const Value.absent(),
                Value<DateTime> slot = const Value.absent(),
                Value<int?> amount = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScheduleOverridesCompanion(
                templateId: templateId,
                slot: slot,
                amount: amount,
                dueDate: dueDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int templateId,
                required DateTime slot,
                Value<int?> amount = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScheduleOverridesCompanion.insert(
                templateId: templateId,
                slot: slot,
                amount: amount,
                dueDate: dueDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScheduleOverridesTable, ScheduleOverrideRow>(
                    table,
                  ),
                  $$ScheduleOverridesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({templateId = false}) {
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
                    if (templateId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.templateId,
                        referencedTable: $$ScheduleOverridesTableReferences
                            ._templateIdTable(db),
                        referencedColumn: $$ScheduleOverridesTableReferences
                            ._templateIdTable(db)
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

typedef $$ScheduleOverridesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScheduleOverridesTable,
      ScheduleOverrideRow,
      $$ScheduleOverridesTableFilterComposer,
      $$ScheduleOverridesTableOrderingComposer,
      $$ScheduleOverridesTableAnnotationComposer,
      $$ScheduleOverridesTableCreateCompanionBuilder,
      $$ScheduleOverridesTableUpdateCompanionBuilder,
      (ScheduleOverrideRow, $$ScheduleOverridesTableReferences),
      ScheduleOverrideRow,
      PrefetchHooks Function({bool templateId})
    >;
typedef $$ExpenseCategoriesTableCreateCompanionBuilder =
    ExpenseCategoriesCompanion Function({
      Value<int> id,
      Value<String?> preset,
      Value<String?> name,
      Value<int?> usualAmount,
      Value<int> position,
      Value<bool> archived,
    });
typedef $$ExpenseCategoriesTableUpdateCompanionBuilder =
    ExpenseCategoriesCompanion Function({
      Value<int> id,
      Value<String?> preset,
      Value<String?> name,
      Value<int?> usualAmount,
      Value<int> position,
      Value<bool> archived,
    });

final class $$ExpenseCategoriesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategoryRow
        > {
  $$ExpenseCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$CategoryRemindersTable, List<CategoryReminderRow>>
  _categoryRemindersRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.categoryReminders,
        aliasName: 'expense_categories__id__category_reminders__category_id',
      );

  $$CategoryRemindersTableProcessedTableManager get categoryRemindersRefs {
    final manager = $$CategoryRemindersTableTableManager(
      $_db,
      $_db.categoryReminders,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _categoryRemindersRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BudgetEventsTable, List<BudgetEventRow>>
  _budgetEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.budgetEvents,
    aliasName: 'expense_categories__id__budget_events__category_id',
  );

  $$BudgetEventsTableProcessedTableManager get budgetEventsRefs {
    final manager = $$BudgetEventsTableTableManager(
      $_db,
      $_db.budgetEvents,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_budgetEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ExpenseCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableFilterComposer({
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

  ColumnFilters<String> get preset => $composableBuilder(
    column: $table.preset,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usualAmount => $composableBuilder(
    column: $table.usualAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> categoryRemindersRefs(
    Expression<bool> Function($$CategoryRemindersTableFilterComposer f) f,
  ) {
    final $$CategoryRemindersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.categoryReminders,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CategoryRemindersTableFilterComposer(
            $db: $db,
            $table: $db.categoryReminders,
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
      getReferencedColumn: (t) => t.categoryId,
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

class $$ExpenseCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableOrderingComposer({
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

  ColumnOrderings<String> get preset => $composableBuilder(
    column: $table.preset,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usualAmount => $composableBuilder(
    column: $table.usualAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExpenseCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get preset =>
      $composableBuilder(column: $table.preset, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get usualAmount => $composableBuilder(
    column: $table.usualAmount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  Expression<T> categoryRemindersRefs<T extends Object>(
    Expression<T> Function($$CategoryRemindersTableAnnotationComposer a) f,
  ) {
    final $$CategoryRemindersTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.categoryReminders,
          getReferencedColumn: (t) => t.categoryId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$CategoryRemindersTableAnnotationComposer(
                $db: $db,
                $table: $db.categoryReminders,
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
      getReferencedColumn: (t) => t.categoryId,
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

class $$ExpenseCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExpenseCategoriesTable,
          ExpenseCategoryRow,
          $$ExpenseCategoriesTableFilterComposer,
          $$ExpenseCategoriesTableOrderingComposer,
          $$ExpenseCategoriesTableAnnotationComposer,
          $$ExpenseCategoriesTableCreateCompanionBuilder,
          $$ExpenseCategoriesTableUpdateCompanionBuilder,
          (ExpenseCategoryRow, $$ExpenseCategoriesTableReferences),
          ExpenseCategoryRow,
          PrefetchHooks Function({
            bool categoryRemindersRefs,
            bool budgetEventsRefs,
          })
        > {
  $$ExpenseCategoriesTableTableManager(
    _$AppDatabase db,
    $ExpenseCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseCategoriesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> preset = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<int?> usualAmount = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<bool> archived = const Value.absent(),
              }) => ExpenseCategoriesCompanion(
                id: id,
                preset: preset,
                name: name,
                usualAmount: usualAmount,
                position: position,
                archived: archived,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> preset = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<int?> usualAmount = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<bool> archived = const Value.absent(),
              }) => ExpenseCategoriesCompanion.insert(
                id: id,
                preset: preset,
                name: name,
                usualAmount: usualAmount,
                position: position,
                archived: archived,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExpenseCategoriesTable, ExpenseCategoryRow>(
                    table,
                  ),
                  $$ExpenseCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({categoryRemindersRefs = false, budgetEventsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (categoryRemindersRefs) db.categoryReminders,
                    if (budgetEventsRefs) db.budgetEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (categoryRemindersRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpenseCategoryRow,
                          $ExpenseCategoriesTable,
                          CategoryReminderRow,
                          $CategoryRemindersTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpenseCategoriesTableReferences
                              ._categoryRemindersRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpenseCategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).categoryRemindersRefs,
                          currentColumn: 'id',
                          referencedColumn: 'category_id',
                          typedResults: items,
                        ),
                      if (budgetEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          ExpenseCategoryRow,
                          $ExpenseCategoriesTable,
                          BudgetEventRow,
                          $BudgetEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ExpenseCategoriesTableReferences
                              ._budgetEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ExpenseCategoriesTableReferences(
                                db,
                                table,
                                p0,
                              ).budgetEventsRefs,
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

typedef $$ExpenseCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExpenseCategoriesTable,
      ExpenseCategoryRow,
      $$ExpenseCategoriesTableFilterComposer,
      $$ExpenseCategoriesTableOrderingComposer,
      $$ExpenseCategoriesTableAnnotationComposer,
      $$ExpenseCategoriesTableCreateCompanionBuilder,
      $$ExpenseCategoriesTableUpdateCompanionBuilder,
      (ExpenseCategoryRow, $$ExpenseCategoriesTableReferences),
      ExpenseCategoryRow,
      PrefetchHooks Function({
        bool categoryRemindersRefs,
        bool budgetEventsRefs,
      })
    >;
typedef $$CategoryRemindersTableCreateCompanionBuilder =
    CategoryRemindersCompanion Function({
      Value<int> id,
      required int categoryId,
      required int minuteOfDay,
      required int weekdays,
    });
typedef $$CategoryRemindersTableUpdateCompanionBuilder =
    CategoryRemindersCompanion Function({
      Value<int> id,
      Value<int> categoryId,
      Value<int> minuteOfDay,
      Value<int> weekdays,
    });

final class $$CategoryRemindersTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $CategoryRemindersTable,
          CategoryReminderRow
        > {
  $$CategoryRemindersTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ExpenseCategoriesTable _categoryIdTable(_$AppDatabase db) => db
      .expenseCategories
      .createAlias('category_reminders__category_id__expense_categories__id');

  $$ExpenseCategoriesTableProcessedTableManager get categoryId {
    final $_column = $_itemColumn<int>('category_id')!;

    final manager = $$ExpenseCategoriesTableTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CategoryRemindersTableFilterComposer
    extends Composer<_$AppDatabase, $CategoryRemindersTable> {
  $$CategoryRemindersTableFilterComposer({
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

  ColumnFilters<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnFilters(column),
  );

  $$ExpenseCategoriesTableFilterComposer get categoryId {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryRemindersTableOrderingComposer
    extends Composer<_$AppDatabase, $CategoryRemindersTable> {
  $$CategoryRemindersTableOrderingComposer({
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

  ColumnOrderings<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weekdays => $composableBuilder(
    column: $table.weekdays,
    builder: (column) => ColumnOrderings(column),
  );

  $$ExpenseCategoriesTableOrderingComposer get categoryId {
    final $$ExpenseCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.expenseCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CategoryRemindersTableAnnotationComposer
    extends Composer<_$AppDatabase, $CategoryRemindersTable> {
  $$CategoryRemindersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get minuteOfDay => $composableBuilder(
    column: $table.minuteOfDay,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weekdays =>
      $composableBuilder(column: $table.weekdays, builder: (column) => column);

  $$ExpenseCategoriesTableAnnotationComposer get categoryId {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.expenseCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseCategories,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$CategoryRemindersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CategoryRemindersTable,
          CategoryReminderRow,
          $$CategoryRemindersTableFilterComposer,
          $$CategoryRemindersTableOrderingComposer,
          $$CategoryRemindersTableAnnotationComposer,
          $$CategoryRemindersTableCreateCompanionBuilder,
          $$CategoryRemindersTableUpdateCompanionBuilder,
          (CategoryReminderRow, $$CategoryRemindersTableReferences),
          CategoryReminderRow,
          PrefetchHooks Function({bool categoryId})
        > {
  $$CategoryRemindersTableTableManager(
    _$AppDatabase db,
    $CategoryRemindersTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CategoryRemindersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CategoryRemindersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CategoryRemindersTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> categoryId = const Value.absent(),
                Value<int> minuteOfDay = const Value.absent(),
                Value<int> weekdays = const Value.absent(),
              }) => CategoryRemindersCompanion(
                id: id,
                categoryId: categoryId,
                minuteOfDay: minuteOfDay,
                weekdays: weekdays,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int categoryId,
                required int minuteOfDay,
                required int weekdays,
              }) => CategoryRemindersCompanion.insert(
                id: id,
                categoryId: categoryId,
                minuteOfDay: minuteOfDay,
                weekdays: weekdays,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CategoryRemindersTable, CategoryReminderRow>(
                    table,
                  ),
                  $$CategoryRemindersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({categoryId = false}) {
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
                    if (categoryId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.categoryId,
                        referencedTable: $$CategoryRemindersTableReferences
                            ._categoryIdTable(db),
                        referencedColumn: $$CategoryRemindersTableReferences
                            ._categoryIdTable(db)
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

typedef $$CategoryRemindersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CategoryRemindersTable,
      CategoryReminderRow,
      $$CategoryRemindersTableFilterComposer,
      $$CategoryRemindersTableOrderingComposer,
      $$CategoryRemindersTableAnnotationComposer,
      $$CategoryRemindersTableCreateCompanionBuilder,
      $$CategoryRemindersTableUpdateCompanionBuilder,
      (CategoryReminderRow, $$CategoryRemindersTableReferences),
      CategoryReminderRow,
      PrefetchHooks Function({bool categoryId})
    >;
typedef $$CycleCardDuesTableCreateCompanionBuilder =
    CycleCardDuesCompanion Function({
      required int cycleId,
      required int cardId,
      required int amount,
      Value<int> rowid,
    });
typedef $$CycleCardDuesTableUpdateCompanionBuilder =
    CycleCardDuesCompanion Function({
      Value<int> cycleId,
      Value<int> cardId,
      Value<int> amount,
      Value<int> rowid,
    });

final class $$CycleCardDuesTableReferences
    extends
        BaseReferences<_$AppDatabase, $CycleCardDuesTable, CycleCardDueRow> {
  $$CycleCardDuesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BudgetCyclesTable _cycleIdTable(_$AppDatabase db) => db.budgetCycles
      .createAlias('cycle_card_dues__cycle_id__budget_cycles__id');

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

  static $CreditCardsTable _cardIdTable(_$AppDatabase db) =>
      db.creditCards.createAlias('cycle_card_dues__card_id__credit_cards__id');

  $$CreditCardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CycleCardDuesTableFilterComposer
    extends Composer<_$AppDatabase, $CycleCardDuesTable> {
  $$CycleCardDuesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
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

  $$CreditCardsTableFilterComposer get cardId {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CycleCardDuesTableOrderingComposer
    extends Composer<_$AppDatabase, $CycleCardDuesTable> {
  $$CycleCardDuesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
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

  $$CreditCardsTableOrderingComposer get cardId {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CycleCardDuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CycleCardDuesTable> {
  $$CycleCardDuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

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

  $$CreditCardsTableAnnotationComposer get cardId {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CycleCardDuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CycleCardDuesTable,
          CycleCardDueRow,
          $$CycleCardDuesTableFilterComposer,
          $$CycleCardDuesTableOrderingComposer,
          $$CycleCardDuesTableAnnotationComposer,
          $$CycleCardDuesTableCreateCompanionBuilder,
          $$CycleCardDuesTableUpdateCompanionBuilder,
          (CycleCardDueRow, $$CycleCardDuesTableReferences),
          CycleCardDueRow,
          PrefetchHooks Function({bool cycleId, bool cardId})
        > {
  $$CycleCardDuesTableTableManager(_$AppDatabase db, $CycleCardDuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CycleCardDuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CycleCardDuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CycleCardDuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> cycleId = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CycleCardDuesCompanion(
                cycleId: cycleId,
                cardId: cardId,
                amount: amount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int cycleId,
                required int cardId,
                required int amount,
                Value<int> rowid = const Value.absent(),
              }) => CycleCardDuesCompanion.insert(
                cycleId: cycleId,
                cardId: cardId,
                amount: amount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CycleCardDuesTable, CycleCardDueRow>(table),
                  $$CycleCardDuesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cycleId = false, cardId = false}) {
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
                        referencedTable: $$CycleCardDuesTableReferences
                            ._cycleIdTable(db),
                        referencedColumn: $$CycleCardDuesTableReferences
                            ._cycleIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$CycleCardDuesTableReferences
                            ._cardIdTable(db),
                        referencedColumn: $$CycleCardDuesTableReferences
                            ._cardIdTable(db)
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

typedef $$CycleCardDuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CycleCardDuesTable,
      CycleCardDueRow,
      $$CycleCardDuesTableFilterComposer,
      $$CycleCardDuesTableOrderingComposer,
      $$CycleCardDuesTableAnnotationComposer,
      $$CycleCardDuesTableCreateCompanionBuilder,
      $$CycleCardDuesTableUpdateCompanionBuilder,
      (CycleCardDueRow, $$CycleCardDuesTableReferences),
      CycleCardDueRow,
      PrefetchHooks Function({bool cycleId, bool cardId})
    >;
typedef $$BudgetCommitmentsTableCreateCompanionBuilder =
    BudgetCommitmentsCompanion Function({
      Value<int> id,
      required int cycleId,
      required String title,
      required int amount,
      Value<bool> fromStart,
      Value<int?> carriedFromId,
      Value<int?> templateId,
      Value<DateTime?> dueDate,
      Value<int?> sequence,
      Value<int?> sequenceTotal,
      Value<bool> skipped,
      Value<int?> cardId,
      Value<DateTime?> slot,
      Value<bool> moved,
    });
typedef $$BudgetCommitmentsTableUpdateCompanionBuilder =
    BudgetCommitmentsCompanion Function({
      Value<int> id,
      Value<int> cycleId,
      Value<String> title,
      Value<int> amount,
      Value<bool> fromStart,
      Value<int?> carriedFromId,
      Value<int?> templateId,
      Value<DateTime?> dueDate,
      Value<int?> sequence,
      Value<int?> sequenceTotal,
      Value<bool> skipped,
      Value<int?> cardId,
      Value<DateTime?> slot,
      Value<bool> moved,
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

  static $RecurringTemplatesTable _templateIdTable(_$AppDatabase db) => db
      .recurringTemplates
      .createAlias('budget_commitments__template_id__recurring_templates__id');

  $$RecurringTemplatesTableProcessedTableManager? get templateId {
    final $_column = $_itemColumn<int>('template_id');
    if ($_column == null) return null;
    final manager = $$RecurringTemplatesTableTableManager(
      $_db,
      $_db.recurringTemplates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CreditCardsTable _cardIdTable(_$AppDatabase db) => db.creditCards
      .createAlias('budget_commitments__card_id__credit_cards__id');

  $$CreditCardsTableProcessedTableManager? get cardId {
    final $_column = $_itemColumn<int>('card_id');
    if ($_column == null) return null;
    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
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

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequenceTotal => $composableBuilder(
    column: $table.sequenceTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get moved => $composableBuilder(
    column: $table.moved,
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

  $$RecurringTemplatesTableFilterComposer get templateId {
    final $$RecurringTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.recurringTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.recurringTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CreditCardsTableFilterComposer get cardId {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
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

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequenceTotal => $composableBuilder(
    column: $table.sequenceTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get skipped => $composableBuilder(
    column: $table.skipped,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get slot => $composableBuilder(
    column: $table.slot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get moved => $composableBuilder(
    column: $table.moved,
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

  $$RecurringTemplatesTableOrderingComposer get templateId {
    final $$RecurringTemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.recurringTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringTemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.recurringTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CreditCardsTableOrderingComposer get cardId {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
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

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<int> get sequenceTotal => $composableBuilder(
    column: $table.sequenceTotal,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get skipped =>
      $composableBuilder(column: $table.skipped, builder: (column) => column);

  GeneratedColumn<DateTime> get slot =>
      $composableBuilder(column: $table.slot, builder: (column) => column);

  GeneratedColumn<bool> get moved =>
      $composableBuilder(column: $table.moved, builder: (column) => column);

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

  $$RecurringTemplatesTableAnnotationComposer get templateId {
    final $$RecurringTemplatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.templateId,
          referencedTable: $db.recurringTemplates,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTemplatesTableAnnotationComposer(
                $db: $db,
                $table: $db.recurringTemplates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$CreditCardsTableAnnotationComposer get cardId {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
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
            bool templateId,
            bool cardId,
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
                Value<int?> templateId = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<int?> sequence = const Value.absent(),
                Value<int?> sequenceTotal = const Value.absent(),
                Value<bool> skipped = const Value.absent(),
                Value<int?> cardId = const Value.absent(),
                Value<DateTime?> slot = const Value.absent(),
                Value<bool> moved = const Value.absent(),
              }) => BudgetCommitmentsCompanion(
                id: id,
                cycleId: cycleId,
                title: title,
                amount: amount,
                fromStart: fromStart,
                carriedFromId: carriedFromId,
                templateId: templateId,
                dueDate: dueDate,
                sequence: sequence,
                sequenceTotal: sequenceTotal,
                skipped: skipped,
                cardId: cardId,
                slot: slot,
                moved: moved,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cycleId,
                required String title,
                required int amount,
                Value<bool> fromStart = const Value.absent(),
                Value<int?> carriedFromId = const Value.absent(),
                Value<int?> templateId = const Value.absent(),
                Value<DateTime?> dueDate = const Value.absent(),
                Value<int?> sequence = const Value.absent(),
                Value<int?> sequenceTotal = const Value.absent(),
                Value<bool> skipped = const Value.absent(),
                Value<int?> cardId = const Value.absent(),
                Value<DateTime?> slot = const Value.absent(),
                Value<bool> moved = const Value.absent(),
              }) => BudgetCommitmentsCompanion.insert(
                id: id,
                cycleId: cycleId,
                title: title,
                amount: amount,
                fromStart: fromStart,
                carriedFromId: carriedFromId,
                templateId: templateId,
                dueDate: dueDate,
                sequence: sequence,
                sequenceTotal: sequenceTotal,
                skipped: skipped,
                cardId: cardId,
                slot: slot,
                moved: moved,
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
                templateId = false,
                cardId = false,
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
                        if (templateId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.templateId,
                            referencedTable: $$BudgetCommitmentsTableReferences
                                ._templateIdTable(db),
                            referencedColumn: $$BudgetCommitmentsTableReferences
                                ._templateIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cardId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cardId,
                            referencedTable: $$BudgetCommitmentsTableReferences
                                ._cardIdTable(db),
                            referencedColumn: $$BudgetCommitmentsTableReferences
                                ._cardIdTable(db)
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
        bool templateId,
        bool cardId,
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
      Value<int?> templateId,
      Value<int?> payoutId,
      Value<int?> cardId,
      Value<int?> categoryId,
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
      Value<int?> templateId,
      Value<int?> payoutId,
      Value<int?> cardId,
      Value<int?> categoryId,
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

  static $RecurringTemplatesTable _templateIdTable(_$AppDatabase db) => db
      .recurringTemplates
      .createAlias('budget_events__template_id__recurring_templates__id');

  $$RecurringTemplatesTableProcessedTableManager? get templateId {
    final $_column = $_itemColumn<int>('template_id');
    if ($_column == null) return null;
    final manager = $$RecurringTemplatesTableTableManager(
      $_db,
      $_db.recurringTemplates,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_templateIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $StandalonePayoutsTable _payoutIdTable(_$AppDatabase db) => db
      .standalonePayouts
      .createAlias('budget_events__payout_id__standalone_payouts__id');

  $$StandalonePayoutsTableProcessedTableManager? get payoutId {
    final $_column = $_itemColumn<int>('payout_id');
    if ($_column == null) return null;
    final manager = $$StandalonePayoutsTableTableManager(
      $_db,
      $_db.standalonePayouts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_payoutIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CreditCardsTable _cardIdTable(_$AppDatabase db) =>
      db.creditCards.createAlias('budget_events__card_id__credit_cards__id');

  $$CreditCardsTableProcessedTableManager? get cardId {
    final $_column = $_itemColumn<int>('card_id');
    if ($_column == null) return null;
    final manager = $$CreditCardsTableTableManager(
      $_db,
      $_db.creditCards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ExpenseCategoriesTable _categoryIdTable(_$AppDatabase db) => db
      .expenseCategories
      .createAlias('budget_events__category_id__expense_categories__id');

  $$ExpenseCategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<int>('category_id');
    if ($_column == null) return null;
    final manager = $$ExpenseCategoriesTableTableManager(
      $_db,
      $_db.expenseCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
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

  $$RecurringTemplatesTableFilterComposer get templateId {
    final $$RecurringTemplatesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.recurringTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringTemplatesTableFilterComposer(
            $db: $db,
            $table: $db.recurringTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StandalonePayoutsTableFilterComposer get payoutId {
    final $$StandalonePayoutsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payoutId,
      referencedTable: $db.standalonePayouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StandalonePayoutsTableFilterComposer(
            $db: $db,
            $table: $db.standalonePayouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CreditCardsTableFilterComposer get cardId {
    final $$CreditCardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableFilterComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableFilterComposer get categoryId {
    final $$ExpenseCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.expenseCategories,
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

  $$RecurringTemplatesTableOrderingComposer get templateId {
    final $$RecurringTemplatesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.templateId,
      referencedTable: $db.recurringTemplates,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecurringTemplatesTableOrderingComposer(
            $db: $db,
            $table: $db.recurringTemplates,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$StandalonePayoutsTableOrderingComposer get payoutId {
    final $$StandalonePayoutsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.payoutId,
      referencedTable: $db.standalonePayouts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StandalonePayoutsTableOrderingComposer(
            $db: $db,
            $table: $db.standalonePayouts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CreditCardsTableOrderingComposer get cardId {
    final $$CreditCardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableOrderingComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableOrderingComposer get categoryId {
    final $$ExpenseCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.expenseCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExpenseCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.expenseCategories,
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

  $$RecurringTemplatesTableAnnotationComposer get templateId {
    final $$RecurringTemplatesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.templateId,
          referencedTable: $db.recurringTemplates,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$RecurringTemplatesTableAnnotationComposer(
                $db: $db,
                $table: $db.recurringTemplates,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$StandalonePayoutsTableAnnotationComposer get payoutId {
    final $$StandalonePayoutsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.payoutId,
          referencedTable: $db.standalonePayouts,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$StandalonePayoutsTableAnnotationComposer(
                $db: $db,
                $table: $db.standalonePayouts,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$CreditCardsTableAnnotationComposer get cardId {
    final $$CreditCardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.creditCards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CreditCardsTableAnnotationComposer(
            $db: $db,
            $table: $db.creditCards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ExpenseCategoriesTableAnnotationComposer get categoryId {
    final $$ExpenseCategoriesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.expenseCategories,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ExpenseCategoriesTableAnnotationComposer(
                $db: $db,
                $table: $db.expenseCategories,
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
          PrefetchHooks Function({
            bool cycleId,
            bool commitmentId,
            bool templateId,
            bool payoutId,
            bool cardId,
            bool categoryId,
          })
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
                Value<int?> templateId = const Value.absent(),
                Value<int?> payoutId = const Value.absent(),
                Value<int?> cardId = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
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
                templateId: templateId,
                payoutId: payoutId,
                cardId: cardId,
                categoryId: categoryId,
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
                Value<int?> templateId = const Value.absent(),
                Value<int?> payoutId = const Value.absent(),
                Value<int?> cardId = const Value.absent(),
                Value<int?> categoryId = const Value.absent(),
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
                templateId: templateId,
                payoutId: payoutId,
                cardId: cardId,
                categoryId: categoryId,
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
          prefetchHooksCallback:
              ({
                cycleId = false,
                commitmentId = false,
                templateId = false,
                payoutId = false,
                cardId = false,
                categoryId = false,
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
                        if (templateId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.templateId,
                            referencedTable: $$BudgetEventsTableReferences
                                ._templateIdTable(db),
                            referencedColumn: $$BudgetEventsTableReferences
                                ._templateIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (payoutId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.payoutId,
                            referencedTable: $$BudgetEventsTableReferences
                                ._payoutIdTable(db),
                            referencedColumn: $$BudgetEventsTableReferences
                                ._payoutIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cardId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cardId,
                            referencedTable: $$BudgetEventsTableReferences
                                ._cardIdTable(db),
                            referencedColumn: $$BudgetEventsTableReferences
                                ._cardIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$BudgetEventsTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$BudgetEventsTableReferences
                                ._categoryIdTable(db)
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
      PrefetchHooks Function({
        bool cycleId,
        bool commitmentId,
        bool templateId,
        bool payoutId,
        bool cardId,
        bool categoryId,
      })
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$BudgetCyclesTableTableManager get budgetCycles =>
      $$BudgetCyclesTableTableManager(_db, _db.budgetCycles);
  $$CreditCardsTableTableManager get creditCards =>
      $$CreditCardsTableTableManager(_db, _db.creditCards);
  $$RecurringTemplatesTableTableManager get recurringTemplates =>
      $$RecurringTemplatesTableTableManager(_db, _db.recurringTemplates);
  $$StandalonePayoutsTableTableManager get standalonePayouts =>
      $$StandalonePayoutsTableTableManager(_db, _db.standalonePayouts);
  $$ScheduleOverridesTableTableManager get scheduleOverrides =>
      $$ScheduleOverridesTableTableManager(_db, _db.scheduleOverrides);
  $$ExpenseCategoriesTableTableManager get expenseCategories =>
      $$ExpenseCategoriesTableTableManager(_db, _db.expenseCategories);
  $$CategoryRemindersTableTableManager get categoryReminders =>
      $$CategoryRemindersTableTableManager(_db, _db.categoryReminders);
  $$CycleCardDuesTableTableManager get cycleCardDues =>
      $$CycleCardDuesTableTableManager(_db, _db.cycleCardDues);
  $$BudgetCommitmentsTableTableManager get budgetCommitments =>
      $$BudgetCommitmentsTableTableManager(_db, _db.budgetCommitments);
  $$BudgetEventsTableTableManager get budgetEvents =>
      $$BudgetEventsTableTableManager(_db, _db.budgetEvents);
}
