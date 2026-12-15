import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

const privacyEmail = 'privatnost@rafstoran.example';

class PrivacyPage extends StatelessComponent {
  const PrivacyPage({super.key});

  @override
  Component build(BuildContext context) => .fragment([
    const Document.head(
      meta: {'description': 'Koje podatke Rafstoran čuva o gostima, zašto, koliko dugo i kako da ih obrišete.'},
    ),
    h1([.text('Pravila privatnosti')]),
    p([.text('Rafstoran je primer restorana sa predmeta Razvoj multiplatformskih aplikacija na RAF-u.')]),
    section([
      h2([.text('Koje podatke čuvamo')]),
      ul([
        li([.text('Za nalog: ime, korisničko ime i lozinku, i to samo kao heš, ne kao tekst.')]),
        li([.text('Za rezervaciju: datum i vreme, broj osoba, sto, status i napomenu ako je upišete.')]),
        li([.text('Za rezervaciju preko telefona: ime i broj telefona koje upiše osoblje.')]),
      ]),
      h2([.text('Zašto')]),
      p([
        .text(
          'Da biste rezervisali sto i da osoblje zna koga čeka. Podatke ne prodajemo i ne delimo, a nemamo reklame ni analitiku.',
        ),
      ]),
      h2([.text('Na vašem uređaju')]),
      ul([
        li([.text('Aplikacija čuva prijavu u sigurnom skladištu uređaja (Keychain, Keystore) dok se ne odjavite.')]),
        li([.text('Ako dodate prečicu rezervacije na početni ekran, prečica prikazuje datum i vreme rezervacije.')]),
      ]),
      h2([.text('Koliko dugo')]),
      ul([
        li([.text('Nalog čuvamo dok ga ne obrišete.')]),
        li([
          .text(
            'Brisanje naloga uklanja ime, korisničko ime, heš lozinke i napomene iz vaših rezervacija, a buduće '
            'rezervacije otkazuje. Prošle rezervacije ostaju bez vašeg imena i napomena, jer su deo rasporeda stolova.',
          ),
        ]),
        li([.text('Ime i broj telefona iz rezervacije preko telefona čuvamo dok ne zatražite njihovo brisanje.')]),
      ]),
      h2([.text('Brisanje')]),
      p([
        a(href: '/brisanje-naloga', [.text('Kako da obrišete nalog')]),
        .text('. Za podatke iz rezervacije preko telefona pišite na '),
        a(href: 'mailto:$privacyEmail', [.text(privacyEmail)]),
        .text('.'),
      ]),
    ]),
  ]);
}
