import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'in_memory_fakes.dart';

void main() {
  initializeDomainTimeZones();

  final hours = standardOpeningHours();
  final noon = hours.localToUtc(2026, 10, 9, const LocalTime(12, 0));
  final tonight = hours.localToUtc(2026, 10, 9, const LocalTime(20, 0));
  final two = PartySize.parse(2).valueOrNull!;

  late InMemoryRestaurant restaurant;
  late CreateReservation create;

  setUp(() {
    restaurant = InMemoryRestaurant(clock: FixedClock(noon));
    create = CreateReservation(reservations: restaurant, slots: restaurant, clock: FixedClock(noon));
  });

  test('CreateReservation stores a valid request with the smallest free table', () async {
    final result = await create(by: guest, start: tonight, partySize: two);
    final reservation = result.valueOrNull!;
    expect(reservation.tableId, const DiningTableId('t-2'));
    expect(reservation.status, const Pending());
    expect(restaurant.reservations, [reservation]);
  });

  test('CancelReservation decides the two-hour window with the injected clock, not the wall clock', () async {
    final created = (await create(by: guest, start: tonight, partySize: two)).valueOrNull!;
    final oneMinuteLate = FixedClock(tonight.subtract(const Duration(hours: 1, minutes: 59)));
    final exactlyTwoHours = FixedClock(tonight.subtract(const Duration(hours: 2)));

    final tooLate = CancelReservation(reservations: restaurant, clock: oneMinuteLate);
    expect(
      await tooLate(id: created.id, by: guest),
      const Failure<Reservation>(CancellationTooLate(notice: cancellationNotice)),
    );

    final inTime = CancelReservation(reservations: restaurant, clock: exactlyTwoHours);
    expect((await inTime(id: created.id, by: guest)).valueOrNull?.status, isA<Cancelled>());
    expect((await restaurant.find(created.id))?.status, isA<Cancelled>());
  });

  test('another guest is told that a reservation they may not view does not exist', () async {
    final created = (await create(by: guest, start: tonight, partySize: two)).valueOrNull!;
    const otherGuest = User(id: UserId('u-ana'), name: 'guest2', role: Role.guest);

    final cancel = CancelReservation(reservations: restaurant, clock: FixedClock(noon));

    expect(await cancel(id: created.id, by: otherGuest), const Failure<Reservation>(NotFound()));
  });

  test('two daily schedules built from the same data are equal', () async {
    await create(by: guest, start: tonight, partySize: two);
    DailySchedule build() => DailySchedule(
      day: DateTime(2026, 10, 9),
      openingHours: standardOpeningHours(),
      tables: [...tables],
      reservations: [...restaurant.reservations],
    );
    expect(build(), build());
    expect(build().hashCode, build().hashCode);
  });

  test('staff enter a phone reservation that is confirmed and records who entered it', () async {
    final caller = ContactGuest.parse(name: 'Ana Petrović', phone: '064 123 4567').valueOrNull!;
    final reservation = (await create(by: waiter, guest: caller, start: tonight, partySize: two)).valueOrNull!;
    expect(reservation.guest, caller);
    expect(reservation.enteredBy, waiter.id);
    expect(reservation.status, isA<Confirmed>());
  });

  test('a guest creates reservations only for themselves', () async {
    final own = (await create(by: guest, start: tonight, partySize: two)).valueOrNull!;
    expect(own.enteredBy, isNull);
    expect(
      await create(by: guest, guest: const AccountGuest(UserId('u-other')), start: tonight, partySize: two),
      const Failure<Reservation>(NotAllowed()),
    );
  });

  test('a second place recording the same outcome succeeds with the status the first one recorded', () async {
    final created = (await create(by: guest, start: tonight, partySize: two)).valueOrNull!;
    final confirm = ConfirmReservation(reservations: restaurant, clock: FixedClock(noon));

    final first = await confirm(id: created.id, by: waiter);
    final second = await confirm(id: created.id, by: manager);

    expect(second, first);
    expect((second.valueOrNull?.status as Confirmed?)?.confirmedBy, waiter.id);
  });

  test('a change recorded earlier is judged at the time it was recorded', () async {
    final created = (await create(by: guest, start: tonight, partySize: two)).valueOrNull!;
    final afterStart = FixedClock(tonight.add(const Duration(minutes: 30)));
    final confirm = ConfirmReservation(reservations: restaurant, clock: afterStart);

    expect(await confirm(id: created.id, by: waiter), const Failure<Reservation>(ReservationStarted()));
    final recorded = tonight.subtract(const Duration(minutes: 10));
    final confirmed = await confirm(id: created.id, by: waiter, recordedAt: recorded);
    expect(confirmed.valueOrNull?.status, Confirmed(confirmedBy: waiter.id, at: recorded));
  });

  test('an empty password never reaches the server when deleting the account', () async {
    final accounts = _CountingAccounts();
    final deleteAccount = DeleteAccount(accounts: accounts);

    expect(await deleteAccount(password: ''), AccountDeletion.wrongPassword);
    expect(await deleteAccount(password: 'lozinka'), AccountDeletion.deleted);
    expect(accounts.calls, 1);
  });
}

final class _CountingAccounts implements AccountRepository {
  int calls = 0;

  @override
  Future<AccountDeletion> deleteAccount({required String password}) async {
    calls++;
    return AccountDeletion.deleted;
  }
}
