part of 'reservation_shortcut_bloc.dart';

sealed class ReservationShortcutState extends Equatable {
  const ReservationShortcutState();

  @override
  List<Object?> get props => [];

  @override
  String toString() => '$runtimeType';
}

final class ReservationShortcutIdle extends ReservationShortcutState {
  const ReservationShortcutIdle();
}

final class ReservationShortcutPinning extends ReservationShortcutState {
  const ReservationShortcutPinning();
}

final class ReservationShortcutFinished extends ReservationShortcutState {
  const ReservationShortcutFinished(this.outcome);

  final ShortcutOutcome outcome;

  @override
  List<Object?> get props => [outcome];

  @override
  String toString() => 'ReservationShortcutFinished(${outcome.name})';
}

final class ReservationShortcutFailed extends ReservationShortcutState {
  const ReservationShortcutFailed(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}
