import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_screen_shortcut/home_screen_shortcut.dart';
import 'package:mobile/data/home_screen_reservation_shortcuts.dart';
import 'package:use_cases/use_cases.dart';

import 'support.dart';

final class AnsweringShortcuts implements ReservationShortcuts {
  AnsweringShortcuts(this.answer);

  final ShortcutOutcome answer;
  final pinned = <ReservationId>[];

  @override
  Future<ShortcutOutcome> pin(Reservation reservation) async {
    pinned.add(reservation.id);
    return answer;
  }
}

final class RecordingPinner implements ShortcutPinner {
  final shortcuts = <HomeShortcut>[];

  @override
  Future<PinOutcome> pin(HomeShortcut shortcut) async {
    shortcuts.add(shortcut);
    return PinOutcome.requested;
  }
}

Future<void> openFirstUpcomingReservation(WidgetTester tester) async {
  await openMyReservations(tester);
  final firstCard = find.byType(Card).first;
  await tester.tap(find.descendant(of: firstCard, matching: find.byType(Text)).first);
  await settle(tester);
}

void main() {
  setUpAll(initializeTestEnvironment);

  testWidgets('a device without pinned shortcuts says so after the guest asks for one', (tester) async {
    usePhoneSize(tester);
    final shortcuts = AnsweringShortcuts(ShortcutOutcome.notSupported);
    await tester.pumpWidget(appWith(fakeDependencies(shortcuts: shortcuts)));
    await settle(tester);
    await openFirstUpcomingReservation(tester);

    await tester.tap(find.text('Dodaj na početni ekran'));
    await settle(tester);

    expect(shortcuts.pinned, hasLength(1));
    expect(find.text('Prečica nije dostupna na ovom uređaju.'), findsOneWidget);
  });

  testWidgets('a launcher that shows its own confirmation gets no extra notice', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(appWith(fakeDependencies(shortcuts: AnsweringShortcuts(ShortcutOutcome.requested))));
    await settle(tester);
    await openFirstUpcomingReservation(tester);

    await tester.tap(find.text('Dodaj na početni ekran'));
    await settle(tester);

    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('on iOS the button names quick actions and the guest learns where the shortcut went', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(appWith(fakeDependencies(shortcuts: AnsweringShortcuts(ShortcutOutcome.added))));
    await settle(tester);
    await openFirstUpcomingReservation(tester);

    await tester.tap(find.text('Dodaj u brze radnje'));
    await settle(tester);

    expect(find.text('Prečica je dodata. Zadržite prst na ikonici Rafstorana na početnom ekranu.'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  test('the shortcut opens the reservation route and names the table time in restaurant time', () async {
    final pinner = RecordingPinner();
    final reservation = Reservation(
      id: const ReservationId('r-7'),
      guest: const AccountGuest(UserId('u-guest')),
      slot: TimeSlot.existing(DateTime.utc(2026, 12, 4, 19)),
      partySize: PartySize.parse(2).valueOrNull!,
      createdAt: DateTime.utc(2026, 11, 27, 10),
    );

    expect(await HomeScreenReservationShortcuts(pinner: pinner).pin(reservation), ShortcutOutcome.requested);
    final shortcut = pinner.shortcuts.single;
    expect(shortcut.id, 'reservation-r-7');
    expect(shortcut.link.path, '/reservations/r-7');
    expect((shortcut.shortLabel, shortcut.longLabel), ('Sto 20:00', 'Pet, 4. dec u 20:00'));
  });
}
