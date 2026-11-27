import 'package:domain/domain.dart';

enum ShortcutOutcome { requested, notSupported, unknown }

abstract interface class ReservationShortcuts {
  Future<ShortcutOutcome> pin(Reservation reservation);
}
