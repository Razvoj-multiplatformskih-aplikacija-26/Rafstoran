import 'package:domain/domain.dart';

import 'change_status.dart';
import 'clock.dart';
import 'ports/reservation_repository.dart';

final class CancelReservation {
  const CancelReservation({required this.reservations, required this.clock});

  final ReservationRepository reservations;
  final Clock clock;

  Future<Result<Reservation>> call({
    required ReservationId id,
    required User by,
    DateTime? recordedAt,
    String reason = '',
  }) async => switch (actionTime(by: by, recordedAt: recordedAt, now: clock.now())) {
    Failure(:final error) => Failure(error),
    Success(value: final at) => await changeStatus(
      reservations,
      id,
      by: by,
      change: (reservation) => cancelReservation(reservation, by: by, now: at, reason: reason),
    ),
  };
}
