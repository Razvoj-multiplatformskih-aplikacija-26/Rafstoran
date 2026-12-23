import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class SiteHeader extends StatelessComponent {
  const SiteHeader({super.key});

  static const links = [
    (path: '/', label: 'Početna'),
    (path: '/meni', label: 'Jelovnik'),
    (path: '/termini', label: 'Termini'),
  ];

  @override
  Component build(BuildContext context) {
    final current = context.url;
    return header(classes: 'site-header', [
      a(href: '/', classes: 'brand', [.text('Rafstoran')]),
      nav(
        attributes: {'aria-label': 'Glavni meni'},
        [
          for (final link in links)
            a(href: link.path, attributes: {if (link.path == current) 'aria-current': 'page'}, [.text(link.label)]),
        ],
      ),
    ]);
  }

  @css
  static List<StyleRule> get styles => [
    css('.site-header', [
      css('&').styles(
        display: .flex,
        padding: .symmetric(vertical: const Unit.variable('--space-md'), horizontal: const Unit.variable('--space-lg')),
        flexWrap: .wrap,
        justifyContent: .spaceBetween,
        alignItems: .center,
        gap: Gap.all(const Unit.variable('--space-md')),
        color: const Color.variable('--color-on-primary'),
        backgroundColor: const Color.variable('--color-primary'),
      ),
      css('a').styles(
        display: .inlineFlex,
        minHeight: const Unit.variable('--touch-target'),
        padding: .symmetric(horizontal: const Unit.variable('--space-sm')),
        alignItems: .center,
        color: .inherit,
      ),
      css('.brand').styles(fontSize: 1.4.rem, raw: {'font-family': 'var(--font-headline)', 'text-decoration': 'none'}),
      css('nav').styles(display: .flex, gap: Gap.all(const Unit.variable('--space-sm'))),
      css('[aria-current=page]').styles(fontWeight: .w600),
      css(':focus-visible').styles(raw: {'outline-color': 'var(--color-on-primary)'}),
    ]),
  ];
}
