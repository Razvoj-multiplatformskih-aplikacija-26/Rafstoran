enum AccountDeletion { deleted, wrongPassword }

abstract interface class AccountRepository {
  Future<AccountDeletion> deleteAccount({required String password});
}
