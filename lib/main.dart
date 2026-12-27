import 'package:material_ui/material_ui.dart';

import 'screens/categories_screen.dart';
import 'screens/meal_detail_screen.dart';
import 'services/favorites_service.dart';
import 'services/meal_service.dart';
import 'services/notification_service.dart';
import 'services/push_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final service = MealService();
  final favorites = FavoritesService();
  await favorites.load();

  final navigatorKey = GlobalKey<NavigatorState>();
  runApp(
    RecipesApp(
      service: service,
      favorites: favorites,
      navigatorKey: navigatorKey,
    ),
  );
  await WidgetsBinding.instance.endOfFrame;

  // Притисок на нотификација го отвора рандом рецептот на денот.
  // Останува само почетниот екран под него, бидејќи Android понекогаш
  // испорачува ист притисок двапати кога ја стартува апликацијата.
  void openRandomMeal() {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) =>
            MealDetailScreen(service: service, favorites: favorites),
      ),
      (route) => route.isFirst,
    );
  }

  final notifications = NotificationService();
  try {
    await notifications.init(onTap: openRandomMeal);
    await PushService(notifications).init(onTap: openRandomMeal);
  } catch (e) {
    debugPrint('Грешка при вклучување на нотификациите: $e');
  }
}

class RecipesApp extends StatelessWidget {
  final MealService service;
  final FavoritesService favorites;
  final GlobalKey<NavigatorState>? navigatorKey;

  const RecipesApp({
    super.key,
    required this.service,
    required this.favorites,
    this.navigatorKey,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Рецепти',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.deepOrange,
          foregroundColor: Colors.white,
        ),
      ),
      home: CategoriesScreen(service: service, favorites: favorites),
    );
  }
}
