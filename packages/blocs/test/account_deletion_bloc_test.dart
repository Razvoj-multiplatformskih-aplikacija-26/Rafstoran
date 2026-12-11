import 'package:bloc_test/bloc_test.dart';
import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';
import 'package:use_cases/use_cases.dart';

import 'session_bloc_test.dart' show RememberedSession;

final class ScriptedAccounts implements AccountRepository {
  ScriptedAccounts(this.answers);

  final List<Object> answers;
  int calls = 0;

  @override
  Future<AccountDeletion> deleteAccount({required String password}) async {
    await Future<void>.delayed(Duration.zero);
    return switch (answers[calls++]) {
      final AccountDeletion answer => answer,
      final Object error => throw error,
    };
  }
}

void main() {
  const guest = User(id: UserId('u-guest'), name: 'guest1', role: Role.guest);
  late ScriptedAccounts accounts;

  blocTest<AccountDeletionBloc, AccountDeletionState>(
    'a wrong password and a lost connection leave the account, the right password deletes it once',
    setUp: () => accounts = ScriptedAccounts([
      AccountDeletion.wrongPassword,
      const RepositoryException('offline', failure: RepositoryFailure.unreachable),
      AccountDeletion.deleted,
    ]),
    build: () => AccountDeletionBloc(deleteAccount: DeleteAccount(accounts: accounts)),
    act: (bloc) async {
      for (final password in ['pogrešna', 'tačna', 'tačna']) {
        bloc.add(AccountDeletionSubmitted(password: password));
        await bloc.stream.firstWhere((state) => state is! AccountDeletionInProgress);
      }
      bloc.add(const AccountDeletionSubmitted(password: 'tačna'));
    },
    expect: () => [
      const AccountDeletionInProgress(),
      const AccountDeletionRejected(),
      const AccountDeletionInProgress(),
      const AccountDeletionFailed(RepositoryException('offline', failure: RepositoryFailure.unreachable)),
      const AccountDeletionInProgress(),
      const AccountDeleted(),
    ],
    verify: (_) => expect(accounts.calls, 3),
  );

  blocTest<SessionBloc, SessionState>(
    'a deleted account ends the session with its own reason',
    build: () {
      final sessions = RememberedSession(guest);
      return SessionBloc(
        restoreSession: RestoreSession(sessions: sessions),
        logOut: LogOut(sessions: sessions),
        admits: AccessPolicy.canHoldReservation,
        expirations: sessions.expirations,
      );
    },
    act: (bloc) => bloc
      ..add(const SessionStarted(guest))
      ..add(const SessionAccountDeleted()),
    expect: () => [const SignedIn(guest), const SignedOut(reason: SignOutReason.accountDeleted)],
  );
}
