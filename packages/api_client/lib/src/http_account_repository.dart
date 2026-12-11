import 'package:api_contract/api_contract.dart';
import 'package:use_cases/use_cases.dart';

import 'api_client.dart';

final class HttpAccountRepository implements AccountRepository {
  const HttpAccountRepository(this._api);

  final ApiClient _api;

  @override
  Future<AccountDeletion> deleteAccount({required String password}) async {
    final answer = await _api.post(ApiPaths.accountDeletion, body: AccountDeletionDto(password: password).toJson());
    if (answer case ApiRefused(problem: ProblemDto(code: ErrorCodes.invalidCredentials))) {
      return AccountDeletion.wrongPassword;
    }
    accepted<void>(answer, (_) {});
    await _api.tokens.clear();
    return AccountDeletion.deleted;
  }
}
