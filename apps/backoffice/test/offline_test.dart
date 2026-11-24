import 'dart:async';
import 'dart:io';

import 'package:backoffice/data/fake_schedule.dart';
import 'package:backoffice/data/local/local_database.dart';
import 'package:backoffice/data/local_first_schedule.dart';
import 'package:backoffice/data/local_first_sessions.dart';
import 'package:domain/domain.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:use_cases/use_cases.dart';

import 'support.dart';

final class FakeServerSessions implements SessionRepository {
  bool reachable = true;
  User user = staffWaiter;
  final _expirations = StreamController<void>.broadcast();

  void expire() => _expirations.add(null);

  @override
  Future<User?> logIn({required String username, required String password}) async => user;

  @override
  Future<User?> current() async {
    if (!reachable) throw const RepositoryException('offline', failure: RepositoryFailure.unreachable);
    return user;
  }

  @override
  Future<void> logOut() async {
    if (!reachable) throw const RepositoryException('offline', failure: RepositoryFailure.unreachable);
  }

  @override
  Stream<void> get expirations => _expirations.stream;
}

final class FakeServerChanges implements StatusChangeSender {
  FakeServerChanges(this.restaurant);

  final FakeSchedule restaurant;
  bool reachable = true;
  final sent = <String>[];

  @override
  Future<Result<Reservation>> send(ReservationId id, ReservationStatus status, {required String idempotencyKey}) async {
    if (!reachable) throw const RepositoryException('offline', failure: RepositoryFailure.unreachable);
    sent.add(idempotencyKey);
    final current = await restaurant.find(id);
    if (current == null) return const Failure(NotFound());
    if (sameIntent(current.status, status)) return Success(current);
    if (!canTransition(current.status, status)) return Failure(InvalidTransition(from: current.status, to: status));
    return restaurant.save(current.copyWith(status: status), from: current.status);
  }
}

const version1 = [
  'CREATE TABLE "stored_days" ("day" TEXT NOT NULL, "layout" TEXT NOT NULL, "refreshed_at" TEXT NOT NULL, '
      'PRIMARY KEY ("day"))',
  'CREATE TABLE "stored_reservations" ("id" TEXT NOT NULL, "day" TEXT NOT NULL, "contract" TEXT NOT NULL, '
      'PRIMARY KEY ("id"))',
  'CREATE TABLE "signed_in_users" ("id" TEXT NOT NULL, "contract" TEXT NOT NULL, PRIMARY KEY ("id"))',
];

void main() {
  setUpAll(initializeTestEnvironment);

  final clock = FixedClock(fridayAfternoon);
  late final today = restaurantDay(fridayAfternoon);

  late LocalDatabase database;
  late FakeServerSessions server;
  late LocalFirstSessions sessions;
  late FakeSchedule restaurant;
  late LocalFirstSchedule schedule;
  late FakeServerChanges changes;

  LocalFirstSchedule scheduleOver(FakeSchedule restaurant) => LocalFirstSchedule(
    schedules: restaurant,
    reservations: restaurant,
    sender: changes,
    database: database,
    clock: clock,
  );

  setUp(() async {
    database = LocalDatabase(NativeDatabase.memory());
    server = FakeServerSessions();
    sessions = LocalFirstSessions(remote: server, database: database);
    restaurant = FakeSchedule(clock: clock, latency: Duration.zero);
    changes = FakeServerChanges(restaurant);
    schedule = scheduleOver(restaurant);
    await sessions.logIn(username: 'waiter1', password: 'secret');
  });
  tearDown(() => database.close());

  Future<bool> nothingLeftOnTheComputer() async =>
      (await database.select(database.storedDays).get()).isEmpty &&
      (await database.select(database.storedReservations).get()).isEmpty &&
      (await database.select(database.signedInUsers).get()).isEmpty;

  test('the last schedule stays readable when the server cannot be reached', () async {
    await schedule.refresh(today);

    restaurant.failingRequests = 1;
    await expectLater(schedule.refresh(today), throwsA(isA<RepositoryException>()));

    final stored = await schedule.watch(today).first;
    expect(stored?.schedule.reservations, isNotEmpty);
    expect(stored?.refreshedAt, fridayAfternoon);
  });

  test('a day that was never loaded has no stored schedule', () async {
    expect(await schedule.watch(today).first, isNull);
  });

  test('a status change the server accepted reaches the stored day without another refresh', () async {
    await schedule.refresh(today);
    final pending = (await schedule.watch(today).first)!.schedule.reservations.firstWhere((r) => r.status is Pending);

    final confirmed = await ConfirmReservation(reservations: schedule, clock: clock)(id: pending.id, by: staffWaiter);
    expect(confirmed.isSuccess, isTrue);
    await schedule.send();

    final stored = await schedule.watch(today).first;
    expect(stored!.schedule.reservations.firstWhere((r) => r.id == pending.id).status, isA<Confirmed>());
    expect((await restaurant.find(pending.id))!.status, isA<Confirmed>());
    expect(stored.pending, isEmpty);
  });

  test('a staff member who was signed in starts the backoffice without a network', () async {
    server.reachable = false;

    expect(await sessions.current(), staffWaiter);
  });

  test('logging out leaves no schedule on the computer, even without a network', () async {
    await schedule.refresh(today);

    server.reachable = false;
    await expectLater(sessions.logOut(), throwsA(isA<RepositoryException>()));

    expect(await nothingLeftOnTheComputer(), isTrue);
  });

  test('an expired session leaves no schedule on the computer', () async {
    await schedule.refresh(today);

    final reported = sessions.expirations.first;
    server.expire();
    await reported;
    server.reachable = false;

    expect(await nothingLeftOnTheComputer(), isTrue);
    expect(await sessions.current(), isNull);
  });

  test('a refresh that answers after logout does not bring the schedule back', () async {
    final slow = scheduleOver(FakeSchedule(clock: clock, latency: const Duration(milliseconds: 50)));

    final refresh = slow.refresh(today);
    await sessions.logOut();
    await refresh;

    expect(await nothingLeftOnTheComputer(), isTrue);
  });

  Future<Reservation> firstPending() async =>
      (await schedule.watch(today).first)!.schedule.reservations.firstWhere((r) => r.status is Pending);

  Future<ScheduleSnapshot> stored() async => (await schedule.watch(today).first)!;

  Future<void> confirmOffline(LocalFirstSchedule schedule, ReservationId id, {User by = staffWaiter}) async {
    changes.reachable = false;
    final confirmed = await ConfirmReservation(reservations: schedule, clock: clock)(id: id, by: by);
    expect(confirmed.isSuccess, isTrue);
    await schedule.send();
  }

  test('a change made without network shows at once, waits in the queue and reaches the server later', () async {
    await schedule.refresh(today);
    final id = (await firstPending()).id;

    await confirmOffline(schedule, id);
    expect((await stored()).pending, {id});
    expect((await restaurant.find(id))!.status, isA<Pending>());

    await schedule.refresh(today);
    expect((await stored()).schedule.reservations.firstWhere((r) => r.id == id).status, isA<Confirmed>());

    changes.reachable = true;
    await schedule.refresh(today);
    expect((await restaurant.find(id))!.status, isA<Confirmed>());
    expect((await stored()).pending, isEmpty);
    expect(changes.sent, hasLength(1));
  });

  test('the queue survives closing the app and sends with the key it got when the change was made', () async {
    final file = File('${Directory.systemTemp.createTempSync('outbox').path}/rafstoran.sqlite');
    await database.close();
    database = LocalDatabase(NativeDatabase(file));
    sessions = LocalFirstSessions(remote: server, database: database);
    await sessions.logIn(username: 'waiter1', password: 'secret');
    schedule = scheduleOver(restaurant);
    await schedule.refresh(today);
    final id = (await firstPending()).id;
    await confirmOffline(schedule, id);
    final key = (await database.select(database.outbox).getSingle()).idempotencyKey;
    await database.close();

    database = LocalDatabase(NativeDatabase(file));
    changes.reachable = true;
    await scheduleOver(restaurant).refresh(today);

    expect((await restaurant.find(id))!.status, isA<Confirmed>());
    expect(changes.sent, [key]);
  });

  test('a change the server refuses leaves the queue, takes the server state and stays as a notice', () async {
    await schedule.refresh(today);
    final id = (await firstPending()).id;
    await confirmOffline(schedule, id);
    final current = (await restaurant.find(id))!;
    final cancelled = Cancelled(reason: '', cancelledBy: staffManager.id, at: fridayAfternoon);
    await restaurant.save(current.copyWith(status: cancelled), from: current.status);

    changes.reachable = true;
    await schedule.refresh(today);

    final after = await stored();
    expect(after.schedule.reservations.firstWhere((r) => r.id == id).status, cancelled);
    expect(after.pending, isEmpty);
    expect(after.rejections.single.reason, InvalidTransition(from: cancelled, to: after.rejections.single.intended));

    await schedule.acknowledge(after.rejections.single.key);
    expect((await stored()).rejections, isEmpty);
  });

  test('the same outcome recorded at two places is not a conflict', () async {
    await schedule.refresh(today);
    final id = (await firstPending()).id;
    await confirmOffline(schedule, id);
    final current = (await restaurant.find(id))!;
    final byManager = Confirmed(confirmedBy: staffManager.id, at: fridayAfternoon);
    await restaurant.save(current.copyWith(status: byManager), from: current.status);

    changes.reachable = true;
    await schedule.refresh(today);

    final after = await stored();
    expect(after.rejections, isEmpty);
    expect(after.schedule.reservations.firstWhere((r) => r.id == id).status, byManager);
  });

  test('changes wait for the staff member who made them and are never sent for another one', () async {
    await schedule.refresh(today);
    final id = (await firstPending()).id;
    await confirmOffline(schedule, id);
    await sessions.logOut();
    expect(await nothingLeftOnTheComputer(), isTrue);

    changes.reachable = true;
    server.user = staffManager;
    await sessions.logIn(username: 'manager1', password: 'secret');
    await schedule.refresh(today);
    expect(changes.sent, isEmpty);
    expect((await stored()).pending, isEmpty);
    expect((await restaurant.find(id))!.status, isA<Pending>());

    await sessions.logOut();
    server.user = staffWaiter;
    await sessions.logIn(username: 'waiter1', password: 'secret');
    await schedule.refresh(today);
    expect(changes.sent, hasLength(1));
    expect((await restaurant.find(id))!.status, isA<Confirmed>());
  });

  test('a database from vežbe IX opens with the queue added and the stored schedule kept', () async {
    final old = LocalDatabase(
      NativeDatabase.memory(
        setup: (raw) {
          for (final statement in version1) {
            raw.execute(statement);
          }
          raw
            ..execute("INSERT INTO stored_days VALUES ('2026-10-09', '{}', '2026-10-09T13:10:00.000Z')")
            ..execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(old.close);

    expect(await old.select(old.storedDays).get(), hasLength(1));
    expect(await old.select(old.outbox).get(), isEmpty);
    expect(await old.customSelect('PRAGMA user_version').getSingle().then((row) => row.data.values.single), 2);
  });
}
