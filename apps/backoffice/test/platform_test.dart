import 'package:backoffice/widgets/schedule_grid.dart';
import 'package:backoffice/widgets/schedule_list.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

final desktops = TargetPlatformVariant({TargetPlatform.macOS, TargetPlatform.windows, TargetPlatform.linux});

void main() {
  setUpAll(initializeTestEnvironment);

  testWidgets('the command palette opens with ⌘K on macOS and with Ctrl+K on Windows and Linux', (tester) async {
    useWindow(tester, width: 1440, height: 900);
    await pumpBackoffice(tester);
    final apple = defaultTargetPlatform == TargetPlatform.macOS;
    final other = apple ? LogicalKeyboardKey.controlLeft : LogicalKeyboardKey.metaLeft;
    final own = apple ? LogicalKeyboardKey.metaLeft : LogicalKeyboardKey.controlLeft;

    await tester.sendKeyDownEvent(other);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(other);
    await settle(tester);
    expect(find.text('Komanda ili rezervacija'), findsNothing);

    await tester.sendKeyDownEvent(own);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(own);
    await settle(tester);
    expect(find.text('Komanda ili rezervacija'), findsOneWidget);
  }, variant: desktops);

  testWidgets('the layout follows the window width, the same on every desktop platform', (tester) async {
    useWindow(tester, width: 1440, height: 900);
    await pumpBackoffice(tester);
    expect(find.byType(ScheduleGrid), findsOneWidget);

    useWindow(tester, width: 600, height: 900);
    await settle(tester);
    expect(find.byType(ScheduleList), findsOneWidget);
    expect(find.byType(ScheduleGrid), findsNothing);
  }, variant: desktops);
}
