import 'package:domain/domain.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

import '../components/slot_picker.dart';

class SlotsPage extends StatelessComponent {
  const SlotsPage({this.serverAddress, super.key});

  final String? serverAddress;

  @override
  Component build(BuildContext context) => .fragment([
    const Document.head(meta: {'description': 'Slobodni termini u restoranu Rafstoran po danu i broju osoba.'}),
    h1([.text('Slobodni termini')]),
    p([
      .text(
        'Izaberite dan i broj osoba. Termin traje ${TimeSlot.duration.inHours} sata i počinje na pun sat ili '
        'pola sata. Sto rezervišete u aplikaciji Rafstoran.',
      ),
    ]),
    SlotPicker(serverAddress: serverAddress),
  ]);
}
