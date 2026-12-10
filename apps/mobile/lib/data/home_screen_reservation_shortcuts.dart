import 'package:domain/domain.dart';
import 'package:home_screen_shortcut/home_screen_shortcut.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

final class HomeScreenReservationShortcuts implements ReservationShortcuts {
  HomeScreenReservationShortcuts({this.pinner});

  final ShortcutPinner? pinner;

  static Uri linkTo(ReservationId id) => Uri(scheme: 'rafstoran', host: 'app', path: '/reservations/${id.value}');

  @override
  Future<ShortcutOutcome> pin(Reservation reservation) async {
    final start = reservation.slot.start;
    final shortcut = HomeShortcut(
      id: 'reservation-${reservation.id.value}',
      shortLabel: 'Sto ${formatTime(start)}',
      longLabel: '${formatShortDate(restaurantTime(start))} u ${formatTime(start)}',
      link: linkTo(reservation.id),
    );
    return switch (await (pinner ?? ShortcutPlatform.instance).pin(shortcut)) {
      PinOutcome.requested => ShortcutOutcome.requested,
      PinOutcome.added => ShortcutOutcome.added,
      PinOutcome.notSupported => ShortcutOutcome.notSupported,
      PinOutcome.unknown => ShortcutOutcome.unknown,
    };
  }
}
