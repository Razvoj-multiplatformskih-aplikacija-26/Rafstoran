import 'package:api_contract/api_contract.dart';
import 'package:api_mapping/api_mapping.dart';
import 'package:domain/domain.dart';
import 'package:use_cases/use_cases.dart';

import 'api_client.dart';

final class HttpMenuCatalog implements MenuCatalog {
  const HttpMenuCatalog(this._api);

  final ApiClient _api;

  @override
  Future<List<MenuItem>> menu() async {
    final answer = await _api.get(ApiPaths.menu);
    return accepted(answer, (json) => [for (final item in objects(json)) MenuItemDto.fromJson(item).toDomain()]);
  }
}
