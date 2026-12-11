import 'dart:convert';

import 'package:api_client/api_client.dart';
import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

ReservationRequest lastTableFor(String guest) => ReservationRequest(
  guest: AccountGuest(UserId(guest)),
  status: const Pending(),
  slot: TimeSlot.existing(DateTime.utc(2026, 10, 30, 18)),
  partySize: PartySize.parse(10).valueOrNull!,
);

HttpReservationRepository reservationsOver(MockClient server, {TokenStore? tokens}) => HttpReservationRepository(
  ApiClient(
    baseUri: Uri.parse('http://localhost:8080'),
    appVersion: 'test/1.0.0',
    tokens: tokens,
    httpClient: server,
    keepsSessionInCookie: false,
  ),
);

void main() {
  test('the server taking the last table first reaches the client as NoTableAvailable', () async {
    final tokens = MemoryTokenStore();
    await tokens.write('token-of-ana');
    final server = MockClient((request) async {
      expect(request.url.path, ApiPaths.reservations);
      expect(request.headers['Authorization'], 'Bearer token-of-ana');
      final problem = const ProblemDto(status: 409, code: ErrorCodes.noTableAvailable, title: 'No table available');
      return http.Response(jsonEncode(problem.toJson()), 409, headers: {'content-type': ProblemDto.mediaType});
    });

    final result = await reservationsOver(server, tokens: tokens).create(lastTableFor('u-ana'));

    expect(result, const Failure<Reservation>(NoTableAvailable()));
  });

  test('a status this client does not know keeps the rest of the list readable', () async {
    final known = Reservation(
      id: const ReservationId('r-1'),
      guest: const AccountGuest(UserId('u-ana')),
      slot: TimeSlot.existing(DateTime.utc(2026, 10, 30, 18)),
      partySize: PartySize.parse(2).valueOrNull!,
      createdAt: DateTime.utc(2026, 10, 28, 9),
    );
    final newer = {
      ...known.toDto().toJson(),
      'id': 'r-2',
      'status': {'kind': 'seated'},
    };
    final server = MockClient((request) async {
      expect(request.headers[ApiHeaders.appVersion], 'test/1.0.0');
      return http.Response(jsonEncode([known.toDto().toJson(), newer]), 200);
    });

    final reservations = await reservationsOver(server).reservationsOf(const UserId('u-ana'));

    expect(reservations.map((r) => r.status), [const Pending(), const UnknownStatus('seated')]);
  });

  test('a server that cannot be reached becomes a RepositoryException the screens can explain', () async {
    final server = MockClient((request) async => throw http.ClientException('Connection refused', request.url));

    expect(
      reservationsOver(server).create(lastTableFor('u-ana')),
      throwsA(isA<RepositoryException>().having((e) => e.failure, 'failure', RepositoryFailure.unreachable)),
    );
  });
  test('a replayed answer to a queued change is followed by a read of the reservation as it is now', () async {
    final booked = Reservation(
      id: const ReservationId('r-1'),
      guest: const AccountGuest(UserId('u-ana')),
      slot: TimeSlot.existing(DateTime.utc(2026, 10, 30, 18)),
      partySize: PartySize.parse(2).valueOrNull!,
      createdAt: DateTime.utc(2026, 10, 28, 9),
    );
    final confirmed = booked.copyWith(
      status: Confirmed(confirmedBy: const UserId('u-waiter'), at: DateTime.utc(2026, 10, 29, 10)),
    );
    final cancelled = booked.copyWith(
      status: Cancelled(
        reason: 'Gost zvao',
        cancelledBy: const UserId('u-manager'),
        at: DateTime.utc(2026, 10, 29, 10, 5),
      ),
    );
    final requests = <String>[];
    final server = MockClient((request) async {
      requests.add('${request.method} ${request.url.path}');
      if (request.method == 'POST') {
        expect(request.headers[ApiHeaders.idempotencyKey], 'key-1');
        return http.Response(jsonEncode(confirmed.toDto().toJson()), 200, headers: {'idempotent-replayed': 'true'});
      }
      return http.Response(jsonEncode(cancelled.toDto().toJson()), 200);
    });

    final result = await reservationsOver(server)
        .send(const ReservationId('r-1'), confirmed.status, idempotencyKey: 'key-1');

    expect(requests, ['POST ${ApiPaths.confirmation('r-1')}', 'GET ${ApiPaths.reservation('r-1')}']);
    expect(result, isA<Success<Reservation>>().having((s) => s.value.status, 'status', cancelled.status));
  });
  test('a replayed answer stays a success when the following read is refused', () async {
    final confirmed = Reservation(
      id: const ReservationId('r-1'),
      guest: const AccountGuest(UserId('u-ana')),
      slot: TimeSlot.existing(DateTime.utc(2026, 10, 30, 18)),
      partySize: PartySize.parse(2).valueOrNull!,
      createdAt: DateTime.utc(2026, 10, 28, 9),
      status: Confirmed(confirmedBy: const UserId('u-waiter'), at: DateTime.utc(2026, 10, 29, 10)),
    );
    final server = MockClient((request) async {
      if (request.method == 'POST') {
        return http.Response(jsonEncode(confirmed.toDto().toJson()), 200, headers: {'idempotent-replayed': 'true'});
      }
      final problem = const ProblemDto(status: 400, code: 'unknown-problem', title: 'Unknown problem');
      return http.Response(jsonEncode(problem.toJson()), 400, headers: {'content-type': ProblemDto.mediaType});
    });

    final result = await reservationsOver(server)
        .send(const ReservationId('r-1'), confirmed.status, idempotencyKey: 'key-1');

    expect(result, isA<Success<Reservation>>().having((s) => s.value.status, 'status', confirmed.status));
  });

  test('the menu is read without signing in', () async {
    final server = MockClient((request) async {
      expect(request.url.path, ApiPaths.menu);
      expect(request.headers.containsKey('Authorization'), isFalse);
      const item = MenuItemDto(id: 'm-11', name: 'Domaća limunada', description: '', category: 'drinks', price: 290);
      return http.Response.bytes(utf8.encode(jsonEncode([item.toJson()])), 200);
    });
    final api = ApiClient(
      baseUri: Uri.parse('http://localhost:8080'),
      appVersion: 'test/1.0.0',
      httpClient: server,
      keepsSessionInCookie: false,
    );

    final menu = await HttpMenuCatalog(api).menu();

    expect(menu.single.name, 'Domaća limunada');
    expect(menu.single.category, MenuCategory.drinks);
  });

  test('deleting the account sends the password once and forgets the token only when the server agrees', () async {
    final tokens = MemoryTokenStore();
    await tokens.write('token');
    final passwords = <String>[];
    final server = MockClient((request) async {
      final password = AccountDeletionDto.fromJson(jsonDecode(request.body) as Map<String, Object?>).password;
      passwords.add(password);
      if (password == 'tačna lozinka') return http.Response('', 204);
      final wrong = const ProblemDto(status: 403, code: ErrorCodes.invalidCredentials, title: 'Wrong password');
      return http.Response(jsonEncode(wrong.toJson()), 403, headers: {'content-type': 'application/problem+json'});
    });
    final accounts = HttpAccountRepository(
      ApiClient(
        baseUri: Uri.parse('http://localhost:8080'),
        appVersion: 'test/1.0.0',
        tokens: tokens,
        httpClient: server,
        keepsSessionInCookie: false,
      ),
    );

    final wrong = await accounts.deleteAccount(password: 'pogrešna');
    final tokenAfterWrong = await tokens.read();
    final deleted = await accounts.deleteAccount(password: 'tačna lozinka');

    expect([wrong, deleted], [AccountDeletion.wrongPassword, AccountDeletion.deleted]);
    expect(tokenAfterWrong, 'token');
    expect(await tokens.read(), isNull);
    expect(passwords, ['pogrešna', 'tačna lozinka']);
  });
}
