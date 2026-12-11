import 'package:domain/domain.dart';
import 'package:domain/domain.dart' as domain;
import 'package:use_cases/use_cases.dart';

OpeningHours sampleOpeningHours() => OpeningHours({
  for (final weekday in [DateTime.monday, DateTime.tuesday, DateTime.wednesday, DateTime.thursday])
    weekday: const DayHours(open: LocalTime(12, 0), close: LocalTime(23, 0)),
  DateTime.friday: const DayHours(open: LocalTime(12, 0), close: LocalTime(24, 0)),
  DateTime.saturday: const DayHours(open: LocalTime(12, 0), close: LocalTime(24, 0)),
  DateTime.sunday: const DayHours(open: LocalTime(12, 0), close: LocalTime(22, 0)),
});

const _sampleTables = [
  DiningTable(id: DiningTableId('t-01'), label: 'S1', capacity: 2, area: TableArea.hall),
  DiningTable(id: DiningTableId('t-03'), label: 'S3', capacity: 4, area: TableArea.hall),
  DiningTable(id: DiningTableId('t-05'), label: 'S5', capacity: 6, area: TableArea.hall),
  DiningTable(id: DiningTableId('t-08'), label: 'T2', capacity: 4, area: TableArea.terrace),
  DiningTable(id: DiningTableId('t-12'), label: 'B2', capacity: 12, area: TableArea.garden),
];

MenuItem _dish(String id, String name, String description, MenuCategory category, int price) =>
    MenuItem(id: MenuItemId(id), name: name, description: description, category: category, priceInDinars: price);

final sampleMenu = [
  _dish('m-01', 'Proja sa kajmakom', 'Kukuruzna proja, mladi kajmak i ajvar.', MenuCategory.starters, 420),
  _dish('m-03', 'Čorba od pečenog paradajza', 'Paradajz sa roštilja, bosiljak i krutoni.', MenuCategory.starters, 380),
  _dish('m-04', 'Karađorđeva šnicla', 'Teleće meso punjeno kajmakom, pomfrit i tartar sos.', MenuCategory.mains, 1290),
  _dish('m-06', 'Rižoto sa vrganjima', 'Arborio pirinač, vrganji i parmezan.', MenuCategory.mains, 980),
  _dish('m-09', 'Tufahija', 'Kuvana jabuka punjena orasima, sa šlagom.', MenuCategory.desserts, 420),
  _dish('m-11', 'Domaća limunada', 'Limun, nana i med, 0,5 l.', MenuCategory.drinks, 290),
];

final class SampleSlots implements SlotRepository {
  SampleSlots({required this.clock});

  final Clock clock;
  late final _openingHours = sampleOpeningHours();

  @override
  Future<OpeningHours> openingHours() async => _openingHours;

  @override
  Future<List<SlotAvailability>> availableSlots({required DateTime localDay, required PartySize partySize}) async =>
      domain.availableSlots(
        openingHours: _openingHours,
        tables: _sampleTables,
        reservations: const [],
        localDay: localDay,
        partySize: partySize,
        now: clock.now(),
      );
}
