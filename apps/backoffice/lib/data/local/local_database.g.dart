// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_database.dart';

// ignore_for_file: type=lint
class $StoredDaysTable extends StoredDays with TableInfo<$StoredDaysTable, StoredDay> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _layoutMeta = const VerificationMeta('layout');
  @override
  late final GeneratedColumn<String> layout = GeneratedColumn<String>(
    'layout',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _refreshedAtMeta = const VerificationMeta('refreshedAt');
  @override
  late final GeneratedColumn<DateTime> refreshedAt = GeneratedColumn<DateTime>(
    'refreshed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, layout, refreshedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_days';
  @override
  VerificationContext validateIntegrity(Insertable<StoredDay> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('layout')) {
      context.handle(_layoutMeta, layout.isAcceptableOrUnknown(data['layout']!, _layoutMeta));
    } else if (isInserting) {
      context.missing(_layoutMeta);
    }
    if (data.containsKey('refreshed_at')) {
      context.handle(_refreshedAtMeta, refreshedAt.isAcceptableOrUnknown(data['refreshed_at']!, _refreshedAtMeta));
    } else if (isInserting) {
      context.missing(_refreshedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  StoredDay map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredDay(
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      layout: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}layout'])!,
      refreshedAt: attachedDatabase.typeMapping.read(DriftSqlType.dateTime, data['${effectivePrefix}refreshed_at'])!,
    );
  }

  @override
  $StoredDaysTable createAlias(String alias) {
    return $StoredDaysTable(attachedDatabase, alias);
  }
}

class StoredDay extends DataClass implements Insertable<StoredDay> {
  final String day;
  final String layout;
  final DateTime refreshedAt;
  const StoredDay({required this.day, required this.layout, required this.refreshedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['layout'] = Variable<String>(layout);
    map['refreshed_at'] = Variable<DateTime>(refreshedAt);
    return map;
  }

  StoredDaysCompanion toCompanion(bool nullToAbsent) {
    return StoredDaysCompanion(day: Value(day), layout: Value(layout), refreshedAt: Value(refreshedAt));
  }

  factory StoredDay.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredDay(
      day: serializer.fromJson<String>(json['day']),
      layout: serializer.fromJson<String>(json['layout']),
      refreshedAt: serializer.fromJson<DateTime>(json['refreshedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'layout': serializer.toJson<String>(layout),
      'refreshedAt': serializer.toJson<DateTime>(refreshedAt),
    };
  }

  StoredDay copyWith({String? day, String? layout, DateTime? refreshedAt}) =>
      StoredDay(day: day ?? this.day, layout: layout ?? this.layout, refreshedAt: refreshedAt ?? this.refreshedAt);
  StoredDay copyWithCompanion(StoredDaysCompanion data) {
    return StoredDay(
      day: data.day.present ? data.day.value : this.day,
      layout: data.layout.present ? data.layout.value : this.layout,
      refreshedAt: data.refreshedAt.present ? data.refreshedAt.value : this.refreshedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredDay(')
          ..write('day: $day, ')
          ..write('layout: $layout, ')
          ..write('refreshedAt: $refreshedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, layout, refreshedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredDay &&
          other.day == this.day &&
          other.layout == this.layout &&
          other.refreshedAt == this.refreshedAt);
}

class StoredDaysCompanion extends UpdateCompanion<StoredDay> {
  final Value<String> day;
  final Value<String> layout;
  final Value<DateTime> refreshedAt;
  final Value<int> rowid;
  const StoredDaysCompanion({
    this.day = const Value.absent(),
    this.layout = const Value.absent(),
    this.refreshedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredDaysCompanion.insert({
    required String day,
    required String layout,
    required DateTime refreshedAt,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       layout = Value(layout),
       refreshedAt = Value(refreshedAt);
  static Insertable<StoredDay> custom({
    Expression<String>? day,
    Expression<String>? layout,
    Expression<DateTime>? refreshedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (layout != null) 'layout': layout,
      if (refreshedAt != null) 'refreshed_at': refreshedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredDaysCompanion copyWith({
    Value<String>? day,
    Value<String>? layout,
    Value<DateTime>? refreshedAt,
    Value<int>? rowid,
  }) {
    return StoredDaysCompanion(
      day: day ?? this.day,
      layout: layout ?? this.layout,
      refreshedAt: refreshedAt ?? this.refreshedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (layout.present) {
      map['layout'] = Variable<String>(layout.value);
    }
    if (refreshedAt.present) {
      map['refreshed_at'] = Variable<DateTime>(refreshedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredDaysCompanion(')
          ..write('day: $day, ')
          ..write('layout: $layout, ')
          ..write('refreshedAt: $refreshedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StoredReservationsTable extends StoredReservations with TableInfo<$StoredReservationsTable, StoredReservation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StoredReservationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta('contract');
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, day, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stored_reservations';
  @override
  VerificationContext validateIntegrity(Insertable<StoredReservation> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(_contractMeta, contract.isAcceptableOrUnknown(data['contract']!, _contractMeta));
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StoredReservation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StoredReservation(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      contract: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}contract'])!,
    );
  }

  @override
  $StoredReservationsTable createAlias(String alias) {
    return $StoredReservationsTable(attachedDatabase, alias);
  }
}

class StoredReservation extends DataClass implements Insertable<StoredReservation> {
  final String id;
  final String day;
  final String contract;
  const StoredReservation({required this.id, required this.day, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['day'] = Variable<String>(day);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  StoredReservationsCompanion toCompanion(bool nullToAbsent) {
    return StoredReservationsCompanion(id: Value(id), day: Value(day), contract: Value(contract));
  }

  factory StoredReservation.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StoredReservation(
      id: serializer.fromJson<String>(json['id']),
      day: serializer.fromJson<String>(json['day']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'day': serializer.toJson<String>(day),
      'contract': serializer.toJson<String>(contract),
    };
  }

  StoredReservation copyWith({String? id, String? day, String? contract}) =>
      StoredReservation(id: id ?? this.id, day: day ?? this.day, contract: contract ?? this.contract);
  StoredReservation copyWithCompanion(StoredReservationsCompanion data) {
    return StoredReservation(
      id: data.id.present ? data.id.value : this.id,
      day: data.day.present ? data.day.value : this.day,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StoredReservation(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, day, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StoredReservation && other.id == this.id && other.day == this.day && other.contract == this.contract);
}

class StoredReservationsCompanion extends UpdateCompanion<StoredReservation> {
  final Value<String> id;
  final Value<String> day;
  final Value<String> contract;
  final Value<int> rowid;
  const StoredReservationsCompanion({
    this.id = const Value.absent(),
    this.day = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StoredReservationsCompanion.insert({
    required String id,
    required String day,
    required String contract,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       day = Value(day),
       contract = Value(contract);
  static Insertable<StoredReservation> custom({
    Expression<String>? id,
    Expression<String>? day,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (day != null) 'day': day,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StoredReservationsCompanion copyWith({
    Value<String>? id,
    Value<String>? day,
    Value<String>? contract,
    Value<int>? rowid,
  }) {
    return StoredReservationsCompanion(
      id: id ?? this.id,
      day: day ?? this.day,
      contract: contract ?? this.contract,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StoredReservationsCompanion(')
          ..write('id: $id, ')
          ..write('day: $day, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SignedInUsersTable extends SignedInUsers with TableInfo<$SignedInUsersTable, SignedInUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SignedInUsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contractMeta = const VerificationMeta('contract');
  @override
  late final GeneratedColumn<String> contract = GeneratedColumn<String>(
    'contract',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, contract];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'signed_in_users';
  @override
  VerificationContext validateIntegrity(Insertable<SignedInUser> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('contract')) {
      context.handle(_contractMeta, contract.isAcceptableOrUnknown(data['contract']!, _contractMeta));
    } else if (isInserting) {
      context.missing(_contractMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SignedInUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SignedInUser(
      id: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      contract: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}contract'])!,
    );
  }

  @override
  $SignedInUsersTable createAlias(String alias) {
    return $SignedInUsersTable(attachedDatabase, alias);
  }
}

class SignedInUser extends DataClass implements Insertable<SignedInUser> {
  final String id;
  final String contract;
  const SignedInUser({required this.id, required this.contract});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['contract'] = Variable<String>(contract);
    return map;
  }

  SignedInUsersCompanion toCompanion(bool nullToAbsent) {
    return SignedInUsersCompanion(id: Value(id), contract: Value(contract));
  }

  factory SignedInUser.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SignedInUser(
      id: serializer.fromJson<String>(json['id']),
      contract: serializer.fromJson<String>(json['contract']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'id': serializer.toJson<String>(id), 'contract': serializer.toJson<String>(contract)};
  }

  SignedInUser copyWith({String? id, String? contract}) =>
      SignedInUser(id: id ?? this.id, contract: contract ?? this.contract);
  SignedInUser copyWithCompanion(SignedInUsersCompanion data) {
    return SignedInUser(
      id: data.id.present ? data.id.value : this.id,
      contract: data.contract.present ? data.contract.value : this.contract,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUser(')
          ..write('id: $id, ')
          ..write('contract: $contract')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, contract);
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is SignedInUser && other.id == this.id && other.contract == this.contract);
}

class SignedInUsersCompanion extends UpdateCompanion<SignedInUser> {
  final Value<String> id;
  final Value<String> contract;
  final Value<int> rowid;
  const SignedInUsersCompanion({
    this.id = const Value.absent(),
    this.contract = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SignedInUsersCompanion.insert({required String id, required String contract, this.rowid = const Value.absent()})
    : id = Value(id),
      contract = Value(contract);
  static Insertable<SignedInUser> custom({
    Expression<String>? id,
    Expression<String>? contract,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (contract != null) 'contract': contract,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SignedInUsersCompanion copyWith({Value<String>? id, Value<String>? contract, Value<int>? rowid}) {
    return SignedInUsersCompanion(id: id ?? this.id, contract: contract ?? this.contract, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (contract.present) {
      map['contract'] = Variable<String>(contract.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SignedInUsersCompanion(')
          ..write('id: $id, ')
          ..write('contract: $contract, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'),
  );
  static const VerificationMeta _idempotencyKeyMeta = const VerificationMeta('idempotencyKey');
  @override
  late final GeneratedColumn<String> idempotencyKey = GeneratedColumn<String>(
    'idempotency_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _staffIdMeta = const VerificationMeta('staffId');
  @override
  late final GeneratedColumn<String> staffId = GeneratedColumn<String>(
    'staff_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reservationIdMeta = const VerificationMeta('reservationId');
  @override
  late final GeneratedColumn<String> reservationId = GeneratedColumn<String>(
    'reservation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _changeMeta = const VerificationMeta('change');
  @override
  late final GeneratedColumn<String> change = GeneratedColumn<String>(
    'change',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _problemMeta = const VerificationMeta('problem');
  @override
  late final GeneratedColumn<String> problem = GeneratedColumn<String>(
    'problem',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, idempotencyKey, staffId, reservationId, day, change, problem];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxData> instance, {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('idempotency_key')) {
      context.handle(
        _idempotencyKeyMeta,
        idempotencyKey.isAcceptableOrUnknown(data['idempotency_key']!, _idempotencyKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_idempotencyKeyMeta);
    }
    if (data.containsKey('staff_id')) {
      context.handle(_staffIdMeta, staffId.isAcceptableOrUnknown(data['staff_id']!, _staffIdMeta));
    } else if (isInserting) {
      context.missing(_staffIdMeta);
    }
    if (data.containsKey('reservation_id')) {
      context.handle(
        _reservationIdMeta,
        reservationId.isAcceptableOrUnknown(data['reservation_id']!, _reservationIdMeta),
      );
    } else if (isInserting) {
      context.missing(_reservationIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(_dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('change')) {
      context.handle(_changeMeta, change.isAcceptableOrUnknown(data['change']!, _changeMeta));
    } else if (isInserting) {
      context.missing(_changeMeta);
    }
    if (data.containsKey('problem')) {
      context.handle(_problemMeta, problem.isAcceptableOrUnknown(data['problem']!, _problemMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxData(
      id: attachedDatabase.typeMapping.read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      idempotencyKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}idempotency_key'],
      )!,
      staffId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}staff_id'])!,
      reservationId: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}reservation_id'])!,
      day: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      change: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}change'])!,
      problem: attachedDatabase.typeMapping.read(DriftSqlType.string, data['${effectivePrefix}problem']),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }
}

class OutboxData extends DataClass implements Insertable<OutboxData> {
  final int id;
  final String idempotencyKey;
  final String staffId;
  final String reservationId;
  final String day;
  final String change;
  final String? problem;
  const OutboxData({
    required this.id,
    required this.idempotencyKey,
    required this.staffId,
    required this.reservationId,
    required this.day,
    required this.change,
    this.problem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['idempotency_key'] = Variable<String>(idempotencyKey);
    map['staff_id'] = Variable<String>(staffId);
    map['reservation_id'] = Variable<String>(reservationId);
    map['day'] = Variable<String>(day);
    map['change'] = Variable<String>(change);
    if (!nullToAbsent || problem != null) {
      map['problem'] = Variable<String>(problem);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      idempotencyKey: Value(idempotencyKey),
      staffId: Value(staffId),
      reservationId: Value(reservationId),
      day: Value(day),
      change: Value(change),
      problem: problem == null && nullToAbsent ? const Value.absent() : Value(problem),
    );
  }

  factory OutboxData.fromJson(Map<String, dynamic> json, {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxData(
      id: serializer.fromJson<int>(json['id']),
      idempotencyKey: serializer.fromJson<String>(json['idempotencyKey']),
      staffId: serializer.fromJson<String>(json['staffId']),
      reservationId: serializer.fromJson<String>(json['reservationId']),
      day: serializer.fromJson<String>(json['day']),
      change: serializer.fromJson<String>(json['change']),
      problem: serializer.fromJson<String?>(json['problem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'idempotencyKey': serializer.toJson<String>(idempotencyKey),
      'staffId': serializer.toJson<String>(staffId),
      'reservationId': serializer.toJson<String>(reservationId),
      'day': serializer.toJson<String>(day),
      'change': serializer.toJson<String>(change),
      'problem': serializer.toJson<String?>(problem),
    };
  }

  OutboxData copyWith({
    int? id,
    String? idempotencyKey,
    String? staffId,
    String? reservationId,
    String? day,
    String? change,
    Value<String?> problem = const Value.absent(),
  }) => OutboxData(
    id: id ?? this.id,
    idempotencyKey: idempotencyKey ?? this.idempotencyKey,
    staffId: staffId ?? this.staffId,
    reservationId: reservationId ?? this.reservationId,
    day: day ?? this.day,
    change: change ?? this.change,
    problem: problem.present ? problem.value : this.problem,
  );
  OutboxData copyWithCompanion(OutboxCompanion data) {
    return OutboxData(
      id: data.id.present ? data.id.value : this.id,
      idempotencyKey: data.idempotencyKey.present ? data.idempotencyKey.value : this.idempotencyKey,
      staffId: data.staffId.present ? data.staffId.value : this.staffId,
      reservationId: data.reservationId.present ? data.reservationId.value : this.reservationId,
      day: data.day.present ? data.day.value : this.day,
      change: data.change.present ? data.change.value : this.change,
      problem: data.problem.present ? data.problem.value : this.problem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxData(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('staffId: $staffId, ')
          ..write('reservationId: $reservationId, ')
          ..write('day: $day, ')
          ..write('change: $change, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, idempotencyKey, staffId, reservationId, day, change, problem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxData &&
          other.id == this.id &&
          other.idempotencyKey == this.idempotencyKey &&
          other.staffId == this.staffId &&
          other.reservationId == this.reservationId &&
          other.day == this.day &&
          other.change == this.change &&
          other.problem == this.problem);
}

class OutboxCompanion extends UpdateCompanion<OutboxData> {
  final Value<int> id;
  final Value<String> idempotencyKey;
  final Value<String> staffId;
  final Value<String> reservationId;
  final Value<String> day;
  final Value<String> change;
  final Value<String?> problem;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.idempotencyKey = const Value.absent(),
    this.staffId = const Value.absent(),
    this.reservationId = const Value.absent(),
    this.day = const Value.absent(),
    this.change = const Value.absent(),
    this.problem = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String idempotencyKey,
    required String staffId,
    required String reservationId,
    required String day,
    required String change,
    this.problem = const Value.absent(),
  }) : idempotencyKey = Value(idempotencyKey),
       staffId = Value(staffId),
       reservationId = Value(reservationId),
       day = Value(day),
       change = Value(change);
  static Insertable<OutboxData> custom({
    Expression<int>? id,
    Expression<String>? idempotencyKey,
    Expression<String>? staffId,
    Expression<String>? reservationId,
    Expression<String>? day,
    Expression<String>? change,
    Expression<String>? problem,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (idempotencyKey != null) 'idempotency_key': idempotencyKey,
      if (staffId != null) 'staff_id': staffId,
      if (reservationId != null) 'reservation_id': reservationId,
      if (day != null) 'day': day,
      if (change != null) 'change': change,
      if (problem != null) 'problem': problem,
    });
  }

  OutboxCompanion copyWith({
    Value<int>? id,
    Value<String>? idempotencyKey,
    Value<String>? staffId,
    Value<String>? reservationId,
    Value<String>? day,
    Value<String>? change,
    Value<String?>? problem,
  }) {
    return OutboxCompanion(
      id: id ?? this.id,
      idempotencyKey: idempotencyKey ?? this.idempotencyKey,
      staffId: staffId ?? this.staffId,
      reservationId: reservationId ?? this.reservationId,
      day: day ?? this.day,
      change: change ?? this.change,
      problem: problem ?? this.problem,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (idempotencyKey.present) {
      map['idempotency_key'] = Variable<String>(idempotencyKey.value);
    }
    if (staffId.present) {
      map['staff_id'] = Variable<String>(staffId.value);
    }
    if (reservationId.present) {
      map['reservation_id'] = Variable<String>(reservationId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (change.present) {
      map['change'] = Variable<String>(change.value);
    }
    if (problem.present) {
      map['problem'] = Variable<String>(problem.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('idempotencyKey: $idempotencyKey, ')
          ..write('staffId: $staffId, ')
          ..write('reservationId: $reservationId, ')
          ..write('day: $day, ')
          ..write('change: $change, ')
          ..write('problem: $problem')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalDatabase extends GeneratedDatabase {
  _$LocalDatabase(QueryExecutor e) : super(e);
  $LocalDatabaseManager get managers => $LocalDatabaseManager(this);
  late final $StoredDaysTable storedDays = $StoredDaysTable(this);
  late final $StoredReservationsTable storedReservations = $StoredReservationsTable(this);
  late final $SignedInUsersTable signedInUsers = $SignedInUsersTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables => allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [storedDays, storedReservations, signedInUsers, outbox];
  @override
  DriftDatabaseOptions get options => const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$StoredDaysTableCreateCompanionBuilder = StoredDaysCompanion Function({
  required String day,
  required String layout,
  required DateTime refreshedAt,
  Value<int> rowid,
});
typedef $$StoredDaysTableUpdateCompanionBuilder = StoredDaysCompanion Function({
  Value<String> day,
  Value<String> layout,
  Value<DateTime> refreshedAt,
  Value<int> rowid,
});

class $$StoredDaysTableFilterComposer extends Composer<_$LocalDatabase, $StoredDaysTable> {
  $$StoredDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get layout =>
      $composableBuilder(column: $table.layout, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnFilters(column));
}

class $$StoredDaysTableOrderingComposer extends Composer<_$LocalDatabase, $StoredDaysTable> {
  $$StoredDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get layout =>
      $composableBuilder(column: $table.layout, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => ColumnOrderings(column));
}

class $$StoredDaysTableAnnotationComposer extends Composer<_$LocalDatabase, $StoredDaysTable> {
  $$StoredDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get layout => $composableBuilder(column: $table.layout, builder: (column) => column);

  GeneratedColumn<DateTime> get refreshedAt =>
      $composableBuilder(column: $table.refreshedAt, builder: (column) => column);
}

class $$StoredDaysTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredDaysTable,
          StoredDay,
          $$StoredDaysTableFilterComposer,
          $$StoredDaysTableOrderingComposer,
          $$StoredDaysTableAnnotationComposer,
          $$StoredDaysTableCreateCompanionBuilder,
          $$StoredDaysTableUpdateCompanionBuilder,
          (StoredDay, BaseReferences<_$LocalDatabase, $StoredDaysTable, StoredDay>),
          StoredDay,
          PrefetchHooks Function()
        > {
  $$StoredDaysTableTableManager(_$LocalDatabase db, $StoredDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StoredDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StoredDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StoredDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> day = const Value.absent(),
            Value<String> layout = const Value.absent(),
            Value<DateTime> refreshedAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => StoredDaysCompanion(day: day, layout: layout, refreshedAt: refreshedAt, rowid: rowid),
          createCompanionCallback: ({
            required String day,
            required String layout,
            required DateTime refreshedAt,
            Value<int> rowid = const Value.absent(),
          }) => StoredDaysCompanion.insert(day: day, layout: layout, refreshedAt: refreshedAt, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredDaysTable,
      StoredDay,
      $$StoredDaysTableFilterComposer,
      $$StoredDaysTableOrderingComposer,
      $$StoredDaysTableAnnotationComposer,
      $$StoredDaysTableCreateCompanionBuilder,
      $$StoredDaysTableUpdateCompanionBuilder,
      (StoredDay, BaseReferences<_$LocalDatabase, $StoredDaysTable, StoredDay>),
      StoredDay,
      PrefetchHooks Function()
    >;
typedef $$StoredReservationsTableCreateCompanionBuilder = StoredReservationsCompanion Function({
  required String id,
  required String day,
  required String contract,
  Value<int> rowid,
});
typedef $$StoredReservationsTableUpdateCompanionBuilder = StoredReservationsCompanion Function({
  Value<String> id,
  Value<String> day,
  Value<String> contract,
  Value<int> rowid,
});

class $$StoredReservationsTableFilterComposer extends Composer<_$LocalDatabase, $StoredReservationsTable> {
  $$StoredReservationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnFilters(column));
}

class $$StoredReservationsTableOrderingComposer extends Composer<_$LocalDatabase, $StoredReservationsTable> {
  $$StoredReservationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnOrderings(column));
}

class $$StoredReservationsTableAnnotationComposer extends Composer<_$LocalDatabase, $StoredReservationsTable> {
  $$StoredReservationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get contract => $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$StoredReservationsTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $StoredReservationsTable,
          StoredReservation,
          $$StoredReservationsTableFilterComposer,
          $$StoredReservationsTableOrderingComposer,
          $$StoredReservationsTableAnnotationComposer,
          $$StoredReservationsTableCreateCompanionBuilder,
          $$StoredReservationsTableUpdateCompanionBuilder,
          (StoredReservation, BaseReferences<_$LocalDatabase, $StoredReservationsTable, StoredReservation>),
          StoredReservation,
          PrefetchHooks Function()
        > {
  $$StoredReservationsTableTableManager(_$LocalDatabase db, $StoredReservationsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$StoredReservationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$StoredReservationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$StoredReservationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> day = const Value.absent(),
            Value<String> contract = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => StoredReservationsCompanion(id: id, day: day, contract: contract, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String day,
            required String contract,
            Value<int> rowid = const Value.absent(),
          }) => StoredReservationsCompanion.insert(id: id, day: day, contract: contract, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StoredReservationsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $StoredReservationsTable,
      StoredReservation,
      $$StoredReservationsTableFilterComposer,
      $$StoredReservationsTableOrderingComposer,
      $$StoredReservationsTableAnnotationComposer,
      $$StoredReservationsTableCreateCompanionBuilder,
      $$StoredReservationsTableUpdateCompanionBuilder,
      (StoredReservation, BaseReferences<_$LocalDatabase, $StoredReservationsTable, StoredReservation>),
      StoredReservation,
      PrefetchHooks Function()
    >;
typedef $$SignedInUsersTableCreateCompanionBuilder = SignedInUsersCompanion Function({
  required String id,
  required String contract,
  Value<int> rowid,
});
typedef $$SignedInUsersTableUpdateCompanionBuilder = SignedInUsersCompanion Function({
  Value<String> id,
  Value<String> contract,
  Value<int> rowid,
});

class $$SignedInUsersTableFilterComposer extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnFilters(column));
}

class $$SignedInUsersTableOrderingComposer extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contract =>
      $composableBuilder(column: $table.contract, builder: (column) => ColumnOrderings(column));
}

class $$SignedInUsersTableAnnotationComposer extends Composer<_$LocalDatabase, $SignedInUsersTable> {
  $$SignedInUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get contract => $composableBuilder(column: $table.contract, builder: (column) => column);
}

class $$SignedInUsersTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $SignedInUsersTable,
          SignedInUser,
          $$SignedInUsersTableFilterComposer,
          $$SignedInUsersTableOrderingComposer,
          $$SignedInUsersTableAnnotationComposer,
          $$SignedInUsersTableCreateCompanionBuilder,
          $$SignedInUsersTableUpdateCompanionBuilder,
          (SignedInUser, BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>),
          SignedInUser,
          PrefetchHooks Function()
        > {
  $$SignedInUsersTableTableManager(_$LocalDatabase db, $SignedInUsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$SignedInUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$SignedInUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$SignedInUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> contract = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SignedInUsersCompanion(id: id, contract: contract, rowid: rowid),
          createCompanionCallback: ({
            required String id,
            required String contract,
            Value<int> rowid = const Value.absent(),
          }) => SignedInUsersCompanion.insert(id: id, contract: contract, rowid: rowid),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SignedInUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $SignedInUsersTable,
      SignedInUser,
      $$SignedInUsersTableFilterComposer,
      $$SignedInUsersTableOrderingComposer,
      $$SignedInUsersTableAnnotationComposer,
      $$SignedInUsersTableCreateCompanionBuilder,
      $$SignedInUsersTableUpdateCompanionBuilder,
      (SignedInUser, BaseReferences<_$LocalDatabase, $SignedInUsersTable, SignedInUser>),
      SignedInUser,
      PrefetchHooks Function()
    >;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  required String idempotencyKey,
  required String staffId,
  required String reservationId,
  required String day,
  required String change,
  Value<String?> problem,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  Value<String> idempotencyKey,
  Value<String> staffId,
  Value<String> reservationId,
  Value<String> day,
  Value<String> change,
  Value<String?> problem,
});

class $$OutboxTableFilterComposer extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get reservationId =>
      $composableBuilder(column: $table.reservationId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get day => $composableBuilder(column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get change =>
      $composableBuilder(column: $table.change, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => ColumnFilters(column));
}

class $$OutboxTableOrderingComposer extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get staffId =>
      $composableBuilder(column: $table.staffId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get reservationId =>
      $composableBuilder(column: $table.reservationId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get change =>
      $composableBuilder(column: $table.change, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get problem =>
      $composableBuilder(column: $table.problem, builder: (column) => ColumnOrderings(column));
}

class $$OutboxTableAnnotationComposer extends Composer<_$LocalDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id => $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get idempotencyKey =>
      $composableBuilder(column: $table.idempotencyKey, builder: (column) => column);

  GeneratedColumn<String> get staffId => $composableBuilder(column: $table.staffId, builder: (column) => column);

  GeneratedColumn<String> get reservationId =>
      $composableBuilder(column: $table.reservationId, builder: (column) => column);

  GeneratedColumn<String> get day => $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get change => $composableBuilder(column: $table.change, builder: (column) => column);

  GeneratedColumn<String> get problem => $composableBuilder(column: $table.problem, builder: (column) => column);
}

class $$OutboxTableTableManager
    extends
        RootTableManager<
          _$LocalDatabase,
          $OutboxTable,
          OutboxData,
          $$OutboxTableFilterComposer,
          $$OutboxTableOrderingComposer,
          $$OutboxTableAnnotationComposer,
          $$OutboxTableCreateCompanionBuilder,
          $$OutboxTableUpdateCompanionBuilder,
          (OutboxData, BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>),
          OutboxData,
          PrefetchHooks Function()
        > {
  $$OutboxTableTableManager(_$LocalDatabase db, $OutboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () => $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () => $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () => $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> idempotencyKey = const Value.absent(),
                Value<String> staffId = const Value.absent(),
                Value<String> reservationId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<String> change = const Value.absent(),
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion(
                id: id,
                idempotencyKey: idempotencyKey,
                staffId: staffId,
                reservationId: reservationId,
                day: day,
                change: change,
                problem: problem,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String idempotencyKey,
                required String staffId,
                required String reservationId,
                required String day,
                required String change,
                Value<String?> problem = const Value.absent(),
              }) => OutboxCompanion.insert(
                id: id,
                idempotencyKey: idempotencyKey,
                staffId: staffId,
                reservationId: reservationId,
                day: day,
                change: change,
                problem: problem,
              ),
          withReferenceMapper: (p0) => p0.map((e) => (e.readTable(table), BaseReferences(db, table, e))).toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutboxTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalDatabase,
      $OutboxTable,
      OutboxData,
      $$OutboxTableFilterComposer,
      $$OutboxTableOrderingComposer,
      $$OutboxTableAnnotationComposer,
      $$OutboxTableCreateCompanionBuilder,
      $$OutboxTableUpdateCompanionBuilder,
      (OutboxData, BaseReferences<_$LocalDatabase, $OutboxTable, OutboxData>),
      OutboxData,
      PrefetchHooks Function()
    >;

class $LocalDatabaseManager {
  final _$LocalDatabase _db;
  $LocalDatabaseManager(this._db);
  $$StoredDaysTableTableManager get storedDays => $$StoredDaysTableTableManager(_db, _db.storedDays);
  $$StoredReservationsTableTableManager get storedReservations =>
      $$StoredReservationsTableTableManager(_db, _db.storedReservations);
  $$SignedInUsersTableTableManager get signedInUsers => $$SignedInUsersTableTableManager(_db, _db.signedInUsers);
  $$OutboxTableTableManager get outbox => $$OutboxTableTableManager(_db, _db.outbox);
}
