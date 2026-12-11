import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  setUpAll(initializeTestEnvironment);

  testWidgets('a guest finds account deletion next to their reservations and ends up signed out', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(appWith(fakeDependencies()));
    await settle(tester);
    await openMyReservations(tester);

    await tester.tap(find.byTooltip('Nalog'));
    await settle(tester);
    expect(find.text('Brisanje naloga'), findsOneWidget);

    await tester.tap(find.text('Obriši nalog'));
    await settle(tester);
    expect(find.text('Lozinka nije tačna.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'rafstoran-demo');
    await tester.tap(find.text('Obriši nalog'));
    await settle(tester);

    expect(find.text('Nalog je obrisan.'), findsOneWidget);
    expect(find.text('Brisanje naloga'), findsNothing);
    expect(find.byTooltip('Nalog'), findsNothing);
    expect(find.byTooltip('Odjavi se'), findsNothing);
  });
}
