import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/opening_hours_table.dart';

class HomePage extends StatelessComponent {
  const HomePage({required this.openingHours, super.key});

  final OpeningHours openingHours;

  @override
  Component build(BuildContext context) => .fragment([
    Document.head(
      meta: {
        'description': 'Rafstoran, restoran domaće kuhinje. Jelovnik, radno vreme i slobodni termini za rezervaciju.',
      },
      children: [
        script(attributes: {'type': 'application/ld+json'}, content: jsonEncode(_structuredData())),
      ],
    ),
    section([
      h1([.text('Rafstoran')]),
      p([
        .text(
          'Restoran domaće kuhinje. Ovde vidite jelovnik, radno vreme i slobodne termine; '
          'sto rezervišete u aplikaciji Rafstoran.',
        ),
      ]),
      p([
        a(href: '/termini', [.text('Slobodni termini')]),
        .text(' · '),
        a(href: '/meni', [.text('Jelovnik')]),
      ]),
    ]),
    section([
      h2([.text('Radno vreme')]),
      OpeningHoursTable(openingHours: openingHours),
    ]),
  ]);

  Map<String, Object?> _structuredData() => {
    '@context': 'https://schema.org',
    '@type': 'Restaurant',
    'name': 'Rafstoran',
    'servesCuisine': 'Srpska',
    'openingHoursSpecification': [
      for (var weekday = DateTime.monday; weekday <= DateTime.sunday; weekday++)
        if (openingHours.forWeekday(weekday) case final hours?)
          {
            '@type': 'OpeningHoursSpecification',
            'dayOfWeek': 'https://schema.org/${_schemaDays[weekday - 1]}',
            'opens': '${hours.open}',
            'closes': '${hours.close}',
          },
    ],
  };

  static const _schemaDays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
}
