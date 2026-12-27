import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lab3/main.dart';
import 'package:lab3/services/favorites_service.dart';
import 'package:lab3/services/meal_service.dart';
import 'package:lab3/services/notification_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

Map<String, dynamic> _meal(String id, String name, String category) => {
  'idMeal': id,
  'strMeal': name,
  'strMealThumb': 'https://example.com/$id.jpg',
  'strCategory': category,
  'strArea': null,
  'strInstructions': 'Cook $name',
  'strYoutube': id == '1' ? 'https://www.youtube.com/watch?v=x' : '',
  'strIngredient1': 'Salt',
  'strMeasure1': '1 tsp',
  'strIngredient2': '',
  'strMeasure2': ' ',
  'strIngredient3': null,
};

final _pie = _meal('1', 'Fish pie', 'Seafood');
final _soup = _meal('2', 'Fish soup', 'Seafood');
final _rice = _meal('3', 'Rice', 'Seafood');
final _beef = _meal('4', 'Fishy beef', 'Beef');

MealService _service({bool Function()? fail}) {
  return MealService(
    client: MockClient((request) async {
      if (fail != null && fail()) return http.Response('', 500);
      final params = request.url.queryParameters;
      final Object body = switch (request.url.pathSegments.last) {
        'categories.php' => {
          'categories': [
            for (final name in ['Beef', 'Seafood'])
              {
                'idCategory': name,
                'strCategory': name,
                'strCategoryThumb': 'https://example.com/$name.png',
                'strCategoryDescription': 'About $name',
              },
          ],
        },
        'filter.php' => {
          'meals': [_pie, _soup, _rice],
        },
        // Fish soup намерно недостасува, како кога API-то ќе го скрати одговорот.
        'search.php' => {
          'meals': params['s'] == 'fish' ? [_pie, _beef] : null,
        },
        'lookup.php' => {
          'meals': params['i'] == '1' ? [_pie] : null,
        },
        'random.php' => {
          'meals': [_beef],
        },
        _ => throw StateError('Unexpected ${request.url}'),
      };
      return http.Response(jsonEncode(body), 200);
    }),
  );
}

Future<void> _start(WidgetTester tester, [MealService? service]) async {
  final favorites = FavoritesService();
  await favorites.load();
  await tester.pumpWidget(
    RecipesApp(
      key: UniqueKey(),
      service: service ?? _service(),
      favorites: favorites,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('Празните состојки се прескокнуваат', () async {
    final meal = await _service().getMealById('1');
    expect(meal.ingredients.single.name, 'Salt');
    expect(meal.ingredients.single.measure, '1 tsp');
  });

  test('Непостоечки рецепт фрла исклучок', () {
    expect(_service().getMealById('999'), throwsException);
  });

  testWidgets('Пребарување на категории', (tester) async {
    await _start(tester);
    expect(find.text('Beef'), findsOneWidget);
    expect(find.text('About Seafood'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'SEA');
    await tester.pumpAndSettle();
    expect(find.text('Beef'), findsNothing);
    expect(find.text('Seafood'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text('Нема пронајдени категории'), findsOneWidget);
  });

  testWidgets('Категорија, пребарување на јадења и рецепт', (tester) async {
    await _start(tester);
    await tester.tap(find.text('Seafood'));
    await tester.pumpAndSettle();
    expect(find.text('Rice'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'fish');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Fish pie'), findsOneWidget);
    expect(find.text('Fish soup'), findsOneWidget);
    expect(find.text('Rice'), findsNothing);
    expect(find.text('Fishy beef'), findsNothing);

    await tester.tap(find.text('Fish pie'));
    await tester.pumpAndSettle();
    expect(find.text('Cook Fish pie'), findsOneWidget);
    expect(find.text('Salt'), findsOneWidget);
    expect(find.text('Гледај на YouTube'), findsOneWidget);
  });

  testWidgets('Рандом рецепт без YouTube линк', (tester) async {
    await _start(tester);
    await tester.tap(find.byTooltip('Рандом рецепт'));
    await tester.pumpAndSettle();
    expect(find.text('Рецепт на денот'), findsOneWidget);
    expect(find.text('Fishy beef'), findsOneWidget);
    expect(find.text('Гледај на YouTube'), findsNothing);
  });

  testWidgets('Повторен обид по грешка', (tester) async {
    bool failing = true;
    await _start(tester, _service(fail: () => failing));
    expect(find.text('Грешка при вчитување на податоците'), findsOneWidget);

    failing = false;
    await tester.tap(find.text('Обиди се повторно'));
    await tester.pumpAndSettle();
    expect(find.text('Seafood'), findsOneWidget);
  });

  testWidgets('Омилен рецепт се додава, зачувува и отстранува', (tester) async {
    await _start(tester);
    await tester.tap(find.byTooltip('Омилени рецепти'));
    await tester.pumpAndSettle();
    expect(find.text('Сè уште немаш омилени рецепти'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Seafood'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Додај во омилени').first);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Отстрани од омилени'), findsOneWidget);

    // Ново стартување на апликацијата ги вчитува зачуваните омилени.
    await _start(tester);
    await tester.tap(find.byTooltip('Омилени рецепти'));
    await tester.pumpAndSettle();
    expect(find.text('Fish pie'), findsOneWidget);

    // Отстранување од деталниот приказ се гледа и во листата.
    await tester.tap(find.text('Fish pie'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Отстрани од омилени'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Сè уште немаш омилени рецепти'), findsOneWidget);
  });

  test('Потсетникот е денес, или утре ако времето поминало', () {
    tz_data.initializeTimeZones();
    final skopje = tz.getLocation('Europe/Skopje');
    tz.TZDateTime at(int month, int day, int hour) =>
        tz.TZDateTime(skopje, 2026, month, day, hour);
    expect(NotificationService.nextReminder(at(12, 24, 9)), at(12, 24, 12));
    expect(NotificationService.nextReminder(at(12, 24, 12)), at(12, 25, 12));
    // Преку промена на месец и на летно сметање на времето.
    expect(NotificationService.nextReminder(at(11, 30, 15)), at(12, 1, 12));
    expect(NotificationService.nextReminder(at(3, 28, 15)), at(3, 29, 12));
  });
}
