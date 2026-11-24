part of 'daily_schedule_bloc.dart';

enum ScheduleAction { confirm, recordArrival, recordNoShow, cancel, managerOnlyCancel }

typedef ScheduleCursor = ({int row, int column});

sealed class DailyScheduleState extends Equatable {
  const DailyScheduleState({required this.day});

  final DateTime day;

  @override
  List<Object?> get props => [day];

  @override
  String toString() => '$runtimeType';
}

final class DailyScheduleLoading extends DailyScheduleState {
  const DailyScheduleLoading({required super.day});
}

final class DailyScheduleFailure extends DailyScheduleState {
  const DailyScheduleFailure({required super.day, required this.cause});

  final Object cause;

  @override
  List<Object?> get props => [...super.props, cause];

  @override
  String toString() => 'DailyScheduleFailure($cause)';
}

final class DailyScheduleLoaded extends DailyScheduleState {
  const DailyScheduleLoaded({
    required super.day,
    required this.schedule,
    this.actions = const {},
    this.cursor = (row: 0, column: 0),
    this.selectedId,
    this.notice,
    this.inFlightId,
    this.refreshedAt,
    this.refreshFailure,
    this.pending = const {},
    this.rejections = const [],
  });

  final DailySchedule schedule;
  final Map<ReservationId, Set<ScheduleAction>> actions;
  final ScheduleCursor cursor;
  final ReservationId? selectedId;
  final ScheduleNotice? notice;
  final ReservationId? inFlightId;
  final DateTime? refreshedAt;
  final Object? refreshFailure;
  final Set<ReservationId> pending;
  final List<RejectedChange> rejections;

  @override
  List<Object?> get props => [
    ...super.props,
    schedule,
    actions,
    cursor,
    selectedId,
    notice,
    inFlightId,
    refreshedAt,
    refreshFailure,
    pending,
    rejections,
  ];

  Set<ScheduleAction> actionsFor(Reservation reservation) => actions[reservation.id] ?? const {};

  bool get isBusy => inFlightId != null;

  @override
  String toString() => [
    'DailyScheduleLoaded(${schedule.reservations.length} reservations',
    ', cursor ${cursor.row}:${cursor.column}',
    if (selectedId case final id?) ', selected ${id.value}',
    if (inFlightId case final id?) ', in flight ${id.value}',
    if (notice case final notice?) ', ${notice.runtimeType}',
    if (refreshFailure != null) ', not refreshed',
    if (pending.isNotEmpty) ', ${pending.length} pending',
    if (rejections.isNotEmpty) ', ${rejections.length} rejected',
    ')',
  ].join();

  Reservation? get selected =>
      selectedId == null ? null : schedule.reservations.where((r) => r.id == selectedId).firstOrNull;

  bool get isEmpty => schedule.reservations.isEmpty;

  DateTime? get cursorTime => schedule.halfHours.isEmpty ? null : schedule.halfHours[cursor.column];

  Reservation? get reservationAtCursor => schedule.tables.isEmpty || schedule.halfHours.isEmpty
      ? null
      : schedule.reservationAt(schedule.tables[cursor.row], schedule.halfHours[cursor.column]);

  ScheduleCursor clamp(ScheduleCursor cursor) => (
    row: cursor.row.clamp(0, schedule.tables.isEmpty ? 0 : schedule.tables.length - 1),
    column: cursor.column.clamp(0, schedule.halfHours.isEmpty ? 0 : schedule.halfHours.length - 1),
  );

  DailyScheduleLoaded copyWith({
    DailySchedule? schedule,
    Map<ReservationId, Set<ScheduleAction>>? actions,
    ScheduleCursor? cursor,
    ReservationId? selectedId,
    bool clearSelection = false,
    ScheduleNotice? notice,
    bool clearNotice = false,
    ReservationId? inFlightId,
    bool clearInFlight = false,
    DateTime? refreshedAt,
    Object? refreshFailure,
    bool clearRefreshFailure = false,
    Set<ReservationId>? pending,
    List<RejectedChange>? rejections,
  }) {
    return DailyScheduleLoaded(
      day: day,
      schedule: schedule ?? this.schedule,
      actions: actions ?? this.actions,
      cursor: cursor ?? this.cursor,
      selectedId: clearSelection ? null : (selectedId ?? this.selectedId),
      notice: clearNotice ? null : (notice ?? this.notice),
      inFlightId: clearInFlight ? null : (inFlightId ?? this.inFlightId),
      refreshedAt: refreshedAt ?? this.refreshedAt,
      refreshFailure: clearRefreshFailure ? null : (refreshFailure ?? this.refreshFailure),
      pending: pending ?? this.pending,
      rejections: rejections ?? this.rejections,
    );
  }
}

sealed class ScheduleNotice extends Equatable {
  const ScheduleNotice();

  @override
  List<Object?> get props => const [];
}

final class ScheduleActionSucceeded extends ScheduleNotice {
  const ScheduleActionSucceeded(this.reservation);

  final Reservation reservation;

  @override
  List<Object?> get props => [reservation];
}

final class ScheduleActionRejected extends ScheduleNotice {
  const ScheduleActionRejected(this.error);

  final DomainError error;

  @override
  List<Object?> get props => [error];
}

final class ScheduleActionFailed extends ScheduleNotice {
  const ScheduleActionFailed(this.cause);

  final Object cause;

  @override
  List<Object?> get props => [cause];
}
