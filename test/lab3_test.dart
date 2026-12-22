import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:recipes/main.dart';
import 'package:recipes/models/meal.dart';
import 'package:recipes/services/favorites.dart';
import 'package:recipes/services/meal_service.dart';
import 'package:recipes/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  const item = {
    'idMeal': '31',
    'strMeal': 'Apple pie',
    'strMealThumb': 'https://example.org/food.png',
    'strInstructions': 'Bake for 20 minutes.',
    'strCategory': 'Dessert',
  };
  late SharedPreferences prefs;
  late MealService service;
  late List<Uri> requests;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    requests = [];
    service = MealService(
      MockClient((request) async {
        requests.add(request.url);
        final isCategory = request.url.path.endsWith('/categories.php');
        final data = isCategory
            ? {
                'categories': [
                  {
                    'strCategory': 'Dessert',
                    'strCategoryThumb': 'https://example.org/cake.png',
                    'strCategoryDescription': 'Something sweet',
                  },
                ],
              }
            : {
                'meals': [item],
              };
        return http.Response(jsonEncode(data), 200);
      }),
    );
  });

  test(
    'favorites survive restart, keep newest first, and remove by ID',
    () async {
      final favorites = Favorites(prefs);
      final meal = Meal.fromJson(item);
      final second = Meal.fromJson({...item, 'idMeal': '32'});
      await Future.wait([favorites.toggle(meal), favorites.toggle(second)]);
      await prefs.reload();
      final restored = Favorites(prefs);
      expect(restored.meals.map((m) => m.id), ['32', '31']);
      await restored.toggle(Recipe.fromJson(item));
      expect(Favorites(prefs).meals.single.id, '32');
    },
  );

  test('two quick taps do not leave a duplicate or stale favorite', () async {
    final favorites = Favorites(prefs);
    final meal = Meal.fromJson(item);
    await Future.wait([favorites.toggle(meal), favorites.toggle(meal)]);
    expect(Favorites(prefs).meals, isEmpty);
  });

  test(
    'home and notification share one random choice, including on restart',
    () async {
      final results = await Future.wait([
        service.recipeOfTheDay(),
        service.recipeOfTheDay(),
      ]);
      expect(results.first.id, results.last.id);
      expect(requests.single.path, endsWith('/random.php'));
      final reopened = MealService(service.client);
      await reopened.recipeOfTheDay();
      expect(requests.last.path, endsWith('/lookup.php'));
      expect(requests.last.queryParameters['i'], '31');
      await reopened.recipe();
      expect(requests.last.path, endsWith('/random.php'));
    },
  );

  test('a new calendar day replaces the old recipe', () async {
    await prefs.setStringList('dailyRecipe', ['2000-01-01', '20']);
    await service.recipeOfTheDay();
    expect(requests.single.path, endsWith('/random.php'));
    expect(prefs.getStringList('dailyRecipe')!.last, '31');
  });

  test('failed daily requests can be retried', () async {
    var attempts = 0;
    final retryService = MealService(
      MockClient((request) async {
        if (++attempts == 1) return http.Response('', 503);
        return http.Response(
          jsonEncode({
            'meals': [item],
          }),
          200,
        );
      }),
    );
    await expectLater(
      retryService.recipeOfTheDay(),
      throwsA(isA<http.ClientException>()),
    );
    expect((await retryService.recipeOfTheDay()).id, '31');
  });

  test('next noon follows the local calendar over DST and New Year', () {
    tzdata.initializeTimeZones();
    final zone = tz.getLocation('Europe/Skopje');
    expect(
      NotificationService.nextNoon(tz.TZDateTime(zone, 2026, 3, 28, 13)),
      tz.TZDateTime(zone, 2026, 3, 29, 12),
    );
    expect(
      NotificationService.nextNoon(tz.TZDateTime(zone, 2026, 12, 31, 12)),
      tz.TZDateTime(zone, 2027, 1, 1, 12),
    );
    expect(
      NotificationService.nextNoon(tz.TZDateTime(zone, 2026, 1, 31, 11, 59)),
      tz.TZDateTime(zone, 2026, 1, 31, 12),
    );
  });

  testWidgets('favorite from home, view details, remove, then save from grid', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 840);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => Favorites(prefs)),
          ChangeNotifierProvider(create: (_) => NotificationService()),
        ],
        child: RecipeApp(service: service),
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Додај во омилени'));
    expect(Favorites(prefs).contains('31'), isTrue);
    await tap(find.text('Омилени'));
    await tap(find.text('Apple pie'));
    expect(find.text('Состојки'), findsOneWidget);
    await tap(find.byTooltip('Отстрани од омилени'));
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Сè уште немате омилени рецепти'), findsOneWidget);
    await tap(find.text('Почетна'));
    await tap(find.text('Dessert'));
    await tap(find.byTooltip('Додај во омилени'));
    await tap(find.byTooltip('Омилени рецепти'));
    expect(find.text('Apple pie'), findsOneWidget);
    expect(find.byTooltip('Отстрани од омилени'), findsOneWidget);
  });
}
