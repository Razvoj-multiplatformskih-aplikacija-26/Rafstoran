import 'ports/account_repository.dart';

final class DeleteAccount {
  const DeleteAccount({required this.accounts});

  final AccountRepository accounts;

  Future<AccountDeletion> call({required String password}) async =>
      password.isEmpty ? AccountDeletion.wrongPassword : accounts.deleteAccount(password: password);
}
