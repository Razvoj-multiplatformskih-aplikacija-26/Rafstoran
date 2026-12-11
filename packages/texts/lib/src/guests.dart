import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

const deletedAccountGuest = 'Obrisan nalog';

extension GuestLabel on DailySchedule {
  String guestLabelOf(Reservation reservation) => switch (reservation.guest) {
    DeletedAccountGuest() => deletedAccountGuest,
    _ => guestNameOf(reservation) ?? 'Gost',
  };
}
