part of 'reservation_shortcut_bloc.dart';

sealed class ReservationShortcutEvent {
  const ReservationShortcutEvent();
}

final class ReservationShortcutRequested extends ReservationShortcutEvent {
  const ReservationShortcutRequested(this.reservation);

  final Reservation reservation;
}
