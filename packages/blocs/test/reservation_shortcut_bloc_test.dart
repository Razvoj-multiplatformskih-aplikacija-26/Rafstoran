import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

final class LauncherShortcuts implements ReservationShortcuts {
  LauncherShortcuts(this.answer);

  final Future<ShortcutOutcome> Function() answer;
  var requests = 0;

  @override
  Future<ShortcutOutcome> pin(Reservation reservation) {
    requests++;
    return answer();
  }
}

void main() {
  final evening = DateTime.utc(2026, 12, 4, 19);
  final clock = FixedClock(evening.subtract(const Duration(days: 1)));
  final reservation = Reservation(
    id: const ReservationId('r-1'),
    guest: const AccountGuest(UserId('u-guest')),
    slot: TimeSlot.existing(evening),
    partySize: PartySize.parse(2).valueOrNull!,
    createdAt: DateTime.utc(2026, 11, 27, 10),
  );

  ReservationShortcutBloc blocWith(ReservationShortcuts shortcuts) => ReservationShortcutBloc(
    pinReservationShortcut: PinReservationShortcut(shortcuts: shortcuts, clock: clock),
  );

  blocTest<ReservationShortcutBloc, ReservationShortcutState>(
    'a request shows progress and ends with the answer from the platform',
    build: () => blocWith(LauncherShortcuts(() async => ShortcutOutcome.requested)),
    act: (bloc) => bloc.add(ReservationShortcutRequested(reservation)),
    expect: () => const [ReservationShortcutPinning(), ReservationShortcutFinished(ShortcutOutcome.requested)],
  );

  final launcherError = Exception('launcher crashed');
  blocTest<ReservationShortcutBloc, ReservationShortcutState>(
    'a platform error ends in a failure the screen can report',
    build: () => blocWith(LauncherShortcuts(() async => throw launcherError)),
    act: (bloc) => bloc.add(ReservationShortcutRequested(reservation)),
    expect: () => [const ReservationShortcutPinning(), ReservationShortcutFailed(launcherError)],
  );

  late LauncherShortcuts slowLauncher;
  final answer = Completer<ShortcutOutcome>();
  blocTest<ReservationShortcutBloc, ReservationShortcutState>(
    'a second tap while the platform is still answering sends nothing',
    build: () => blocWith(slowLauncher = LauncherShortcuts(() => answer.future)),
    act: (bloc) async {
      bloc
        ..add(ReservationShortcutRequested(reservation))
        ..add(ReservationShortcutRequested(reservation));
      await Future<void>.delayed(Duration.zero);
      answer.complete(ShortcutOutcome.unknown);
    },
    expect: () => const [ReservationShortcutPinning(), ReservationShortcutFinished(ShortcutOutcome.unknown)],
    verify: (_) => expect(slowLauncher.requests, 1),
  );
}
