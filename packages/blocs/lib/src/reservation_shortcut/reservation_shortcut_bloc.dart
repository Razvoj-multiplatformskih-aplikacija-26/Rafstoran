import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:equatable/equatable.dart';
import 'package:use_cases/use_cases.dart';

part 'reservation_shortcut_event.dart';
part 'reservation_shortcut_state.dart';

final class ReservationShortcutBloc extends Bloc<ReservationShortcutEvent, ReservationShortcutState> {
  ReservationShortcutBloc({required this.pinReservationShortcut}) : super(const ReservationShortcutIdle()) {
    on<ReservationShortcutRequested>(_onRequested);
  }

  final PinReservationShortcut pinReservationShortcut;

  bool offersFor(Reservation reservation) => pinReservationShortcut.offersFor(reservation);

  Future<void> _onRequested(ReservationShortcutRequested event, Emitter<ReservationShortcutState> emit) async {
    if (state is ReservationShortcutPinning) return;
    emit(const ReservationShortcutPinning());
    try {
      emit(ReservationShortcutFinished(await pinReservationShortcut(event.reservation)));
    } on Exception catch (cause) {
      emit(ReservationShortcutFailed(cause));
    }
  }
}
