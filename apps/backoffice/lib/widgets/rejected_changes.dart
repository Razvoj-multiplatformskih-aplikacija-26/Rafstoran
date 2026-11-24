import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:ui/ui.dart';
import 'package:use_cases/use_cases.dart';

class RejectedChanges extends StatelessWidget {
  const RejectedChanges({super.key, required this.rejections, required this.schedule, required this.onRead});

  final List<RejectedChange> rejections;
  final DailySchedule schedule;
  final ValueChanged<RejectedChange> onRead;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Material(
        color: scheme.errorContainer,
        child: Column(
          children: [
            for (final change in rejections)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: scheme.onErrorContainer),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        rejectionMessage(change, schedule),
                        style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer),
                      ),
                    ),
                    TextButton(onPressed: () => onRead(change), child: const Text('U redu')),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String rejectionMessage(RejectedChange change, DailySchedule schedule) {
  final action = switch (change.intended) {
    Confirmed() => 'Potvrdi',
    Arrived() => 'Gost stigao',
    NoShow() => 'Gost nije došao',
    Cancelled() => 'Otkaži',
    Pending() || UnknownStatus() => 'Izmena',
  };
  final reservation = schedule.reservations.where((r) => r.id == change.reservationId).firstOrNull;
  final which = reservation == null
      ? 'rezervacija za ${formatShortDate(change.day)}'
      : '${formatTime(reservation.slot.start)} · ${schedule.guestNameOf(reservation) ?? 'Gost'}';
  String who(UserId id) => schedule.staff[id]?.name ?? 'drugo radno mesto';
  final reason = switch (change.reason) {
    InvalidTransition(from: Confirmed(:final confirmedBy, :final at)) =>
      'Rezervacija je u međuvremenu potvrđena u ${formatTime(at)} (${who(confirmedBy)}).',
    InvalidTransition(from: Cancelled(:final cancelledBy, :final at)) =>
      'Rezervacija je u međuvremenu otkazana u ${formatTime(at)} (${who(cancelledBy)}).',
    InvalidTransition(from: Arrived(:final arrivedAt)) =>
      'Dolazak gosta je u međuvremenu zabeležen u ${formatTime(arrivedAt)}.',
    InvalidTransition(from: NoShow(:final recordedBy, :final at)) =>
      'U međuvremenu je zabeleženo da gost nije došao, u ${formatTime(at)} (${who(recordedBy)}).',
    InvalidTransition() => 'Rezervacija je u međuvremenu promenjena.',
    final error? => error.message,
    null => 'Razlog nije poznat ovoj verziji aplikacije.',
  };
  return 'Server nije prihvatio izmenu „$action“ ($which). $reason Prikazano je stanje sa servera.';
}
