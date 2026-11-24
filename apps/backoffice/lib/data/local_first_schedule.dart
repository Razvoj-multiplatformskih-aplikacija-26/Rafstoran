import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:drift/drift.dart';
import 'package:stream_transform/stream_transform.dart';
import 'package:use_cases/use_cases.dart';

import 'local/local_database.dart';

final class LocalFirstSchedule implements ScheduleFeed, ReservationRepository {
  LocalFirstSchedule({
    required this.schedules,
    required this.reservations,
    required this.sender,
    required this.database,
    required this.clock,
    Random? random,
  }) : _random = random ?? Random.secure();

  final ScheduleRepository schedules;
  final ReservationRepository reservations;
  final StatusChangeSender sender;
  final LocalDatabase database;
  final Clock clock;
  final Random _random;
  Future<void>? _sending;
  var _sendAgain = false;

  @override
  Stream<ScheduleSnapshot?> watch(DateTime localDay) => _watchDay(localDay).combineLatest(
    _queue().watch(),
    (stored, queue) => stored == null
        ? null
        : ScheduleSnapshot(
            stored.schedule,
            refreshedAt: stored.refreshedAt,
            pending: {
              for (final change in queue)
                if (change.problem == null) ReservationId(change.reservationId),
            },
            rejections: [
              for (final change in queue)
                if (change.problem case final problem?)
                  RejectedChange(
                    key: change.idempotencyKey,
                    reservationId: ReservationId(change.reservationId),
                    day: dayFromJson(change.day),
                    intended: _status(change.change),
                    reason: ProblemDto.fromJson(_object(problem)).toDomainError(),
                  ),
            ],
          ),
  );

  Stream<ScheduleSnapshot?> _watchDay(DateTime localDay) {
    final days = database.storedDays;
    final stored = database.storedReservations;
    final query = database.select(days).join([leftOuterJoin(stored, stored.day.equalsExp(days.day))])
      ..where(days.day.equals(dayToJson(localDay)));
    return query.watch().map((rows) {
      if (rows.isEmpty) return null;
      final day = rows.first.readTable(days);
      final layout = ScheduleDto.fromJson(_object(day.layout));
      final schedule = ScheduleDto(
        day: layout.day,
        openingHours: layout.openingHours,
        tables: layout.tables,
        reservations: [
          for (final row in rows)
            if (row.readTableOrNull(stored) case final reservation?)
              ReservationDto.fromJson(_object(reservation.contract)),
        ],
        guests: layout.guests,
        staff: layout.staff,
      );
      return ScheduleSnapshot(schedule.toDomain(), refreshedAt: day.refreshedAt);
    });
  }

  Selectable<OutboxData> _queue() {
    final outbox = database.outbox;
    final users = database.signedInUsers;
    return (database.select(outbox).join([
      innerJoin(users, users.id.equalsExp(outbox.staffId)),
    ])..orderBy([OrderingTerm.asc(outbox.id)])).map((row) => row.readTable(outbox));
  }

  @override
  Future<void> refresh(DateTime localDay) async {
    final schedule = (await schedules.scheduleFor(localDay)).toDto();
    final day = dayToJson(localDay);
    final layout = ScheduleDto(
      day: schedule.day,
      openingHours: schedule.openingHours,
      tables: schedule.tables,
      reservations: const [],
      guests: schedule.guests,
      staff: schedule.staff,
    );
    await database.transaction(() async {
      if (await _signedInId() == null) return;
      final waiting = await _waiting();
      await (database.delete(
        database.storedReservations,
      )..where((r) => r.day.equals(day) & r.id.isNotIn(waiting))).go();
      await database.batch(
        (batch) => batch.insertAll(database.storedReservations, [
          for (final reservation in schedule.reservations)
            if (!waiting.contains(reservation.id))
              StoredReservationsCompanion.insert(
                id: reservation.id,
                day: day,
                contract: jsonEncode(reservation.toJson()),
              ),
        ]),
      );
      await database
          .into(database.storedDays)
          .insertOnConflictUpdate(
            StoredDaysCompanion.insert(day: day, layout: jsonEncode(layout.toJson()), refreshedAt: clock.now()),
          );
    });
    await send();
  }

  @override
  Future<void> acknowledge(String changeKey) =>
      (database.delete(database.outbox)..where((o) => o.idempotencyKey.equals(changeKey) & o.problem.isNotNull())).go();

  @override
  Future<List<Reservation>> reservationsOf(UserId guestId) => reservations.reservationsOf(guestId);

  @override
  Future<Reservation?> find(ReservationId id) async {
    final stored = await (database.select(
      database.storedReservations,
    )..where((r) => r.id.equals(id.value))).getSingleOrNull();
    if (stored == null) return reservations.find(id);
    return ReservationDto.fromJson(_object(stored.contract)).toDomain();
  }

  @override
  Future<Result<Reservation>> create(ReservationRequest request) async {
    final result = await reservations.create(request);
    if (result case Success(value: final reservation)) await _store(reservation);
    return result;
  }

  @override
  Future<Result<Reservation>> save(Reservation reservation, {required ReservationStatus from}) async {
    await database.transaction(() async {
      final staff = await _signedInId();
      if (staff == null) {
        throw const RepositoryException('Nobody is signed in', failure: RepositoryFailure.sessionExpired);
      }
      final day = dayToJson(restaurantDay(reservation.slot.start));
      await _store(reservation);
      await database
          .into(database.outbox)
          .insert(
            OutboxCompanion.insert(
              idempotencyKey: _newKey(),
              staffId: staff,
              reservationId: reservation.id.value,
              day: day,
              change: jsonEncode(reservation.status.toDto().toJson()),
            ),
          );
    });
    unawaited(send());
    return Success(reservation);
  }

  Future<void> send() {
    _sendAgain = _sending != null;
    return _sending ??= _sendAll().whenComplete(() => _sending = null);
  }

  Future<void> _sendAll() async {
    do {
      _sendAgain = false;
      while (await _sendNext()) {}
    } while (_sendAgain);
  }

  Future<bool> _sendNext() async {
    final staff = await _signedInId();
    if (staff == null) return false;
    final next =
        await (database.select(database.outbox)
              ..where((o) => o.staffId.equals(staff) & o.problem.isNull())
              ..orderBy([(o) => OrderingTerm.asc(o.id)])
              ..limit(1))
            .getSingleOrNull();
    if (next == null) return false;
    final id = ReservationId(next.reservationId);
    final Result<Reservation> answer;
    try {
      answer = await sender.send(id, _status(next.change), idempotencyKey: next.idempotencyKey);
    } on RepositoryException catch (error) {
      if (error.failure != RepositoryFailure.refused) return false;
      await _reject(next, ProblemDto(status: 400, code: 'refused', title: error.message));
      return true;
    }
    switch (answer) {
      case Success(value: final reservation):
        await database.transaction(() async {
          await (database.delete(database.outbox)..where((o) => o.id.equals(next.id))).go();
          if (!(await _waiting()).contains(id.value)) await _store(reservation);
        });
      case Failure(:final error):
        await _reject(next, error.toProblem());
    }
    return true;
  }

  Future<void> _reject(OutboxData change, ProblemDto problem) async {
    await (database.update(
      database.outbox,
    )..where((o) => o.id.equals(change.id))).write(OutboxCompanion(problem: Value(jsonEncode(problem.toJson()))));
    try {
      if (await reservations.find(ReservationId(change.reservationId)) case final current?) await _store(current);
    } on RepositoryException {
      // The next read from the server brings the reservation back to the server's state.
    }
  }

  Future<Set<String>> _waiting() async => {
    for (final change in await _queue().get())
      if (change.problem == null) change.reservationId,
  };

  Future<void> _store(Reservation reservation) async {
    if (await _signedInId() == null) return;
    await database
        .into(database.storedReservations)
        .insertOnConflictUpdate(
          StoredReservationsCompanion.insert(
            id: reservation.id.value,
            day: dayToJson(restaurantDay(reservation.slot.start)),
            contract: jsonEncode(reservation.toDto().toJson()),
          ),
        );
  }

  Future<String?> _signedInId() async => (await database.select(database.signedInUsers).getSingleOrNull())?.id;

  String _newKey() {
    final bytes = [for (var i = 0; i < 16; i++) _random.nextInt(256)];
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = [for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0')].join();
    return [
      hex.substring(0, 8),
      hex.substring(8, 12),
      hex.substring(12, 16),
      hex.substring(16, 20),
      hex.substring(20),
    ].join('-');
  }

  static ReservationStatus _status(String json) => ReservationStatusDto.fromJson(_object(json)).toDomain();

  static Map<String, Object?> _object(String json) => jsonDecode(json) as Map<String, Object?>;
}
