import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../screens/meal_detail_screen.dart';
import '../services/favorites_service.dart';
import '../services/meal_service.dart';
import 'meal_grid_item.dart';

/// Grid со јадења; клик на јадење го отвора деталниот рецепт.
class MealGrid extends StatelessWidget {
  final List<Meal> meals;
  final MealService service;
  final FavoritesService favorites;
  final EdgeInsets padding;

  const MealGrid({
    super.key,
    required this.meals,
    required this.service,
    required this.favorites,
    this.padding = const EdgeInsets.all(8),
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding,
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.8,
      ),
      itemCount: meals.length,
      itemBuilder: (context, i) {
        final meal = meals[i];
        return MealGridItem(
          meal: meal,
          favorites: favorites,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MealDetailScreen(
                  service: service,
                  favorites: favorites,
                  mealId: meal.id,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
