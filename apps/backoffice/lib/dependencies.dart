import 'package:api_client/api_client.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'data/fake_schedule.dart';
import 'data/fake_sessions.dart';

final class BackofficeDependencies {
  BackofficeDependencies({
    required this.clock,
    required ScheduleFeed schedules,
    required ReservationRepository reservations,
    required SlotRepository slots,
    required SessionRepository sessions,
    this.fakeSchedule,
    this.queuesChanges = false,
  }) : watchDailySchedule = WatchDailySchedule(feed: schedules),
       refreshDailySchedule = RefreshDailySchedule(feed: schedules),
       acknowledgeRejection = AcknowledgeRejection(feed: schedules),
       getAvailableSlots = GetAvailableSlots(slots: slots, clock: clock),
       createReservation = CreateReservation(reservations: reservations, slots: slots, clock: clock),
       confirmReservation = ConfirmReservation(reservations: reservations, clock: clock),
       recordArrival = RecordArrival(reservations: reservations, clock: clock),
       recordNoShow = RecordNoShow(reservations: reservations, clock: clock),
       cancelReservation = CancelReservation(reservations: reservations, clock: clock),
       logIn = LogIn(sessions: sessions),
       restoreSession = RestoreSession(sessions: sessions),
       logOut = LogOut(sessions: sessions),
       sessionExpirations = sessions.expirations;

  factory BackofficeDependencies.server({
    required Uri baseUri,
    required TokenStore tokens,
    Clock clock = const SystemClock(),
  }) {
    final api = ApiClient(baseUri: baseUri, appVersion: appVersion, tokens: tokens);
    return BackofficeDependencies(
      clock: clock,
      schedules: OnlineScheduleFeed(schedules: HttpScheduleRepository(api), clock: clock),
      reservations: HttpReservationRepository(api),
      slots: HttpSlotRepository(api),
      sessions: HttpSessionRepository(api),
    );
  }

  factory BackofficeDependencies.fake({
    Clock clock = const SystemClock(),
    Duration? latency,
    User staff = staffManager,
  }) {
    final schedule = latency == null ? FakeSchedule(clock: clock) : FakeSchedule(clock: clock, latency: latency);
    return BackofficeDependencies(
      clock: clock,
      schedules: OnlineScheduleFeed(schedules: schedule, clock: clock),
      reservations: schedule,
      slots: schedule,
      sessions: FakeSessions(staff),
      fakeSchedule: schedule,
    );
  }

  static const appVersion = 'backoffice/0.1.0+1';

  final Clock clock;
  final WatchDailySchedule watchDailySchedule;
  final RefreshDailySchedule refreshDailySchedule;
  final AcknowledgeRejection acknowledgeRejection;
  final GetAvailableSlots getAvailableSlots;
  final CreateReservation createReservation;
  final ConfirmReservation confirmReservation;
  final RecordArrival recordArrival;
  final RecordNoShow recordNoShow;
  final CancelReservation cancelReservation;
  final LogIn logIn;
  final RestoreSession restoreSession;
  final LogOut logOut;
  final Stream<void> sessionExpirations;
  final FakeSchedule? fakeSchedule;

  final bool queuesChanges;
}
