import 'package:material_ui/material_ui.dart';

import '../screens/meal_detail_screen.dart';
import '../services/favorites_service.dart';
import '../services/meal_service.dart';

/// Копче во AppBar за рандом рецепт на денот.
class RandomMealButton extends StatelessWidget {
  final MealService service;
  final FavoritesService favorites;

  const RandomMealButton({
    super.key,
    required this.service,
    required this.favorites,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.shuffle),
      tooltip: 'Рандом рецепт',
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                MealDetailScreen(service: service, favorites: favorites),
          ),
        );
      },
    );
  }
}
