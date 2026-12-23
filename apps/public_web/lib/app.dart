import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:jaspr_router/jaspr_router.dart';

import 'components/site_header.dart';
import 'data/restaurant.dart';
import 'pages/account_deletion_page.dart';
import 'pages/dish_page.dart';
import 'pages/home_page.dart';
import 'pages/menu_page.dart';
import 'pages/not_found_page.dart';
import 'pages/privacy_page.dart';
import 'pages/slots_page.dart';

class App extends StatelessComponent {
  const App({required this.restaurant, super.key});

  final Restaurant restaurant;

  @override
  Component build(BuildContext context) => .fragment([
    const SiteHeader(),
    main_([
      Router(
        routes: [
          Route(
            path: '/',
            title: 'Rafstoran',
            builder: (context, state) => HomePage(openingHours: restaurant.openingHours),
          ),
          Route(
            path: '/meni',
            title: 'Jelovnik · Rafstoran',
            builder: (context, state) => MenuPage(menu: restaurant.menu),
          ),
          for (final dish in restaurant.menu)
            Route(
              path: dishPath(dish),
              title: '${dish.name} · Jelovnik · Rafstoran',
              builder: (context, state) => DishPage(dish: dish),
            ),
          Route(
            path: '/termini',
            title: 'Slobodni termini · Rafstoran',
            builder: (context, state) => SlotsPage(serverAddress: sampleData ? null : serverAddress),
          ),
          Route(
            path: '/privatnost',
            title: 'Pravila privatnosti · Rafstoran',
            builder: (context, state) => const PrivacyPage(),
          ),
          Route(
            path: '/brisanje-naloga',
            title: 'Brisanje naloga · Rafstoran',
            builder: (context, state) => const AccountDeletionPage(),
          ),
          Route(
            path: '/404.html',
            title: 'Stranica nije pronađena · Rafstoran',
            builder: (context, state) => const NotFoundPage(),
          ),
        ],
        errorBuilder: (context, state) => const NotFoundPage(),
      ),
    ]),
    footer(classes: 'site-footer', [
      p([.text('Rafstoran je primer sa predmeta Razvoj multiplatformskih aplikacija na RAF-u.')]),
      nav(
        attributes: {'aria-label': 'Podaci i nalog'},
        [
          a(href: '/privatnost', [.text('Pravila privatnosti')]),
          a(href: '/brisanje-naloga', [.text('Brisanje naloga')]),
        ],
      ),
    ]),
  ]);

  @css
  static List<StyleRule> get styles => [
    css('.site-footer').styles(
      padding: .all(const Unit.variable('--space-lg')),
      margin: .only(top: const Unit.variable('--space-huge')),
      textAlign: .center,
      color: const Color.variable('--color-on-surface-variant'),
      fontSize: 0.875.rem,
    ),
    css('.site-footer nav')
        .styles(display: .flex, justifyContent: .center, gap: Gap.all(const Unit.variable('--space-lg'))),
  ];
}
