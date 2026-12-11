import 'package:domain/domain.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:texts/texts.dart';

class OpeningHoursTable extends StatelessComponent {
  const OpeningHoursTable({required this.openingHours, super.key});

  final OpeningHours openingHours;

  @override
  Component build(BuildContext context) => table(classes: 'opening-hours', [
    tbody([
      for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++)
        tr([
          th(attributes: {'scope': 'row'}, [.text(weekdayName(weekday))]),
          td([.text(openingHours.forWeekday(weekday)?.toString() ?? 'Zatvoreno')]),
        ]),
    ]),
  ]);

  @css
  static List<StyleRule> get styles => [
    css('.opening-hours', [
      css('&').styles(raw: {'border-collapse': 'collapse'}),
      css('th, td').styles(
        padding: .symmetric(vertical: const Unit.variable('--space-sm'), horizontal: const Unit.variable('--space-md')),
        textAlign: .left,
        raw: {'border-bottom': '1px solid var(--color-outline-variant)'},
      ),
      css('th').styles(fontWeight: .w600),
    ]),
  ];
}
