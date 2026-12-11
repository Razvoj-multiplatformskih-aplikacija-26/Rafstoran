import 'json.dart';

final class ReservationStatusDto {
  const ReservationStatusDto({required this.kind, this.by, this.at, this.reason});

  static const pending = 'pending';
  static const confirmed = 'confirmed';
  static const cancelled = 'cancelled';
  static const arrived = 'arrived';
  static const noShow = 'no-show';
  static const kinds = {pending, confirmed, cancelled, arrived, noShow};

  final String kind;
  final String? by;
  final DateTime? at;
  final String? reason;

  Map<String, Object?> toJson() => {
    'kind': kind,
    'by': ?by,
    if (at case final at?) 'at': instantToJson(at),
    'reason': ?reason,
  };

  factory ReservationStatusDto.fromJson(Map<String, Object?> json) => ReservationStatusDto(
    kind: jsonString(json, 'kind'),
    by: jsonOptionalString(json, 'by'),
    at: jsonOptionalInstant(json, 'at'),
    reason: jsonOptionalString(json, 'reason'),
  );
}

final class GuestDto {
  const GuestDto({required this.kind, this.id, this.name, this.phone});

  static const account = 'account';
  static const contact = 'contact';
  static const deletedAccount = 'deleted-account';

  final String kind;
  final String? id;
  final String? name;
  final String? phone;

  Map<String, Object?> toJson() => {'kind': kind, 'id': ?id, 'name': ?name, 'phone': ?phone};

  factory GuestDto.fromJson(Map<String, Object?> json) => GuestDto(
    kind: jsonString(json, 'kind'),
    id: jsonOptionalString(json, 'id'),
    name: jsonOptionalString(json, 'name'),
    phone: jsonOptionalString(json, 'phone'),
  );
}

final class ReservationDto {
  const ReservationDto({
    required this.id,
    required this.guest,
    required this.start,
    required this.partySize,
    required this.status,
    required this.createdAt,
    this.note,
    this.tableId,
    this.enteredBy,
  });

  final String id;
  final GuestDto guest;
  final DateTime start;
  final int partySize;
  final ReservationStatusDto status;
  final DateTime createdAt;
  final String? note;
  final String? tableId;
  final String? enteredBy;

  Map<String, Object?> toJson() => {
    'id': id,
    'guest': guest.toJson(),
    'start': instantToJson(start),
    'partySize': partySize,
    'status': status.toJson(),
    'createdAt': instantToJson(createdAt),
    'note': ?note,
    'tableId': ?tableId,
    'enteredBy': ?enteredBy,
  };

  factory ReservationDto.fromJson(Map<String, Object?> json) => ReservationDto(
    id: jsonString(json, 'id'),
    guest: GuestDto.fromJson(jsonObject(json['guest'])),
    start: jsonInstant(json, 'start'),
    partySize: jsonInt(json, 'partySize'),
    status: ReservationStatusDto.fromJson(jsonObject(json['status'])),
    createdAt: jsonInstant(json, 'createdAt'),
    note: jsonOptionalString(json, 'note'),
    tableId: jsonOptionalString(json, 'tableId'),
    enteredBy: jsonOptionalString(json, 'enteredBy'),
  );
}

final class NewReservationDto {
  const NewReservationDto({required this.start, required this.partySize, this.guest, this.note});

  final GuestDto? guest;
  final DateTime start;
  final int partySize;
  final String? note;

  Map<String, Object?> toJson() => {
    if (guest case final guest?) 'guest': guest.toJson(),
    'start': instantToJson(start),
    'partySize': partySize,
    'note': ?note,
  };

  factory NewReservationDto.fromJson(Map<String, Object?> json) => NewReservationDto(
    guest: json['guest'] == null ? null : GuestDto.fromJson(jsonObject(json['guest'])),
    start: jsonInstant(json, 'start'),
    partySize: jsonInt(json, 'partySize'),
    note: jsonOptionalString(json, 'note'),
  );
}

final class CancellationDto {
  const CancellationDto({required this.reason, this.recordedAt});

  final String reason;
  final DateTime? recordedAt;

  Map<String, Object?> toJson() => {'reason': reason, if (recordedAt case final at?) 'recordedAt': instantToJson(at)};

  factory CancellationDto.fromJson(Map<String, Object?> json) =>
      CancellationDto(reason: jsonString(json, 'reason'), recordedAt: jsonOptionalInstant(json, 'recordedAt'));
}

final class StatusChangeDto {
  const StatusChangeDto({this.recordedAt});

  final DateTime? recordedAt;

  Map<String, Object?> toJson() => {if (recordedAt case final at?) 'recordedAt': instantToJson(at)};

  factory StatusChangeDto.fromJson(Map<String, Object?> json) =>
      StatusChangeDto(recordedAt: jsonOptionalInstant(json, 'recordedAt'));
}
