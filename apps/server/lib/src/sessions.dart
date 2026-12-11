// Ready for copy; adapt User and Role.
import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';
import 'package:domain/domain.dart';
import 'package:relic/relic.dart' hide Result;
import 'package:use_cases/use_cases.dart';

import 'account_store.dart';
import 'http.dart';
import 'passwords.dart';

final class Session {
  const Session({required this.user, required this.expiresAt});

  final User user;
  final DateTime expiresAt;
}

final currentSession = ContextProperty<Session>('session');

const _signInRequired = ProblemDto(status: 401, code: ErrorCodes.signInRequired, title: 'Sign in required');
const _sessionExpired = ProblemDto(status: 401, code: ErrorCodes.sessionExpired, title: 'Session expired');
const _invalidCredentials = ProblemDto(status: 401, code: ErrorCodes.invalidCredentials, title: 'Invalid credentials');
const _wrongPassword = ProblemDto(status: 403, code: ErrorCodes.invalidCredentials, title: 'Wrong password');
const _algorithm = JWTAlgorithm.HS256;

final class SessionHandlers {
  SessionHandlers({
    required this.accounts,
    required String secret,
    required this.ttl,
    this.secureCookie = false,
    this.clock = const SystemClock(),
  }) : _key = SecretKey(secret),
       _noAccountHash = hashPassword('no such account');

  final AccountStore accounts;
  final Duration ttl;
  final bool secureCookie;
  final Clock clock;
  final SecretKey _key;
  final Future<String> _noAccountHash;

  Handler signedIn(Handler handler) => (Request request) async {
    final token = _tokenOf(request);
    if (token == null) return _unauthorized(_signInRequired);
    final session = await _sessionOf(token);
    if (session == null) return _unauthorized(_sessionExpired);
    currentSession[request] = session;
    return handler(request);
  };

  Handler optionallySignedIn(Handler handler) => (Request request) async {
    final session = switch (_tokenOf(request)) {
      final token? => await _sessionOf(token),
      null => null,
    };
    if (session != null) currentSession[request] = session;
    return handler(request);
  };

  Future<Response> logIn(Request request) async {
    final body = LoginDto.fromJson(await readObject(request));
    final account = await accounts.account(body.username);
    final matches = await verifyPassword(body.password, account?.passwordHash ?? await _noAccountHash);
    if (account == null || !matches) return _unauthorized(_invalidCredentials);
    final user = account.user;
    final token = JWT({
      'name': user.name,
      'role': user.role.name,
    }, subject: user.id.value).sign(_key, algorithm: _algorithm, expiresIn: ttl);
    final expiresAt = _verify(token)!.expiresAt;
    final dto = SessionDto(user: user.toDto(), expiresAt: expiresAt, token: body.cookie ? null : token);
    final response = json(201, dto.toJson());
    if (!body.cookie) return response;
    return response.copyWith(
      headers: response.headers.transform((headers) => headers.setCookie = _cookie(token, maxAge: ttl.inSeconds)),
    );
  }

  Future<Response> current(Request request) async {
    final session = currentSession.get(request);
    return json(200, SessionDto(user: session.user.toDto(), expiresAt: session.expiresAt).toJson());
  }

  Future<Response> logOut(Request request) async => _signedOut();

  Future<Response> deleteAccount(Request request) async {
    final user = currentSession.get(request).user;
    final body = AccountDeletionDto.fromJson(await readObject(request));
    if (!AccessPolicy.canDeleteOwnAccount(user)) return problem(const NotAllowed());
    final account = await accounts.accountOf(user.id);
    if (account == null || !await verifyPassword(body.password, account.passwordHash)) {
      return problemResponse(_wrongPassword);
    }
    await accounts.delete(user.id, at: clock.now());
    return _signedOut();
  }

  Response _signedOut() =>
      Response.noContent(headers: Headers.build((headers) => headers.setCookie = _cookie('', maxAge: 0)));

  SetCookieHeader _cookie(String value, {required int maxAge}) => SetCookieHeader(
    name: ApiCookies.session,
    value: value,
    path: Uri.parse('/'),
    maxAge: maxAge,
    httpOnly: true,
    secure: secureCookie,
    sameSite: SameSite.lax,
  );

  Response _unauthorized(ProblemDto problem) {
    final response = problemResponse(problem);
    return response.copyWith(
      headers: response.headers.transform((headers) => headers['WWW-Authenticate'] = ['Bearer']),
    );
  }

  Future<Session?> _sessionOf(String token) async {
    final verified = _verify(token);
    if (verified == null) return null;
    final user = await accounts.user(verified.user.id);
    return user == null ? null : Session(user: user, expiresAt: verified.expiresAt);
  }

  Session? _verify(String token) {
    try {
      if (JWT.decode(token).header?['alg'] != _algorithm.name) return null;
      return switch (JWT.verify(token, _key).payload) {
        {'sub': final String id, 'name': final String name, 'role': final String role, 'exp': final int exp} => Session(
          user: User(id: UserId(id), name: name, role: Role.values.byName(role)),
          expiresAt: DateTime.fromMillisecondsSinceEpoch(exp * 1000, isUtc: true),
        ),
        _ => null,
      };
    } on JWTException {
      return null;
    } on ArgumentError {
      return null;
    }
  }

  String? _tokenOf(Request request) => switch (request.headers.authorization) {
    BearerAuthorizationHeader(:final token) => token,
    _ => request.headers.cookie?.getCookie(ApiCookies.session)?.value,
  };
}
