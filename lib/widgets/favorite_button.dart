import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';

/// Срце за додавање/отстранување на рецепт од омилените.
class FavoriteButton extends StatelessWidget {
  final Meal meal;
  final FavoritesService favorites;

  const FavoriteButton({
    super.key,
    required this.meal,
    required this.favorites,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final bool isFavorite = favorites.isFavorite(meal.id);
        return IconButton(
          style: IconButton.styleFrom(backgroundColor: Colors.white70),
          icon: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: Colors.red,
          ),
          tooltip: isFavorite ? 'Отстрани од омилени' : 'Додај во омилени',
          onPressed: () => favorites.toggle(meal),
        );
      },
    );
  }
}
