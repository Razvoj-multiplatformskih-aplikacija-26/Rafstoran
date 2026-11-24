import 'dart:io';

import 'package:api_client/api_client.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:use_cases/use_cases.dart';

import 'data/local/local_database.dart';
import 'data/local_first_schedule.dart';
import 'data/local_first_sessions.dart';
import 'data/secure_token_store.dart';
import 'dependencies.dart';

BackofficeDependencies serverDependencies({required Uri baseUri}) {
  const clock = SystemClock();
  final place = workstation(Platform.environment['RAFSTORAN_WORKSTATION']);
  final api = ApiClient(
    baseUri: baseUri,
    appVersion: BackofficeDependencies.appVersion,
    tokens: SecureTokenStore(key: place == null ? 'rafstoran_session' : 'rafstoran_session_$place'),
  );
  final database = LocalDatabase(
    driftDatabase(
      name: place == null ? 'rafstoran' : 'rafstoran-$place',
      native: const DriftNativeOptions(databaseDirectory: getApplicationSupportDirectory),
    ),
  );
  final reservations = HttpReservationRepository(api);
  final schedule = LocalFirstSchedule(
    schedules: HttpScheduleRepository(api),
    reservations: reservations,
    sender: reservations,
    database: database,
    clock: clock,
  );
  return BackofficeDependencies(
    clock: clock,
    schedules: schedule,
    reservations: schedule,
    slots: HttpSlotRepository(api),
    sessions: LocalFirstSessions(remote: HttpSessionRepository(api), database: database),
    queuesChanges: true,
  );
}

String? workstation(String? value) {
  if (value == null || value.isEmpty) return null;
  if (!RegExp(r'^[a-z0-9-]{1,20}$').hasMatch(value)) {
    throw ArgumentError.value(value, 'RAFSTORAN_WORKSTATION', 'Use 1 to 20 lowercase letters, digits or dashes');
  }
  return value;
}
