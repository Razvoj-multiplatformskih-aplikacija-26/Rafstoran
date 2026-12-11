import 'package:api_client/api_client.dart';
import 'package:domain/domain.dart';

import 'sample_restaurant.dart';

const sampleData = bool.fromEnvironment('FAKE_DATA');
const serverAddress = String.fromEnvironment('SERVER_URL', defaultValue: 'http://localhost:8080');

final class Restaurant {
  const Restaurant({required this.openingHours, required this.menu});

  final OpeningHours openingHours;
  final List<MenuItem> menu;
}

Future<Restaurant> loadRestaurant() async {
  if (sampleData) return Restaurant(openingHours: sampleOpeningHours(), menu: sampleMenu);
  final api = ApiClient(baseUri: Uri.parse(serverAddress), appVersion: 'public_web/0.1.0');
  return Restaurant(
    openingHours: await HttpSlotRepository(api).openingHours(),
    menu: await HttpMenuCatalog(api).menu(),
  );
}
