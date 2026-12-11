import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  MenuItem item(String id, MenuCategory category) =>
      MenuItem(id: MenuItemId(id), name: id, description: '', category: category, priceInDinars: 100);

  test('the menu is shown by category in a fixed order, keeping the order within a category', () {
    final grouped = menuByCategory([
      item('kafa', MenuCategory.drinks),
      item('supa', MenuCategory.starters),
      item('krempita', MenuCategory.desserts),
      item('proja', MenuCategory.starters),
    ]);

    expect(
      [for (final (category, _) in grouped) category],
      [MenuCategory.starters, MenuCategory.desserts, MenuCategory.drinks],
    );
    expect([for (final dish in grouped.first.$2) dish.id.value], ['supa', 'proja']);
  });
}
