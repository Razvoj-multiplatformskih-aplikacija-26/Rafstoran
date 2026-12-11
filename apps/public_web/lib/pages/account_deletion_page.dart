import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import 'privacy_page.dart';

class AccountDeletionPage extends StatelessComponent {
  const AccountDeletionPage({super.key});

  @override
  Component build(BuildContext context) => .fragment([
    const Document.head(
      meta: {'description': 'Kako da obrišete nalog u aplikaciji Rafstoran i šta se tada briše, a šta ostaje.'},
    ),
    h1([.text('Brisanje naloga')]),
    section([
      h2([.text('U aplikaciji')]),
      ol([
        li([.text('Otvorite „Moje rezervacije“.')]),
        li([.text('Dodirnite „Nalog“, ikonicu osobe gore desno.')]),
        li([.text('Upišite lozinku i dodirnite „Obriši nalog“.')]),
      ]),
      p([.text('Nalog je obrisan odmah, a aplikacija vas odjavljuje na tom uređaju i na svim ostalim.')]),
    ]),
    section([
      h2([.text('Bez aplikacije')]),
      p([
        .text('Pišite na '),
        a(href: 'mailto:$privacyEmail?subject=Brisanje%20naloga', [.text(privacyEmail)]),
        .text(
          ' sa naslovom „Brisanje naloga“ i korisničkim imenom. Nalog brišemo u roku od 30 dana i javljamo kad je obrisan.',
        ),
      ]),
    ]),
    section([
      h2([.text('Šta se briše')]),
      ul([
        li([.text('Ime, korisničko ime i lozinka.')]),
        li([.text('Napomene uz sve vaše rezervacije.')]),
        li([.text('Buduće rezervacije: otkazuju se i sto postaje slobodan.')]),
      ]),
      h2([.text('Šta ostaje')]),
      p([
        .text(
          'Prošle rezervacije (datum, sto, broj osoba i da li ste došli) ostaju u knjizi restorana, '
          'ali bez vašeg imena i napomena.',
        ),
      ]),
      p([
        .text('Više o podacima: '),
        a(href: '/privatnost', [.text('pravila privatnosti')]),
        .text('.'),
      ]),
    ]),
  ]);
}
