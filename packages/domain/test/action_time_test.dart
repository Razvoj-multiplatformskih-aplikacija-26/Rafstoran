import 'package:domain/domain.dart';
import 'package:test/test.dart';

import 'fixtures.dart';

void main() {
  final now = DateTime.utc(2026, 12, 3, 19);

  test('without a recorded time a change counts at the server time', () {
    expect(actionTime(by: waiter, recordedAt: null, now: now), Success(now));
  });

  test('staff keep the time a change was recorded without network, up to 12 hours back', () {
    final earlier = now.subtract(const Duration(hours: 3));
    expect(actionTime(by: waiter, recordedAt: earlier, now: now), Success(earlier));
    expect(
      actionTime(by: waiter, recordedAt: now.subtract(const Duration(hours: 12, minutes: 1)), now: now),
      const Failure<DateTime>(ActionTooOld(max: maxActionAge)),
    );
  });

  test('a clock a minute ahead is tolerated and clamped; ten minutes ahead is refused', () {
    expect(actionTime(by: manager, recordedAt: now.add(const Duration(minutes: 1)), now: now), Success(now));
    expect(
      actionTime(by: manager, recordedAt: now.add(const Duration(minutes: 10)), now: now),
      const Failure<DateTime>(ActionTimeInFuture()),
    );
  });

  test('a guest may not choose the time of a change', () {
    expect(actionTime(by: guest, recordedAt: now, now: now), const Failure<DateTime>(NotAllowed()));
  });

  test('the same outcome wanted twice is not a conflict; a different one is', () {
    final confirmed = Confirmed(confirmedBy: waiter.id, at: now);
    final cancelled = Cancelled(reason: '', cancelledBy: manager.id, at: now);
    expect(sameIntent(confirmed, Confirmed(confirmedBy: manager.id, at: now)), isTrue);
    expect(sameIntent(cancelled, confirmed), isFalse);
    expect(sameIntent(const Pending(), const Pending()), isFalse);
  });
}
