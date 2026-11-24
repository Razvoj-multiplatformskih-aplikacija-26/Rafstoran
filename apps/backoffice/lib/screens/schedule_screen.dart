import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:design_tokens/design_tokens.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

import '../data/fake_schedule.dart';
import '../dependencies.dart';
import '../shortcuts.dart';
import '../widgets/command_palette.dart';
import '../widgets/new_reservation_dialog.dart';
import '../widgets/rejected_changes.dart';
import '../widgets/reservation_detail_panel.dart';
import '../widgets/schedule_grid.dart';
import '../widgets/schedule_list.dart';
import '../widgets/shortcuts_overview.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key, required this.day, this.selectedId});

  final DateTime day;
  final ReservationId? selectedId;

  static String pathFor(DateTime day, {ReservationId? selected}) {
    final date = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    return selected == null ? '/schedule/$date' : '/schedule/$date?reservation=${selected.value}';
  }

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final _gridFocus = FocusNode(debugLabel: 'schedule grid');

  DailyScheduleBloc get _bloc => context.read<DailyScheduleBloc>();

  User get _staff => context.read<User>();

  @override
  void initState() {
    super.initState();
    _syncWithRoute();
  }

  @override
  void dispose() {
    _gridFocus.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ScheduleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.day != widget.day || oldWidget.selectedId != widget.selectedId) _syncWithRoute();
  }

  void _syncWithRoute() {
    final state = _bloc.state;
    if (state.day != widget.day) {
      _bloc.add(DailyScheduleRequested(widget.day));
    }
    if (state is DailyScheduleLoaded && state.selectedId != widget.selectedId) {
      _bloc.add(ScheduleReservationSelected(widget.selectedId));
    }
  }

  void _goTo(DateTime day, {ReservationId? selected}) => context.go(ScheduleScreen.pathFor(day, selected: selected));

  void _select(Reservation? reservation) => _bloc.add(ScheduleReservationSelected(reservation?.id));

  Reservation? get _selected => switch (_bloc.state) {
    DailyScheduleLoaded(:final selected) => selected,
    _ => null,
  };

  bool get _idle => switch (_bloc.state) {
    DailyScheduleLoaded(:final isBusy) => !isBusy,
    _ => false,
  };

  bool _allows(ScheduleAction action, Reservation reservation) => switch (_bloc.state) {
    final DailyScheduleLoaded state => state.actionsFor(reservation).contains(action),
    _ => false,
  };

  bool _selectedAllows(ScheduleAction action) {
    final selected = _selected;
    return _idle && selected != null && _allows(action, selected);
  }

  String? _cancelNote(Reservation reservation) => _allows(ScheduleAction.managerOnlyCancel, reservation)
      ? 'Manje od ${hoursLabel(cancellationNotice.inHours)} pre termina rezervaciju otkazuje menadžer.'
      : null;

  bool get _canConfirm => _selectedAllows(ScheduleAction.confirm);

  bool get _canRecordArrival => _selectedAllows(ScheduleAction.recordArrival);

  bool get _canRecordNoShow => _selectedAllows(ScheduleAction.recordNoShow);

  bool get _canCancel => _selectedAllows(ScheduleAction.cancel);

  void _confirm([Reservation? reservation]) {
    final target = reservation ?? _selected;
    if (target != null) _bloc.add(ScheduleConfirmationRequested(target.id));
  }

  void _recordArrival([Reservation? reservation]) {
    final target = reservation ?? _selected;
    if (target != null) _bloc.add(ScheduleArrivalRequested(target.id));
  }

  void _recordNoShow([Reservation? reservation]) {
    final target = reservation ?? _selected;
    if (target != null) _bloc.add(ScheduleNoShowRequested(target.id));
  }

  Future<void> _cancel([Reservation? reservation]) async {
    final target = reservation ?? _selected;
    if (target == null) return;
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => _CancellationDialog(reservation: target),
    );
    if (!mounted || reason == null) return;
    _bloc.add(ScheduleCancellationRequested(target.id, reason: reason.trim()));
  }

  Future<void> _showContextMenu(Reservation reservation, Offset position) async {
    final overlay = Overlay.of(context).context.findRenderObject()! as RenderBox;
    final action = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(position & const Size(1, 1), Offset.zero & overlay.size),
      items: [
        if (_allows(ScheduleAction.confirm, reservation)) const PopupMenuItem(value: 'confirm', child: Text('Potvrdi')),
        if (_allows(ScheduleAction.recordArrival, reservation))
          const PopupMenuItem(value: 'arrival', child: Text('Gost stigao')),
        if (_allows(ScheduleAction.recordNoShow, reservation))
          const PopupMenuItem(value: 'noShow', child: Text('Gost nije došao')),
        if (_allows(ScheduleAction.cancel, reservation))
          const PopupMenuItem(value: 'cancel', child: Text('Otkaži'))
        else if (_allows(ScheduleAction.managerOnlyCancel, reservation))
          const PopupMenuItem(value: 'cancel', enabled: false, child: Text('Otkaži')),
        const PopupMenuItem(value: 'details', child: Text('Detalji')),
      ],
    );
    if (!mounted || action == null) return;
    switch (action) {
      case 'confirm':
        _confirm(reservation);
      case 'arrival':
        _recordArrival(reservation);
      case 'noShow':
        _recordNoShow(reservation);
      case 'cancel':
        await _cancel(reservation);
      case 'details':
        _select(reservation);
    }
  }

  Future<void> _newReservation() async {
    final state = _bloc.state;
    if (state is! DailyScheduleLoaded) return;
    final accounts = state.schedule.guests.values.toList()..sort((a, b) => a.name.compareTo(b.name));
    final created = await showNewReservationDialog(context, day: widget.day, accounts: accounts);
    if (!mounted || created == null) return;
    _select(created);
    _bloc.add(const DailyScheduleRefreshed());
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Rezervacija je sačuvana.')));
  }

  void _refresh() => _bloc.add(const DailyScheduleRefreshed());

  Future<void> _logOut() async {
    final lastFailure = switch (_bloc.state) {
      DailyScheduleLoaded(:final refreshFailure) => refreshFailure,
      DailyScheduleFailure(:final cause) => cause,
      DailyScheduleLoading() => null,
    };
    final offline = lastFailure is RepositoryException && lastFailure.failure == RepositoryFailure.unreachable;
    final waiting = switch (_bloc.state) {
      DailyScheduleLoaded(:final pending) => pending.length,
      _ => 0,
    };
    if (offline || waiting > 0) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(offline ? 'Odjaviti se bez veze sa serverom?' : 'Odjaviti se pre slanja izmena?'),
          content: Text(
            [
              if (offline)
                'Prijava traži vezu sa serverom. Dok se veza ne vrati, na ovom računaru niko ne može da se prijavi.',
              if (!kIsWeb) 'Odjava briše raspored sačuvan na ovom računaru.',
              if (waiting > 0)
                'Neposlate izmene: $waiting. Ostaju na ovom računaru i šalju se kada se ponovo prijavi '
                    '${_staff.name}; ne šalju se u ime drugog korisnika.',
            ].join(' '),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Ostani prijavljen')),
            FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Odjavi se')),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }
    context.read<SessionBloc>().add(const SessionLogOutRequested());
  }

  void _simulateOutage(FakeSchedule fake) {
    fake.failingRequests = 1;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sledeći zahtev neće uspeti.')));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.day,
      firstDate: DateTime(2026),
      lastDate: DateTime(2027, 12, 31),
    );
    if (picked != null) _goTo(picked);
  }

  List<PaletteCommand> _paletteCommands() {
    final state = _bloc.state;
    return [
      if (_canConfirm)
        PaletteCommand(label: 'Potvrdi izabranu rezervaciju', detail: 'C', icon: Icons.check, run: _confirm),
      if (_canRecordArrival)
        PaletteCommand(label: 'Zabeleži dolazak gosta', detail: 'A', icon: Icons.login, run: _recordArrival),
      if (_canRecordNoShow)
        PaletteCommand(
          label: 'Zabeleži da gost nije došao',
          detail: 'D',
          icon: Icons.person_off_outlined,
          run: _recordNoShow,
        ),
      if (_canCancel)
        PaletteCommand(label: 'Otkaži izabranu rezervaciju', detail: 'X', icon: Icons.close, run: _cancel),
      PaletteCommand(label: 'Nova rezervacija', icon: Icons.add, run: _newReservation),
      PaletteCommand(label: 'Danas', detail: 'T', icon: Icons.today_outlined, run: () => _goTo(_bloc.today)),
      PaletteCommand(label: 'Osveži raspored', detail: 'R', icon: Icons.refresh, run: _refresh),
      PaletteCommand(
        label: 'Naredni dan',
        detail: 'N',
        icon: Icons.chevron_right,
        run: () => _goTo(addDays(widget.day, 1)),
      ),
      PaletteCommand(
        label: 'Prethodni dan',
        detail: 'P',
        icon: Icons.chevron_left,
        run: () => _goTo(addDays(widget.day, -1)),
      ),
      PaletteCommand(
        label: 'Prečice',
        detail: '?',
        icon: Icons.keyboard_outlined,
        run: () => showShortcutsOverview(context),
      ),
      if (state is DailyScheduleLoaded)
        for (final reservation in state.schedule.activeReservations)
          PaletteCommand(
            label: '${formatTime(reservation.slot.start)} · ${state.schedule.guestNameOf(reservation) ?? 'Gost'}',
            detail: '${peopleLabel(reservation.partySize.value)} · ${reservation.status.label}',
            icon: Icons.table_restaurant_outlined,
            run: () => _select(reservation),
          ),
    ];
  }

  void _showNotice(BuildContext context, ScheduleNotice notice) {
    final message = switch (notice) {
      ScheduleActionSucceeded(:final reservation) when context.read<BackofficeDependencies>().queuesChanges =>
        switch (reservation.status) {
          Confirmed() => 'Potvrda je sačuvana na ovom računaru i šalje se na server.',
          Arrived() => 'Dolazak je sačuvan na ovom računaru i šalje se na server.',
          Cancelled() => 'Otkazivanje je sačuvano na ovom računaru i šalje se na server.',
          NoShow() => 'Izmena „Gost nije došao“ je sačuvana na ovom računaru i šalje se na server.',
          Pending() || UnknownStatus() => 'Izmena je sačuvana na ovom računaru i šalje se na server.',
        },
      ScheduleActionSucceeded(:final reservation) => switch (reservation.status) {
        Confirmed() => 'Rezervacija je potvrđena.',
        Arrived() => 'Dolazak je zabeležen.',
        Cancelled() => 'Rezervacija je otkazana.',
        NoShow() => 'Zabeleženo je da gost nije došao.',
        Pending() || UnknownStatus() => 'Rezervacija je ažurirana.',
      },
      ScheduleActionRejected(:final error) => error.message,
      ScheduleActionFailed(:final cause) => 'Izmena nije sačuvana. ${failureMessage(cause)}',
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    _bloc.add(const DailyScheduleNoticeAcknowledged());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bloc = _bloc;
    final fake = context.read<BackofficeDependencies>().fakeSchedule;
    final compact = MediaQuery.sizeOf(context).width < Breakpoints.medium;
    return Shortcuts(
      shortcuts: scheduleShortcuts(),
      child: Actions(
        actions: {
          ConfirmSelectedIntent: GuardedCallbackAction<ConfirmSelectedIntent>(
            enabled: () => _canConfirm,
            onInvoke: (_) => _confirm(),
          ),
          RecordArrivalIntent: GuardedCallbackAction<RecordArrivalIntent>(
            enabled: () => _canRecordArrival,
            onInvoke: (_) => _recordArrival(),
          ),
          RecordNoShowIntent: GuardedCallbackAction<RecordNoShowIntent>(
            enabled: () => _canRecordNoShow,
            onInvoke: (_) => _recordNoShow(),
          ),
          CancelSelectedIntent: GuardedCallbackAction<CancelSelectedIntent>(
            enabled: () => _canCancel,
            onInvoke: (_) => _cancel(),
          ),
          ClearSelectionIntent: CallbackAction<ClearSelectionIntent>(
            onInvoke: (_) {
              _select(null);
              _gridFocus.requestFocus();
              return null;
            },
          ),
          PreviousDayIntent: CallbackAction<PreviousDayIntent>(onInvoke: (_) => _goTo(addDays(widget.day, -1))),
          NextDayIntent: CallbackAction<NextDayIntent>(onInvoke: (_) => _goTo(addDays(widget.day, 1))),
          TodayIntent: CallbackAction<TodayIntent>(onInvoke: (_) => _goTo(bloc.today)),
          RefreshIntent: CallbackAction<RefreshIntent>(onInvoke: (_) => _refresh()),
          ShowShortcutsIntent: CallbackAction<ShowShortcutsIntent>(onInvoke: (_) => showShortcutsOverview(context)),
          CommandPaletteIntent: CallbackAction<CommandPaletteIntent>(
            onInvoke: (_) => showCommandPalette(context, _paletteCommands()),
          ),
        },
        child: FocusScope(
          autofocus: true,
          child: Scaffold(
            appBar: AppBar(
              title: compact
                  ? const RafstoranMark(size: 32)
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const RafstoranWordmark(),
                          const SizedBox(width: 10),
                          Text(
                            'Backoffice',
                            style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(36),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: BlocBuilder<DailyScheduleBloc, DailyScheduleState>(
                      builder: (context, state) => _ConnectionLamp(state: state, now: bloc.clock.now()),
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  tooltip: 'Prethodni dan (P)',
                  onPressed: () => _goTo(addDays(widget.day, -1)),
                  icon: const Icon(Icons.chevron_left),
                ),
                TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text(compact ? formatShortDate(widget.day) : capitalize(formatLongDate(widget.day))),
                ),
                IconButton(
                  tooltip: 'Naredni dan (N)',
                  onPressed: () => _goTo(addDays(widget.day, 1)),
                  icon: const Icon(Icons.chevron_right),
                ),
                IconButton(tooltip: 'Osveži (R)', onPressed: _refresh, icon: const Icon(Icons.refresh)),
                if (!compact) ...[
                  TextButton(onPressed: () => _goTo(bloc.today), child: const Text('Danas')),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    onPressed: _newReservation,
                    icon: const Icon(Icons.add),
                    label: const Text('Nova rezervacija'),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Paleta komandi ($commandKeyLabel K)',
                    onPressed: () => showCommandPalette(context, _paletteCommands()),
                    icon: const Icon(Icons.search),
                  ),
                  IconButton(
                    tooltip: 'Prečice (?)',
                    onPressed: () => showShortcutsOverview(context),
                    icon: const Icon(Icons.keyboard_outlined),
                  ),
                  const SizedBox(width: 8),
                  Text(_staff.name, style: theme.textTheme.labelLarge),
                  IconButton(tooltip: 'Odjavi se', onPressed: _logOut, icon: const Icon(Icons.logout)),
                  if (kDebugMode && fake != null)
                    IconButton(
                      tooltip: 'Simuliraj grešku',
                      onPressed: () => _simulateOutage(fake),
                      icon: const Icon(Icons.cloud_off_outlined),
                    ),
                ] else
                  PopupMenuButton<String>(
                    tooltip: 'Više',
                    onSelected: (value) => switch (value) {
                      'today' => _goTo(bloc.today),
                      'new' => _newReservation(),
                      'palette' => showCommandPalette(context, _paletteCommands()),
                      'shortcuts' => showShortcutsOverview(context),
                      'outage' => fake == null ? null : _simulateOutage(fake),
                      'logout' => _logOut(),
                      _ => null,
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'today', child: Text('Danas')),
                      const PopupMenuItem(value: 'new', child: Text('Nova rezervacija')),
                      const PopupMenuItem(value: 'palette', child: Text('Paleta komandi')),
                      const PopupMenuItem(value: 'shortcuts', child: Text('Prečice')),
                      if (kDebugMode && fake != null)
                        const PopupMenuItem(value: 'outage', child: Text('Simuliraj grešku')),
                      PopupMenuItem(value: 'logout', child: Text('Odjavi se (${_staff.name})')),
                    ],
                  ),
                const SizedBox(width: 8),
              ],
            ),
            body: MultiBlocListener(
              listeners: [
                BlocListener<DailyScheduleBloc, DailyScheduleState>(
                  listenWhen: (previous, current) => previous is! DailyScheduleLoaded && current is DailyScheduleLoaded,
                  listener: (context, state) => _syncWithRoute(),
                ),
                BlocListener<DailyScheduleBloc, DailyScheduleState>(
                  listenWhen: (previous, current) =>
                      previous is DailyScheduleLoaded &&
                      current is DailyScheduleLoaded &&
                      previous.selectedId != current.selectedId,
                  listener: (context, state) {
                    final selectedId = (state as DailyScheduleLoaded).selectedId;
                    if (selectedId != widget.selectedId) _goTo(widget.day, selected: selectedId);
                  },
                ),
              ],
              child: BlocConsumer<DailyScheduleBloc, DailyScheduleState>(
                listenWhen: (previous, current) => current is DailyScheduleLoaded && current.notice != null,
                listener: (context, state) => _showNotice(context, (state as DailyScheduleLoaded).notice!),
                builder: (context, state) => switch (state) {
                  DailyScheduleLoading() => const Center(child: CircularProgressIndicator()),
                  DailyScheduleFailure(:final cause) => Center(
                    child: FailureView(cause: cause, onRetry: () => bloc.add(DailyScheduleRequested(widget.day))),
                  ),
                  DailyScheduleLoaded() => _LoadedBody(
                    state: state,
                    gridFocus: _gridFocus,
                    onCursorMoved: (rows, columns) => bloc.add(ScheduleCursorMoved(rows: rows, columns: columns)),
                    onCursorPlaced: (cursor) => bloc.add(ScheduleCursorPlaced(cursor)),
                    onActivate: () => bloc.add(const ScheduleCursorActivated()),
                    onSelect: _select,
                    onContextMenu: _showContextMenu,
                    onConfirm: _confirm,
                    onArrival: _recordArrival,
                    onNoShow: _recordNoShow,
                    onCancel: _cancel,
                    cancelNote: _cancelNote,
                  ),
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadedBody extends StatelessWidget {
  const _LoadedBody({
    required this.state,
    required this.gridFocus,
    required this.onCursorMoved,
    required this.onCursorPlaced,
    required this.onActivate,
    required this.onSelect,
    required this.onContextMenu,
    required this.onConfirm,
    required this.cancelNote,
    required this.onArrival,
    required this.onNoShow,
    required this.onCancel,
  });

  final DailyScheduleLoaded state;
  final FocusNode gridFocus;
  final void Function(int rows, int columns) onCursorMoved;
  final ValueChanged<ScheduleCursor> onCursorPlaced;
  final VoidCallback onActivate;
  final ValueChanged<Reservation?> onSelect;
  final void Function(Reservation reservation, Offset position) onContextMenu;
  final void Function([Reservation? reservation]) onConfirm;
  final String? Function(Reservation reservation) cancelNote;
  final void Function([Reservation? reservation]) onArrival;
  final void Function([Reservation? reservation]) onNoShow;
  final Future<void> Function([Reservation? reservation]) onCancel;

  Widget? rejected(BuildContext context) => state.rejections.isEmpty
      ? null
      : RejectedChanges(
          rejections: state.rejections,
          schedule: state.schedule,
          onRead: (change) => context.read<DailyScheduleBloc>().add(ScheduleRejectionAcknowledged(change.key)),
        );

  Future<void> _showDetailSheet(BuildContext context, Reservation selected) {
    final schedule = state.schedule;
    final actions = state.actionsFor(selected);
    late final BuildContext sheet;
    void close(void Function([Reservation? reservation]) action) {
      Navigator.pop(sheet);
      action(selected);
    }

    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        sheet = sheetContext;
        return SizedBox(
          height: MediaQuery.sizeOf(sheetContext).height * 0.7,
          child: ReservationDetailPanel(
            reservation: selected,
            guestName: schedule.guestNameOf(selected),
            enteredBy: schedule.enteredByOf(selected),
            table: schedule.tables.where((t) => t.id == selected.tableId).firstOrNull,
            onConfirm: actions.contains(ScheduleAction.confirm) ? () => close(onConfirm) : null,
            onArrival: actions.contains(ScheduleAction.recordArrival) ? () => close(onArrival) : null,
            onNoShow: actions.contains(ScheduleAction.recordNoShow) ? () => close(onNoShow) : null,
            onCancel: actions.contains(ScheduleAction.cancel) ? () => close(onCancel) : null,
            cancelNote: cancelNote(selected),
            waiting: state.pending.contains(selected.id),
            onClose: () => Navigator.pop(sheetContext),
          ),
        );
      },
    ).then((_) => onSelect(null));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = state.selected;
    final actions = selected == null ? const <ScheduleAction>{} : state.actionsFor(selected);
    final schedule = state.schedule;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= Breakpoints.medium;
        if (!wide) {
          return Column(
            children: [
              ?rejected(context),
              Expanded(
                child: ScheduleList(
                  schedule: schedule,
                  selectedId: state.selectedId,
                  openAt: state.cursorTime,
                  onSelect: (reservation) {
                    onSelect(reservation);
                    _showDetailSheet(context, reservation);
                  },
                  onContextMenu: onContextMenu,
                  pending: state.pending,
                ),
              ),
            ],
          );
        }
        return Column(
          children: [
            if (state.isBusy) const LinearProgressIndicator(minHeight: 3) else const SizedBox(height: 3),
            ?rejected(context),
            if (state.isEmpty)
              Container(
                width: double.infinity,
                color: theme.colorScheme.surfaceContainer,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: Semantics(
                  liveRegion: true,
                  child: Text('Nema rezervacija za ovaj dan.', style: theme.textTheme.bodyMedium),
                ),
              ),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: ScheduleGrid(
                      schedule: schedule,
                      selectedId: state.selectedId,
                      focusNode: gridFocus,
                      cursor: state.cursor,
                      onCursorMoved: onCursorMoved,
                      onCursorPlaced: onCursorPlaced,
                      onActivate: onActivate,
                      onSelect: onSelect,
                      onContextMenu: onContextMenu,
                      pending: state.pending,
                    ),
                  ),
                  if (selected != null) ...[
                    const VerticalDivider(width: 1),
                    SizedBox(
                      width: 340,
                      child: ReservationDetailPanel(
                        reservation: selected,
                        guestName: schedule.guestNameOf(selected),
                        enteredBy: schedule.enteredByOf(selected),
                        table: schedule.tables.where((t) => t.id == selected.tableId).firstOrNull,
                        busy: state.isBusy,
                        onConfirm: actions.contains(ScheduleAction.confirm) ? () => onConfirm(selected) : null,
                        onArrival: actions.contains(ScheduleAction.recordArrival) ? () => onArrival(selected) : null,
                        onNoShow: actions.contains(ScheduleAction.recordNoShow) ? () => onNoShow(selected) : null,
                        onCancel: actions.contains(ScheduleAction.cancel) ? () => onCancel(selected) : null,
                        cancelNote: cancelNote(selected),
                        waiting: state.pending.contains(selected.id),
                        onClose: () => onSelect(null),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ConnectionLamp extends StatelessWidget {
  const _ConnectionLamp({required this.state, required this.now});

  final DailyScheduleState state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.statusColors;
    final (refreshedAt, failure) = switch (state) {
      DailyScheduleLoaded(:final refreshedAt, :final refreshFailure) => (refreshedAt, refreshFailure),
      DailyScheduleFailure(:final cause) => (null, cause),
      DailyScheduleLoading() => (null, null),
    };
    final lastContact = switch (refreshedAt) {
      null => null,
      final at when restaurantDay(at) == restaurantDay(now) => 'poslednja veza ${formatTime(at)}',
      final at => 'poslednja veza: ${formatDateAndTime(at)}',
    };
    final (background, lamp, label) = switch (failure) {
      null when refreshedAt == null => (
        theme.colorScheme.surfaceContainerHighest,
        theme.colorScheme.onSurfaceVariant,
        'Povezivanje…',
      ),
      null => (colors.confirmed, colors.onConfirmed, 'Na mreži'),
      RepositoryException(failure: RepositoryFailure.unreachable) => (
        colors.cancelled,
        colors.onCancelled,
        ['Van mreže', ?lastContact].join(' · '),
      ),
      RepositoryException(failure: RepositoryFailure.serverError) => (
        colors.pending,
        colors.onPending,
        ['Greška na serveru', ?lastContact].join(' · '),
      ),
      _ => (colors.pending, colors.onPending, ['Osvežavanje nije uspelo', ?lastContact].join(' · ')),
    };
    final details = [
      if (failure != null) failureMessage(failure) else label,
      if (refreshedAt != null) 'Poslednje osveženje: ${formatDateAndTime(refreshedAt)}.',
    ].join(' ');
    final dot = Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: lamp, shape: BoxShape.circle),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      label: details,
      child: ExcludeSemantics(
        child: Tooltip(
          message: details,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(999)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                dot,
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(color: lamp),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CancellationDialog extends StatefulWidget {
  const _CancellationDialog({required this.reservation});

  final Reservation reservation;

  @override
  State<_CancellationDialog> createState() => _CancellationDialogState();
}

class _CancellationDialogState extends State<_CancellationDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reservation = widget.reservation;
    return AlertDialog(
      title: const Text('Otkazati rezervaciju?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${capitalize(formatDateAndTime(reservation.slot.start))}, ${peopleLabel(reservation.partySize.value)}.',
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Razlog'),
            onSubmitted: (value) => Navigator.pop(context, value),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Odustani')),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Otkaži rezervaciju'),
        ),
      ],
    );
  }
}
