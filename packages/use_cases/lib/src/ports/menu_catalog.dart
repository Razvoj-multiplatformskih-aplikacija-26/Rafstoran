import 'package:domain/domain.dart';

abstract interface class MenuCatalog {
  Future<List<MenuItem>> menu();
}
