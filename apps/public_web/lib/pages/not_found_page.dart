import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class NotFoundPage extends StatelessComponent {
  const NotFoundPage({super.key});

  @override
  Component build(BuildContext context) => .fragment([
    const Document.head(meta: {'description': 'Na ovoj adresi sajta Rafstoran nema stranice.', 'robots': 'noindex'}),
    h1([.text('Stranica nije pronađena')]),
    p([.text('Na ovoj adresi nema stranice. Jelo je možda skinuto sa jelovnika, ili je adresa pogrešno upisana.')]),
    p([
      a(href: '/meni', [.text('Jelovnik')]),
      .text(' · '),
      a(href: '/', [.text('Početna')]),
    ]),
  ]);
}
