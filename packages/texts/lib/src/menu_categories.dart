import 'package:domain/domain.dart';

extension MenuCategoryLabel on MenuCategory {
  String get label => switch (this) {
    MenuCategory.starters => 'Predjela',
    MenuCategory.mains => 'Glavna jela',
    MenuCategory.desserts => 'Dezerti',
    MenuCategory.drinks => 'Pića',
  };
}
