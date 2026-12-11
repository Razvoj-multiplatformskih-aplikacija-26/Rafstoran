import 'package:api_client/api_client.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';
import 'package:texts/texts.dart';
import 'package:use_cases/use_cases.dart';

import '../data/sample_restaurant.dart';

@client
class SlotPicker extends StatefulComponent {
  const SlotPicker({this.serverAddress, super.key});

  final String? serverAddress;

  @override
  State<SlotPicker> createState() => _SlotPickerState();

  @css
  static List<StyleRule> get styles => [
    css('.slot-picker', [
      css('fieldset').styles(
        padding: .zero,
        margin: .only(bottom: const Unit.variable('--space-lg')),
        border: .none,
      ),
      css('legend').styles(
        fontWeight: .w600,
        margin: .only(bottom: const Unit.variable('--space-sm')),
      ),
      css(
        '.choices',
      ).styles(display: .flex, flexWrap: .wrap, alignItems: .center, gap: Gap.all(const Unit.variable('--space-sm'))),
      css('button').styles(
        minWidth: const Unit.variable('--touch-target'),
        minHeight: const Unit.variable('--touch-target'),
        padding: .symmetric(horizontal: const Unit.variable('--space-md')),
        cursor: .pointer,
        color: const Color.variable('--color-on-surface'),
        backgroundColor: const Color.variable('--color-surface-container-low'),
        raw: {
          'font': 'inherit',
          'border': '1px solid var(--color-outline-variant)',
          'border-radius': 'var(--radius-pill)',
        },
      ),
      css('button[aria-pressed=true]').styles(
        color: const Color.variable('--color-on-primary'),
        backgroundColor: const Color.variable('--color-primary'),
        raw: {'border-color': 'var(--color-primary)'},
      ),
      css('button:disabled').styles(cursor: .notAllowed, opacity: 0.5),
      css('.party-size').styles(minWidth: 6.rem, textAlign: .center),
      css('.slots').styles(
        display: .grid,
        padding: .zero,
        raw: {'list-style': 'none', 'grid-template-columns': 'repeat(auto-fill, minmax(10rem, 1fr))'},
        gap: Gap.all(const Unit.variable('--space-sm')),
      ),
      css('.slots li').styles(
        display: .flex,
        padding: .all(const Unit.variable('--space-md')),
        flexDirection: .column,
        backgroundColor: const Color.variable('--color-surface-container'),
        raw: {'border-radius': 'var(--radius-md)'},
      ),
      css('.slots li.full').styles(color: const Color.variable('--color-on-surface-variant')),
      css('.time').styles(fontSize: 1.25.rem, fontWeight: .w600),
    ]),
  ];
}

class _SlotPickerState extends State<SlotPicker> {
  AvailableSlotsBloc? _bloc;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) return;
    const clock = SystemClock();
    final slots = switch (component.serverAddress) {
      final address? => HttpSlotRepository(ApiClient(baseUri: Uri.parse(address), appVersion: 'public_web/0.1.0')),
      null => SampleSlots(clock: clock),
    };
    _bloc = AvailableSlotsBloc(
      getAvailableSlots: GetAvailableSlots(slots: slots, clock: clock),
      clock: clock,
      user: null,
    )..add(const AvailableSlotsRequested());
  }

  @override
  void dispose() {
    _bloc?.close();
    super.dispose();
  }

  @override
  Component build(BuildContext context) {
    final bloc = _bloc;
    if (bloc == null) return const p(classes: 'slot-status', [.text('Slobodni termini se učitavaju u pregledaču.')]);
    return StreamBuilder<AvailableSlotsState>(
      stream: bloc.stream,
      initialData: bloc.state,
      builder: (context, snapshot) => _picker(bloc, snapshot.data!),
    );
  }

  Component _picker(AvailableSlotsBloc bloc, AvailableSlotsState state) => div(classes: 'slot-picker', [
    fieldset([
      legend([.text('Dan')]),
      div(classes: 'choices', [
        for (final day in [for (var offset = 0; offset < 7; offset++) addDays(bloc.today, offset)])
          button(
            type: .button,
            attributes: {'aria-pressed': '${day == state.day}'},
            onClick: () => bloc.add(AvailableSlotsDaySelected(day)),
            [.text(day == bloc.today ? 'Danas' : formatShortDate(day))],
          ),
      ]),
    ]),
    fieldset([
      legend([.text('Broj osoba')]),
      div(classes: 'choices', [
        button(
          type: .button,
          disabled: state.partySize.value <= PartySize.min,
          attributes: {'aria-label': 'Manje osoba'},
          onClick: () => _changePartySize(bloc, state.partySize.value - 1),
          [.text('−')],
        ),
        span(classes: 'party-size', attributes: {'aria-live': 'polite'}, [.text(peopleLabel(state.partySize.value))]),
        button(
          type: .button,
          disabled: state.partySize.value >= PartySize.max,
          attributes: {'aria-label': 'Više osoba'},
          onClick: () => _changePartySize(bloc, state.partySize.value + 1),
          [.text('+')],
        ),
      ]),
    ]),
    div(
      classes: 'slot-results',
      attributes: {'aria-live': 'polite'},
      [
        h2([.text(capitalize(formatLongDate(state.day)))]),
        switch (state) {
          AvailableSlotsLoading() => const p(classes: 'slot-status', [.text('Učitavanje termina…')]),
          AvailableSlotsEmpty() => const p(classes: 'slot-status', [.text('Za izabrani dan nema slobodnih termina.')]),
          AvailableSlotsFailure(:final cause) => div([
            p(classes: 'slot-status', [.text(failureMessage(cause))]),
            button(type: .button, onClick: () => bloc.add(const AvailableSlotsRefreshed()), [.text('Pokušaj ponovo')]),
          ]),
          AvailableSlotsLoaded(:final slots) => ul(classes: 'slots', [
            for (final slot in slots)
              li(classes: slot.isAvailable ? null : 'full', [
                span(classes: 'time', [.text(formatTime(slot.slot.start))]),
                span([.text(slot.isAvailable ? freeTablesLabel(slot.freeTables) : 'popunjeno')]),
              ]),
          ]),
        },
      ],
    ),
  ]);

  void _changePartySize(AvailableSlotsBloc bloc, int value) {
    if (PartySize.parse(value).valueOrNull case final partySize?) bloc.add(AvailableSlotsPartySizeSelected(partySize));
  }
}
