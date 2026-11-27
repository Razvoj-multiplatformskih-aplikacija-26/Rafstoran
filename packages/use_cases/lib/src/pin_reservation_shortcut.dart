import 'package:domain/domain.dart';

import 'clock.dart';
import 'ports/reservation_shortcuts.dart';

final class PinReservationShortcut {
  const PinReservationShortcut({required this.shortcuts, required this.clock});

  final ReservationShortcuts shortcuts;
  final Clock clock;

  bool offersFor(Reservation reservation) => !reservation.status.isFinal && reservation.slot.end.isAfter(clock.now());

  Future<ShortcutOutcome> call(Reservation reservation) async {
    if (!offersFor(reservation)) return ShortcutOutcome.notSupported;
    return shortcuts.pin(reservation);
  }
}
