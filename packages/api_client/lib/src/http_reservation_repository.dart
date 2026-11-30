import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'api_client.dart';

final class HttpReservationRepository implements ReservationRepository, StatusChangeSender {
  const HttpReservationRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Reservation>> reservationsOf(UserId guestId) async {
    final answer = await _api.get(ApiPaths.reservationsOfGuest(guestId.value));
    return accepted(answer, (json) => [for (final item in objects(json)) _reservation(item)]);
  }

  @override
  Future<Reservation?> find(ReservationId id) async {
    final answer = await _api.get(ApiPaths.reservation(id.value));
    if (answer case ApiRejected(error: NotFound())) return null;
    return accepted(answer, _reservation);
  }

  @override
  Future<Result<Reservation>> create(ReservationRequest request) async {
    final body = NewReservationDto(
      guest: request.guest.toDto(),
      start: request.slot.start,
      partySize: request.partySize.value,
      note: request.note?.text,
    );
    return resultOf(await _api.post(ApiPaths.reservations, body: body.toJson()), _reservation);
  }

  @override
  Future<Result<Reservation>> save(Reservation reservation, {required ReservationStatus from}) async =>
      resultOf(await _change(reservation.id, reservation.status), _reservation);

  @override
  Future<Result<Reservation>> send(ReservationId id, ReservationStatus status, {required String idempotencyKey}) async {
    final answer = await _change(id, status, recorded: true, headers: {ApiHeaders.idempotencyKey: idempotencyKey});
    if (answer case ApiAccepted(replayed: true)) {
      try {
        if (await find(id) case final current?) return Success(current);
      } on RepositoryException {
        return resultOf(answer, _reservation);
      }
    }
    return resultOf(answer, _reservation);
  }

  Future<ApiAnswer> _change(
    ReservationId reservation,
    ReservationStatus status, {
    bool recorded = false,
    Map<String, String> headers = const {},
  }) async {
    final id = reservation.value;
    final change = recorded ? StatusChangeDto(recordedAt: _recordedAt(status)).toJson() : null;
    final answer = await switch (status) {
      Confirmed() => _api.post(ApiPaths.confirmation(id), body: change, headers: headers),
      Cancelled(:final reason, :final at) => _api.post(
        ApiPaths.cancellation(id),
        body: CancellationDto(reason: reason, recordedAt: recorded ? at : null).toJson(),
        headers: headers,
      ),
      Arrived() => _api.post(ApiPaths.arrival(id), body: change, headers: headers),
      NoShow() => _api.post(ApiPaths.noShow(id), body: change, headers: headers),
      Pending() => throw ArgumentError.value(status, 'status', 'A pending reservation is created, not saved'),
      UnknownStatus() => throw ArgumentError.value(status, 'status', 'A client cannot set a status it does not know'),
    };
    return answer;
  }

  static DateTime? _recordedAt(ReservationStatus status) => switch (status) {
    Confirmed(:final at) || Cancelled(:final at) || NoShow(:final at) => at,
    Arrived(:final arrivedAt) => arrivedAt,
    Pending() || UnknownStatus() => null,
  };

  Reservation _reservation(Object? json) => ReservationDto.fromJson(object(json)).toDomain();
}
