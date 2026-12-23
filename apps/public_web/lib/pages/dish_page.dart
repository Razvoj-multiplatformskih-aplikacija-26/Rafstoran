import 'package:domain/domain.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:texts/texts.dart';

String dishPath(MenuItem dish) => '/meni/${dish.id.value}';

class DishPage extends StatelessComponent {
  const DishPage({required this.dish, super.key});

  final MenuItem dish;

  @override
  Component build(BuildContext context) => .fragment([
    Document.head(
      meta: {
        'description': '${dish.name}: ${dish.description} ${priceLabel(dish.priceInDinars)}, u restoranu Rafstoran.',
      },
    ),
    p([
      a(href: '/meni', [.text('Jelovnik')]),
      .text(' · ${dish.category.label}'),
    ]),
    h1([.text(dish.name)]),
    p([.text(dish.description)]),
    p([
      strong([.text(priceLabel(dish.priceInDinars))]),
      .text(', sa PDV-om.'),
    ]),
  ]);
}
