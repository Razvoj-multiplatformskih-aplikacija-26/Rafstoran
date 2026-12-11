@Tags(['db'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:domain/domain.dart';
import 'package:http/http.dart' as http;
import 'package:postgres/postgres.dart';
import 'package:relic/relic.dart' show IOAdapter, RelicServer;
import 'package:server/server.dart';
import 'package:server/src/passwords.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

late Pool<void> database;
late RelicServer server;
late Uri base;
late String demoPassword;
late String jwtSecret;

const testGuests = 14;

Future<String> logIn(String login) async {
  final answer = await http.post(
    base.replace(path: ApiPaths.sessions),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(LoginDto(username: login, password: demoPassword).toJson()),
  );
  return SessionDto.fromJson(jsonDecode(answer.body) as Map<String, Object?>).token!;
}

Map<String, String> as(String token) => {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};

Future<http.Response> reserve(String token, String guest, DateTime start, {int partySize = 10, String? note}) =>
    http.post(
      base.replace(path: ApiPaths.reservations),
      headers: as(token),
      body: jsonEncode(
        NewReservationDto(
          guest: GuestDto(kind: GuestDto.account, id: guest),
          start: start,
          partySize: partySize,
          note: note,
        ).toJson(),
      ),
    );

Future<DateTime> slotWithOneTableForTen() async {
  final day = DateTime.now().add(const Duration(days: 3));
  final answer = await http.get(
    base.replace(path: ApiPaths.slots, queryParameters: {ApiQuery.day: dayToJson(day), ApiQuery.partySize: '10'}),
    headers: as(await logIn('waiter1')),
  );
  final slots = [
    for (final slot in jsonDecode(answer.body) as List<Object?>) SlotDto.fromJson(slot! as Map<String, Object?>),
  ];
  return slots.firstWhere((slot) => slot.freeTables == 1).start;
}

Future<void> migrateWithDbmate(Uri databaseUrl) async {
  final insideCompose = databaseUrl.replace(host: 'db', port: 5432, path: '/rafstoran_test');
  final result = await Process.run('docker', [
    'compose',
    'run',
    '--rm',
    '-e',
    'DATABASE_URL=$insideCompose',
    'migrate',
  ], workingDirectory: '../..');
  if (result.exitCode != 0) throw StateError('dbmate failed: ${result.stderr}');
}

Uri confirmation(String id) => base.replace(path: ApiPaths.confirmation(id));

Uri cancellation(String id) => base.replace(path: ApiPaths.cancellation(id));

final cancel = jsonEncode(const CancellationDto(reason: 'test').toJson());

Future<String> reservationOf(String login, String guestId) async {
  final created = await reserve(await logIn(login), guestId, await slotWithOneTableForTen(), partySize: 2);
  return (jsonDecode(created.body) as Map<String, Object?>)['id']! as String;
}

ReservationStatusDto statusOf(http.Response response) =>
    ReservationDto.fromJson(jsonDecode(response.body) as Map<String, Object?>).status;

Future<String> pastConfirmedReservation(String guestId, DateTime start) async {
  final rows = await database.execute(
    Sql.named("""
      INSERT INTO reservations (guest_id, table_id, starts_at, ends_at, party_size, status, status_by, status_at, created_at)
      SELECT @guest, id, @start, @end, 2, 'confirmed', 'u-waiter', @created, @created
      FROM dining_tables
      WHERE id NOT IN (
        SELECT table_id FROM reservations
        WHERE status IN ('pending', 'confirmed', 'arrived') AND tstzrange(starts_at, ends_at) && tstzrange(@start, @end)
      )
      ORDER BY capacity DESC
      LIMIT 1
      RETURNING id::text
    """),
    parameters: {
      'guest': guestId,
      'start': start,
      'end': start.add(TimeSlot.duration),
      'created': start.subtract(const Duration(days: 1)),
    },
  );
  return rows.single.single! as String;
}

String codeOf(http.Response response) => (jsonDecode(response.body) as Map<String, Object?>)['code']! as String;

void main() {
  setUpAll(() async {
    initializeDomainTimeZones();
    final config = ServerConfig.fromEnvironment(serverEnvironment());
    demoPassword = config.demoPassword!;
    jwtSecret = config.jwtSecret;
    final admin = Pool<void>.withUrl(config.databaseUrl);
    await admin.execute('DROP DATABASE IF EXISTS rafstoran_test WITH (FORCE)');
    await admin.execute('CREATE DATABASE rafstoran_test');
    await admin.close();
    database = Pool<void>.withUrl(Uri.parse(config.databaseUrl).replace(path: '/rafstoran_test').toString());
    await migrateWithDbmate(Uri.parse(config.databaseUrl));
    await seedDemoData(database, now: DateTime.now(), demoPassword: demoPassword);
    final hash = await hashPassword(demoPassword);
    for (var n = 1; n <= testGuests; n++) {
      await database.execute(
        Sql.named(
          "INSERT INTO users (id, name, role, login, password_hash) VALUES (@id, @login, 'guest', @login, @hash)",
        ),
        parameters: {'id': 'u-test-$n', 'login': 'test$n', 'hash': hash},
      );
    }
    final store = RestaurantStore(database);
    const clock = SystemClock();
    final restaurant = PostgresRestaurant(store, clock: clock);
    final handlers = RestaurantHandlers(restaurant: restaurant, clock: clock);
    final sessions = SessionHandlers(
      accounts: AccountStore(database),
      secret: jwtSecret,
      ttl: const Duration(hours: 1),
    );
    server = RelicServer(() => IOAdapter.bind(InternetAddress.loopbackIPv4, port: 0));
    await server.mountAndStart(
      buildHandler(
        handlers,
        sessions,
        idempotency: IdempotencyKeys(database, clock: clock),
        corsOrigins: const [],
      ),
    );
    base = Uri.parse('http://localhost:${server.port}');
  });

  tearDownAll(() async {
    await server.close();
    await database.close();
  });

  test('the menu is public and comes in the order the restaurant set', () async {
    final answer = await http.get(base.replace(path: ApiPaths.menu));
    final menu = [
      for (final item in jsonDecode(answer.body) as List<Object?>)
        MenuItemDto.fromJson(item! as Map<String, Object?>).toDomain(),
    ];

    expect(answer.statusCode, 200);
    expect(menu.first.category, MenuCategory.starters);
    expect(menu.last.category, MenuCategory.drinks);
    expect(menuByCategory(menu), hasLength(MenuCategory.values.length));
  });

  test('two guests at the same moment for the last table: the database lets exactly one in', () async {
    final start = await slotWithOneTableForTen();
    final first = await logIn('test1');
    final second = await logIn('test2');

    final answers = await Future.wait([reserve(first, 'u-test-1', start), reserve(second, 'u-test-2', start)]);

    expect(answers.map((answer) => answer.statusCode), unorderedEquals([201, 409]));
    expect(codeOf(answers.firstWhere((answer) => answer.statusCode == 409)), ErrorCodes.noTableAvailable);
  });

  test('guests booking one slot at the same moment each get a table while tables are free', () async {
    final start = await slotWithOneTableForTen();
    final waiter = await logIn('waiter1');
    final guests = ['u-test-3', 'u-test-4', 'u-test-5', 'u-test-6'];

    final answers = await Future.wait([for (final guest in guests) reserve(waiter, guest, start, partySize: 2)]);

    expect(answers.map((answer) => answer.statusCode), everyElement(201));
    final tables = {for (final answer in answers) (jsonDecode(answer.body) as Map<String, Object?>)['tableId']};
    expect(tables, hasLength(guests.length));
  });

  test('one guest booking the same slot from two devices at once keeps one table', () async {
    final start = await slotWithOneTableForTen();

    final phone = await logIn('test7');
    final browser = await logIn('test7');

    final answers = await Future.wait([
      reserve(phone, 'u-test-7', start, partySize: 2),
      reserve(browser, 'u-test-7', start, partySize: 2),
    ]);

    expect(answers.map((answer) => answer.statusCode), unorderedEquals([201, 409]));
    expect(codeOf(answers.firstWhere((answer) => answer.statusCode == 409)), ErrorCodes.guestAlreadyBooked);
  });

  test('a note of 201 characters sent around the app is refused by the same rule as in the app', () async {
    final start = await slotWithOneTableForTen();

    final answer = await reserve(await logIn('guest1'), 'u-guest', start, partySize: 2, note: 'a' * 201);

    expect(answer.statusCode, 422);
    expect(codeOf(answer), ErrorCodes.noteTooLong);
  });

  test(
    'another guest changing the id in the call neither sees nor cancels the reservation; a guest may not confirm',
    () async {
      final owner = await logIn('test8');
      final created = await reserve(owner, 'u-test-8', await slotWithOneTableForTen(), partySize: 2);
      final id = (jsonDecode(created.body) as Map<String, Object?>)['id']! as String;
      final cancel = jsonEncode(const CancellationDto(reason: 'test').toJson());

      final intruder = await logIn('guest1');
      final seen = await http.get(base.replace(path: ApiPaths.reservation(id)), headers: as(intruder));
      final cancelled = await http.post(
        base.replace(path: ApiPaths.cancellation(id)),
        headers: as(intruder),
        body: cancel,
      );
      final confirmedByOwner = await http.post(base.replace(path: ApiPaths.confirmation(id)), headers: as(owner));

      expect([seen.statusCode, cancelled.statusCode, confirmedByOwner.statusCode], [404, 404, 403]);
    },
  );

  test(
    'a token whose time has passed or that names another algorithm gets 401 and a code the clients understand',
    () async {
      final expired = JWT({
        'name': 'Gost',
        'role': 'guest',
        'exp': DateTime.now().subtract(const Duration(hours: 1)).millisecondsSinceEpoch ~/ 1000,
      }, subject: 'u-guest').sign(SecretKey(jwtSecret), noIssueAt: true);
      final otherAlgorithm = JWT(
        const {'name': 'Gost', 'role': 'guest'},
        subject: 'u-guest',
      ).sign(SecretKey(jwtSecret), algorithm: JWTAlgorithm.HS512, expiresIn: const Duration(hours: 1));
      final mine = base.replace(path: ApiPaths.reservationsOfGuest('u-guest'));

      final answers = [await http.get(mine, headers: as(expired)), await http.get(mine, headers: as(otherAlgorithm))];

      expect(answers.map((answer) => answer.statusCode), [401, 401]);
      expect(answers.map(codeOf), everyElement(ErrorCodes.sessionExpired));
      expect(answers.first.headers['www-authenticate'], 'Bearer');
    },
  );

  test('a change made after another place changed the reservation is refused with who changed it and when', () async {
    final id = await reservationOf('test9', 'u-test-9');

    final cancelled = await http.post(cancellation(id), headers: as(await logIn('manager1')), body: cancel);
    final confirmed = await http.post(confirmation(id), headers: as(await logIn('waiter1')));

    expect([cancelled.statusCode, confirmed.statusCode], [200, 409]);
    final problem = ProblemDto.fromJson(jsonDecode(confirmed.body) as Map<String, Object?>);
    expect(problem.code, ErrorCodes.invalidTransition);
    expect((problem.from?.kind, problem.from?.by), (ReservationStatusDto.cancelled, 'u-manager'));
  });

  test('two places that want the same outcome at once both succeed, with the status recorded first', () async {
    final id = await reservationOf('test10', 'u-test-10');
    final waiter = as(await logIn('waiter1'));
    final manager = as(await logIn('manager1'));

    final answers = await Future.wait([
      http.post(confirmation(id), headers: waiter),
      http.post(confirmation(id), headers: manager),
    ]);

    expect(answers.map((answer) => answer.statusCode), [200, 200]);
    expect(statusOf(answers.first).toJson(), statusOf(answers.last).toJson());
  });

  test('a repeated change with the same Idempotency-Key gets the first answer, even after another change', () async {
    final id = await reservationOf('test11', 'u-test-11');
    final waiter = {...as(await logIn('waiter1')), ApiHeaders.idempotencyKey: 'confirm-$id'};

    final first = await http.post(confirmation(id), headers: waiter);
    await http.post(cancellation(id), headers: as(await logIn('manager1')), body: cancel);
    final repeated = await http.post(confirmation(id), headers: waiter);
    final withoutKey = await http.post(confirmation(id), headers: as(await logIn('waiter1')));

    expect([first.statusCode, repeated.statusCode, withoutKey.statusCode], [200, 200, 409]);
    expect(repeated.body, first.body);
    expect(repeated.headers['idempotent-replayed'], 'true');
  });

  test('one key is one request: another request is refused, a running one waits, an abandoned one runs', () async {
    final id = await reservationOf('test12', 'u-test-12');
    final headers = {...as(await logIn('waiter1')), ApiHeaders.idempotencyKey: 'key-$id'};
    final key = {'key': 'key-$id'};

    final first = await http.post(confirmation(id), headers: headers);
    final other = await http.post(cancellation(id), headers: headers, body: cancel);
    await database.execute(
      Sql.named('UPDATE idempotency_keys SET status = NULL, body = NULL WHERE key = @key'),
      parameters: key,
    );
    final running = await http.post(confirmation(id), headers: headers);
    await database.execute(
      Sql.named("UPDATE idempotency_keys SET created_at = now() - interval '2 minutes' WHERE key = @key"),
      parameters: key,
    );
    final abandoned = await http.post(confirmation(id), headers: headers);

    expect([first, other, running, abandoned].map((answer) => answer.statusCode), [200, 422, 409, 200]);
    expect([codeOf(other), codeOf(running)], [ErrorCodes.idempotencyKeyReused, ErrorCodes.idempotencyKeyInUse]);
    expect(statusOf(abandoned).toJson(), statusOf(first).toJson());
  });

  test('a change recorded without network keeps the time it was made, within limits the server sets', () async {
    final now = DateTime.now().toUtc();
    final start = now.subtract(TimeSlot.duration + const Duration(hours: 1));
    final id = await pastConfirmedReservation('u-test-13', start);
    final waiter = as(await logIn('waiter1'));
    Future<http.Response> arrival(DateTime? recordedAt) => http.post(
      base.replace(path: ApiPaths.arrival(id)),
      headers: waiter,
      body: jsonEncode(StatusChangeDto(recordedAt: recordedAt).toJson()),
    );
    final guestCancel = await http.post(
      cancellation(id),
      headers: as(await logIn('test13')),
      body: jsonEncode(CancellationDto(reason: 'test', recordedAt: now).toJson()),
    );

    final answers = [
      await arrival(now.add(const Duration(minutes: 10))),
      await arrival(now.subtract(const Duration(hours: 13))),
      await arrival(null),
      await arrival(start.add(const Duration(minutes: 5))),
    ];

    expect(guestCancel.statusCode, 403);
    expect(answers.map((answer) => answer.statusCode), [422, 422, 422, 200]);
    expect(answers.take(3).map(codeOf), [
      ErrorCodes.actionTimeInFuture,
      ErrorCodes.actionTooOld,
      ErrorCodes.arrivalOutsideSlot,
    ]);
    expect(
      ReservationDto.fromJson(jsonDecode(answers.last.body) as Map<String, Object?>).status.at,
      start.add(const Duration(minutes: 5)),
    );
  });

  test('a guest deletes the account: the old token stops working, the bookings stay without the guest', () async {
    final token = await logIn('test14');
    final upcoming = await reservationOf('test14', 'u-test-14');
    final past = await pastConfirmedReservation('u-test-14', DateTime.now().toUtc().subtract(const Duration(days: 7)));
    final waiter = as(await logIn('waiter1'));
    Future<http.Response> deleteAccount(Map<String, String> headers, String password) => http.post(
      base.replace(path: ApiPaths.accountDeletion),
      headers: headers,
      body: jsonEncode(AccountDeletionDto(password: password).toJson()),
    );
    Future<ReservationDto> asSeenByWaiter(String id) async => ReservationDto.fromJson(
      jsonDecode((await http.get(base.replace(path: ApiPaths.reservation(id)), headers: waiter)).body)
          as Map<String, Object?>,
    );

    final wrongPassword = await deleteAccount(as(token), 'not the password');
    final staffAttempt = await deleteAccount(waiter, demoPassword);
    final deleted = await deleteAccount(as(token), demoPassword);
    final oldToken = await http.get(base.replace(path: ApiPaths.currentSession), headers: as(token));
    final logInAgain = await http.post(
      base.replace(path: ApiPaths.sessions),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(LoginDto(username: 'test14', password: demoPassword).toJson()),
    );
    final [upcomingNow, pastNow] = [await asSeenByWaiter(upcoming), await asSeenByWaiter(past)];
    final account = await database.execute("SELECT name, login, password_hash FROM users WHERE id = 'u-test-14'");

    expect([wrongPassword.statusCode, codeOf(wrongPassword)], [403, ErrorCodes.invalidCredentials]);
    expect([staffAttempt.statusCode, codeOf(staffAttempt)], [403, ErrorCodes.notAllowed]);
    expect(deleted.statusCode, 204);
    expect([oldToken.statusCode, codeOf(oldToken)], [401, ErrorCodes.sessionExpired]);
    expect(logInAgain.statusCode, 401);
    expect(upcomingNow.guest.kind, GuestDto.deletedAccount);
    expect(upcomingNow.status.kind, ReservationStatusDto.cancelled);
    expect(pastNow.guest.kind, GuestDto.deletedAccount);
    expect(pastNow.status.kind, ReservationStatusDto.confirmed);
    expect(account.single, [null, null, null]);
  });

  test('a deleted demo account stays deleted when the server starts again', () async {
    final deleted = await http.post(
      base.replace(path: ApiPaths.accountDeletion),
      headers: as(await logIn('guest2')),
      body: jsonEncode(AccountDeletionDto(password: demoPassword).toJson()),
    );

    await seedDemoData(database, now: DateTime.now(), demoPassword: demoPassword);
    final logInAgain = await http.post(
      base.replace(path: ApiPaths.sessions),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(LoginDto(username: 'guest2', password: demoPassword).toJson()),
    );

    expect(deleted.statusCode, 204);
    expect(logInAgain.statusCode, 401);
  });
}
