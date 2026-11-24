import 'package:backoffice/data/fake_schedule.dart';
import 'package:backoffice/widgets/rejected_changes.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:use_cases/use_cases.dart';

import 'support.dart';

void main() {
  setUpAll(initializeTestEnvironment);

  testWidgets('a refused change says what was refused, who changed the reservation and when', (tester) async {
    final restaurant = FakeSchedule(clock: FixedClock(fridayAfternoon), latency: Duration.zero);
    final schedule = (await tester.runAsync(() => restaurant.scheduleFor(restaurantDay(fridayAfternoon))))!;
    final reservation = schedule.reservations.first;
    final cancelledAt = reservation.slot.start.subtract(const Duration(hours: 3));
    final cancelled = Cancelled(reason: '', cancelledBy: staffManager.id, at: cancelledAt);
    final change = RejectedChange(
      key: 'k-1',
      reservationId: reservation.id,
      day: schedule.day,
      intended: Confirmed(confirmedBy: staffWaiter.id, at: fridayAfternoon),
      reason: InvalidTransition(
        from: cancelled,
        to: Confirmed(confirmedBy: staffWaiter.id, at: fridayAfternoon),
      ),
    );
    String? read;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RejectedChanges(rejections: [change], schedule: schedule, onRead: (change) => read = change.key),
        ),
      ),
    );

    expect(find.textContaining('Server nije prihvatio izmenu „Potvrdi“'), findsOneWidget);
    expect(find.textContaining('otkazana u'), findsOneWidget);
    expect(find.textContaining('Nenad Popović'), findsOneWidget);
    await tester.tap(find.text('U redu'));
    expect(read, 'k-1');
  });
}
