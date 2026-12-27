import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/favorites_service.dart';
import 'favorite_button.dart';
import 'meal_image.dart';

class MealGridItem extends StatelessWidget {
  final Meal meal;
  final FavoritesService favorites;
  final VoidCallback onTap;

  const MealGridItem({
    super.key,
    required this.meal,
    required this.favorites,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MealImage(url: meal.thumbnail),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: FavoriteButton(meal: meal, favorites: favorites),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(
                meal.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
