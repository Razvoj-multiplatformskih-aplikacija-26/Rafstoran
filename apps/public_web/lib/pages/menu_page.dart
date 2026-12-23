import 'package:domain/domain.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:texts/texts.dart';

import 'dish_page.dart';

class MenuPage extends StatelessComponent {
  const MenuPage({required this.menu, super.key});

  final List<MenuItem> menu;

  @override
  Component build(BuildContext context) => .fragment([
    const Document.head(
      meta: {'description': 'Jelovnik restorana Rafstoran: predjela, glavna jela, dezerti i pića sa cenama.'},
    ),
    h1([.text('Jelovnik')]),
    p([.text('Cene su u dinarima, sa PDV-om.')]),
    for (final (category, dishes) in menuByCategory(menu))
      section([
        h2([.text(category.label)]),
        ul(classes: 'menu', [
          for (final dish in dishes)
            li([
              div([
                h3([
                  a(href: dishPath(dish), [.text(dish.name)]),
                ]),
                p([.text(dish.description)]),
              ]),
              span(classes: 'price', [.text(priceLabel(dish.priceInDinars))]),
            ]),
        ]),
      ]),
  ]);

  @css
  static List<StyleRule> get styles => [
    css('.menu', [
      css('&').styles(padding: .zero, raw: {'list-style': 'none'}),
      css('li').styles(
        display: .flex,
        padding: .symmetric(vertical: const Unit.variable('--space-md')),
        justifyContent: .spaceBetween,
        gap: Gap.all(const Unit.variable('--space-lg')),
        raw: {'border-bottom': '1px solid var(--color-outline-variant)'},
      ),
      css('h3').styles(margin: .zero, fontSize: 1.1.rem),
      css('p').styles(
        margin: .only(top: 0.25.rem),
        color: const Color.variable('--color-on-surface-variant'),
      ),
      css('.price').styles(fontWeight: .w600, whiteSpace: .noWrap),
    ]),
  ];
}
