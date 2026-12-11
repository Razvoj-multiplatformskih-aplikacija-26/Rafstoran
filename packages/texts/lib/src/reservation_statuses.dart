import 'package:domain/domain.dart';

extension ReservationStatusLabel on ReservationStatus {
  String get label => switch (this) {
    Pending() => 'Na čekanju',
    Confirmed() => 'Potvrđena',
    Cancelled() => 'Otkazana',
    Arrived() => 'Gost stigao',
    NoShow() => 'Gost nije došao',
    UnknownStatus() => 'Nepoznat status',
  };
}
