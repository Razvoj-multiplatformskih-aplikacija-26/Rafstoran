import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

final class RecordedShortcuts implements ReservationShortcuts {
  RecordedShortcuts(this.answer);

  final ShortcutOutcome answer;
  final pinned = <ReservationId>[];

  @override
  Future<ShortcutOutcome> pin(Reservation reservation) async {
    pinned.add(reservation.id);
    return answer;
  }
}

void main() {
  final evening = DateTime.utc(2026, 12, 4, 19);
  final reservation = Reservation(
    id: const ReservationId('r-1'),
    guest: const AccountGuest(UserId('u-guest')),
    slot: TimeSlot.existing(evening),
    partySize: PartySize.parse(2).valueOrNull!,
    createdAt: DateTime.utc(2026, 11, 27, 10),
  );

  test('an upcoming reservation is handed to the platform and its answer comes back unchanged', () async {
    final shortcuts = RecordedShortcuts(ShortcutOutcome.notSupported);
    final pin = PinReservationShortcut(
      shortcuts: shortcuts,
      clock: FixedClock(evening.subtract(const Duration(days: 1))),
    );

    expect(pin.offersFor(reservation), isTrue);
    expect(await pin(reservation), ShortcutOutcome.notSupported);
    expect(shortcuts.pinned, [const ReservationId('r-1')]);
  });

  test('a reservation stays offered while its slot runs and stops once the slot has ended', () {
    final shortcuts = RecordedShortcuts(ShortcutOutcome.requested);
    PinReservationShortcut at(DateTime now) => PinReservationShortcut(shortcuts: shortcuts, clock: FixedClock(now));

    expect(at(evening.add(const Duration(minutes: 119))).offersFor(reservation), isTrue);
    expect(at(reservation.slot.end).offersFor(reservation), isFalse);
  });

  test('a finished reservation never reaches the platform', () async {
    final shortcuts = RecordedShortcuts(ShortcutOutcome.requested);
    final pin = PinReservationShortcut(
      shortcuts: shortcuts,
      clock: FixedClock(evening.subtract(const Duration(hours: 3))),
    );
    final cancelled = Reservation(
      id: reservation.id,
      guest: reservation.guest,
      slot: reservation.slot,
      partySize: reservation.partySize,
      createdAt: reservation.createdAt,
      status: Cancelled(
        reason: '',
        cancelledBy: const UserId('u-guest'),
        at: evening.subtract(const Duration(hours: 4)),
      ),
    );

    expect(pin.offersFor(cancelled), isFalse);
    expect(await pin(cancelled), ShortcutOutcome.notSupported);
    expect(shortcuts.pinned, isEmpty);
  });
}
