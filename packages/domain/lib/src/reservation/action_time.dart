import '../errors.dart';
import '../result.dart';
import '../user.dart';

const actionClockSkew = Duration(minutes: 2);
const maxActionAge = Duration(hours: 12);

Result<DateTime> actionTime({required User by, required DateTime? recordedAt, required DateTime now}) {
  if (recordedAt == null) return Success(now);
  if (!by.role.isStaff) return const Failure(NotAllowed());
  if (recordedAt.isAfter(now.add(actionClockSkew))) return const Failure(ActionTimeInFuture());
  if (recordedAt.isBefore(now.subtract(maxActionAge))) return const Failure(ActionTooOld(max: maxActionAge));
  return Success(recordedAt.isAfter(now) ? now : recordedAt);
}
