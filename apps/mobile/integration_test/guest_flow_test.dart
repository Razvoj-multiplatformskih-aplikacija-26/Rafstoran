import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mobile/app.dart';
import 'package:mobile/dependencies.dart';
import 'package:ui/ui.dart';

Future<void> waitFor(WidgetTester tester, Finder finder, {Duration timeout = const Duration(seconds: 10)}) async {
  final deadline = DateTime.now().add(timeout);
  while (finder.evaluate().isEmpty) {
    if (DateTime.now().isAfter(deadline)) throw TestFailure('$finder did not appear within $timeout');
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    initializeDomainTimeZones();
    await initializeDateFormatting(serbianLatin);
  });

  testWidgets('a guest books a table for tomorrow and cancels it', (tester) async {
    await tester.pumpWidget(
      RafstoranApp(dependencies: AppDependencies.fake(latency: const Duration(milliseconds: 300))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sutra'));
    await tester.pumpAndSettle();
    final firstSlot = find.bySemanticsLabel(RegExp(r'^\d\d:\d\d, \d+ slobod')).first;
    final time = tester.getSemantics(firstSlot).label.substring(0, 5);
    await tester.tap(firstSlot);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rezerviši'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Potvrdi rezervaciju'));
    await waitFor(tester, find.text('Rezervacija je poslata. Čeka potvrdu osoblja.'));

    final tomorrow = addDays(restaurantDay(DateTime.now()), 1);
    final cancel = find.bySemanticsLabel('Otkaži rezervaciju, ${capitalize(formatLongDate(tomorrow))} u $time');
    await waitFor(tester, cancel);
    await tester.ensureVisible(cancel);
    await tester.pumpAndSettle();
    await tester.tap(cancel);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Otkaži rezervaciju'));

    await waitFor(tester, find.text('Rezervacija je otkazana.'));
  });
}
