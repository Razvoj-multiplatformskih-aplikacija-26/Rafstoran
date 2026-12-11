import 'package:domain/domain.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:test/test.dart';
import 'package:texts/texts.dart';
import 'package:use_cases/use_cases.dart';

void main() {
  setUpAll(() async {
    initializeDomainTimeZones();
    await initializeDateFormatting(serbianLatin);
  });

  test('Serbian plural forms follow the number', () {
    expect(freeTablesLabel(1), '1 slobodan sto');
    expect(freeTablesLabel(3), '3 slobodna stola');
    expect(freeTablesLabel(5), '5 slobodnih stolova');
    expect(freeTablesLabel(21), '21 slobodan sto');
    expect(peopleLabel(2), '2 osobe');
    expect(peopleLabel(12), '12 osoba');
  });

  test('times are shown in the restaurant time zone', () {
    final winterEvening = DateTime.utc(2026, 12, 17, 19);
    final summerEvening = DateTime.utc(2026, 7, 17, 18);
    expect(formatTime(winterEvening), '20:00');
    expect(formatTime(summerEvening), '20:00');
    expect(formatDateAndTime(winterEvening), 'četvrtak, 17. decembar u 20:00');
  });

  test('every status and failure has a Serbian text', () {
    expect(const Pending().label, 'Na čekanju');
    expect(
      failureMessage(const RepositoryException('timeout', failure: RepositoryFailure.unreachable)),
      serverUnreachableMessage,
    );
    expect(const SlotInPast().message, 'Termin je prošao.');
  });

  test('menu texts: categories, prices with a thousands dot, weekdays from Monday', () {
    expect(MenuCategory.mains.label, 'Glavna jela');
    expect(priceLabel(1290), '1.290 din.');
    expect(priceLabel(180), '180 din.');
    expect(weekdayName(DateTime.monday), 'Ponedeljak');
    expect(weekdayName(DateTime.sunday), 'Nedelja');
  });
}
