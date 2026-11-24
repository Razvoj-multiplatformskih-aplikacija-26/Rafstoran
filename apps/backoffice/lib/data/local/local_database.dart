import 'package:drift/drift.dart';

part 'local_database.g.dart';

class StoredDays extends Table {
  TextColumn get day => text()();
  TextColumn get layout => text()();
  DateTimeColumn get refreshedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {day};
}

class StoredReservations extends Table {
  TextColumn get id => text()();
  TextColumn get day => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class SignedInUsers extends Table {
  TextColumn get id => text()();
  TextColumn get contract => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Outbox extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get staffId => text()();
  TextColumn get reservationId => text()();
  TextColumn get day => text()();
  TextColumn get change => text()();
  TextColumn get problem => text().nullable()();
}

@DriftDatabase(tables: [StoredDays, StoredReservations, SignedInUsers, Outbox])
class LocalDatabase extends _$LocalDatabase {
  LocalDatabase(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(outbox);
    },
  );

  Future<void> clearCache() => transaction(() async {
    await delete(storedDays).go();
    await delete(storedReservations).go();
    await delete(signedInUsers).go();
  });
}
