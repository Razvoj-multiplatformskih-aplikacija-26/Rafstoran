import 'package:meta/meta.dart';

import '../identifiers.dart';

enum MenuCategory { starters, mains, desserts, drinks }

@immutable
final class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.priceInDinars,
  });

  final MenuItemId id;
  final String name;
  final String description;
  final MenuCategory category;
  final int priceInDinars;

  @override
  bool operator ==(Object other) => other is MenuItem && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'MenuItem($name, ${category.name}, $priceInDinars RSD)';
}

List<(MenuCategory, List<MenuItem>)> menuByCategory(Iterable<MenuItem> items) => [
  for (final category in MenuCategory.values)
    if (items.where((item) => item.category == category).toList() case final inCategory when inCategory.isNotEmpty)
      (category, inCategory),
];
