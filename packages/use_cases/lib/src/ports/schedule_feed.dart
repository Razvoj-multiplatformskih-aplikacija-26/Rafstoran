import 'package:domain/domain.dart';

import '../daily_schedule.dart';

abstract interface class ScheduleFeed {
  Stream<ScheduleSnapshot?> watch(DateTime localDay);

  Future<void> refresh(DateTime localDay);

  Future<void> acknowledge(String changeKey);
}

final class ScheduleSnapshot {
  const ScheduleSnapshot(
    this.schedule, {
    required this.refreshedAt,
    this.pending = const {},
    this.rejections = const [],
  });

  final DailySchedule schedule;
  final DateTime refreshedAt;

  final Set<ReservationId> pending;

  final List<RejectedChange> rejections;
}

final class RejectedChange {
  const RejectedChange({
    required this.key,
    required this.reservationId,
    required this.day,
    required this.intended,
    required this.reason,
  });

  final String key;
  final ReservationId reservationId;
  final DateTime day;
  final ReservationStatus intended;

  final DomainError? reason;

  @override
  bool operator ==(Object other) => other is RejectedChange && other.key == key && other.reason == reason;

  @override
  int get hashCode => Object.hash(key, reason);

  @override
  String toString() => 'RejectedChange($key, $intended, $reason)';
}
