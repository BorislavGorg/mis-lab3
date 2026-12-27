import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

/// Омилени рецепти, зачувани на уредот.
class FavoritesService extends ChangeNotifier {
  static const _key = 'favorites';

  final List<Meal> _meals = [];

  List<Meal> get meals => List.unmodifiable(_meals);

  bool isFavorite(String mealId) => _meals.any((meal) => meal.id == mealId);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_key) ?? [];
    _meals
      ..clear()
      ..addAll(saved.map((json) => Meal.fromJson(jsonDecode(json))));
    notifyListeners();
  }

  Future<void> toggle(Meal meal) async {
    if (isFavorite(meal.id)) {
      _meals.removeWhere((m) => m.id == meal.id);
    } else {
      _meals.add(meal);
    }
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      _meals.map((m) => jsonEncode(m.toJson())).toList(),
    );
  }
}
