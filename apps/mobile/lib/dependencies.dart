import 'package:api_client/api_client.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'data/fake_restaurant.dart';
import 'data/fake_sessions.dart';
import 'data/home_screen_reservation_shortcuts.dart';

final class AppDependencies {
  AppDependencies({
    required this.clock,
    required ReservationRepository reservations,
    required SlotRepository slots,
    required SessionRepository sessions,
    required AccountRepository accounts,
    required ReservationShortcuts shortcuts,
    this.fakeRestaurant,
  }) : getAvailableSlots = GetAvailableSlots(slots: slots, clock: clock),
       createReservation = CreateReservation(reservations: reservations, slots: slots, clock: clock),
       getMyReservations = GetMyReservations(reservations: reservations),
       cancelReservation = CancelReservation(reservations: reservations, clock: clock),
       logIn = LogIn(sessions: sessions),
       restoreSession = RestoreSession(sessions: sessions),
       logOut = LogOut(sessions: sessions),
       deleteAccount = DeleteAccount(accounts: accounts),
       pinReservationShortcut = PinReservationShortcut(shortcuts: shortcuts, clock: clock),
       sessionExpirations = sessions.expirations;

  factory AppDependencies.server({
    required Uri baseUri,
    required TokenStore tokens,
    Clock clock = const SystemClock(),
  }) {
    final api = ApiClient(baseUri: baseUri, appVersion: appVersion, tokens: tokens);
    return AppDependencies(
      clock: clock,
      reservations: HttpReservationRepository(api),
      slots: HttpSlotRepository(api),
      sessions: HttpSessionRepository(api),
      accounts: HttpAccountRepository(api),
      shortcuts: HomeScreenReservationShortcuts(),
    );
  }

  factory AppDependencies.fake({
    Clock clock = const SystemClock(),
    Duration? latency,
    bool signedIn = true,
    ReservationShortcuts? shortcuts,
  }) {
    final restaurant = latency == null ? FakeRestaurant(clock: clock) : FakeRestaurant(clock: clock, latency: latency);
    final sessions = FakeSessions(guest, signedIn: signedIn);
    return AppDependencies(
      clock: clock,
      reservations: restaurant,
      slots: restaurant,
      sessions: sessions,
      accounts: sessions,
      shortcuts: shortcuts ?? HomeScreenReservationShortcuts(),
      fakeRestaurant: restaurant,
    );
  }

  static const appVersion = 'mobile/0.1.0+1';

  static const guest = User(id: UserId('u-guest'), name: 'Gost', role: Role.guest);

  final Clock clock;
  final GetAvailableSlots getAvailableSlots;
  final CreateReservation createReservation;
  final GetMyReservations getMyReservations;
  final CancelReservation cancelReservation;
  final LogIn logIn;
  final RestoreSession restoreSession;
  final LogOut logOut;
  final DeleteAccount deleteAccount;
  final PinReservationShortcut pinReservationShortcut;
  final Stream<void> sessionExpirations;
  final FakeRestaurant? fakeRestaurant;
}
