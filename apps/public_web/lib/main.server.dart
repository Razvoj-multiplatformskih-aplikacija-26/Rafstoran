import 'package:domain/domain.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';
import 'package:texts/texts.dart';

import 'app.dart';
import 'data/restaurant.dart';
import 'main.server.options.dart';
import 'styles/brand.dart';

Future<void> main() async {
  initializeDomainTimeZones();
  await initializeDateFormatting(serbianLatin);
  final restaurant = await loadRestaurant();
  Jaspr.initializeApp(options: defaultServerOptions);
  runApp(
    Document(
      lang: 'sr-Latn',
      title: 'Rafstoran',
      meta: {'theme-color': cssColor(0xFF14233B), 'color-scheme': 'light dark'},
      head: [
        link(rel: 'icon', href: '/favicon.svg', type: 'image/svg+xml'),
        link(rel: 'stylesheet', href: '/fonts/fonts.css'),
      ],
      styles: brandStyles,
      body: App(restaurant: restaurant),
    ),
  );
}
