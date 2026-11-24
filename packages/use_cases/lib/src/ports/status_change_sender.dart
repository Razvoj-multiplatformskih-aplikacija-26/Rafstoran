import 'package:domain/domain.dart';

abstract interface class StatusChangeSender {
  Future<Result<Reservation>> send(ReservationId id, ReservationStatus status, {required String idempotencyKey});
}
