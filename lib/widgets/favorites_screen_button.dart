import 'package:material_ui/material_ui.dart';

import '../screens/favorites_screen.dart';
import '../services/favorites_service.dart';
import '../services/meal_service.dart';

/// Копче во AppBar за екранот со омилени рецепти.
class FavoritesScreenButton extends StatelessWidget {
  final MealService service;
  final FavoritesService favorites;

  const FavoritesScreenButton({
    super.key,
    required this.service,
    required this.favorites,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.favorite),
      tooltip: 'Омилени рецепти',
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                FavoritesScreen(service: service, favorites: favorites),
          ),
        );
      },
    );
  }
}
