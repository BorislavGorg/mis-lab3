import 'package:material_ui/material_ui.dart';

import '../services/favorites_service.dart';
import '../services/meal_service.dart';
import '../widgets/meal_grid.dart';
import '../widgets/message_view.dart';

class FavoritesScreen extends StatelessWidget {
  final MealService service;
  final FavoritesService favorites;

  const FavoritesScreen({
    super.key,
    required this.service,
    required this.favorites,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Омилени рецепти')),
      body: ListenableBuilder(
        listenable: favorites,
        builder: (context, _) {
          if (favorites.meals.isEmpty) {
            return const MessageView(
              icon: Icons.favorite_border,
              message: 'Сè уште немаш омилени рецепти',
            );
          }
          return MealGrid(
            meals: favorites.meals,
            service: service,
            favorites: favorites,
          );
        },
      ),
    );
  }
}
