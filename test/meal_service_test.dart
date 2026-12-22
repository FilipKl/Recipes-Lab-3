import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipes/services/meal_service.dart';

void main() {
  const meal = {
    'idMeal': '42',
    'strMeal': 'Chicken soup',
    'strMealThumb': 'photo',
    'strCategory': 'Chicken',
    'strInstructions': 'Simmer',
    'strIngredient1': ' Water ',
    'strMeasure1': '1 l',
    'strIngredient2': '  ',
    'strIngredient20': 'Salt',
    'strYoutube': 'https://www.youtube.com/watch?v=abc',
  };

  late Uri request;
  MealService service(Object? rows, {String key = 'meals'}) => MealService(
    MockClient((req) async {
      request = req.url;
      return http.Response(jsonEncode({key: rows}), 200);
    }),
  );

  test('loads categories and short descriptions', () async {
    final items = await service([
      {
        'strCategory': 'Chicken',
        'strCategoryThumb': 'image',
        'strCategoryDescription': ' Poultry ',
      },
    ], key: 'categories').categories();
    expect(request.path.endsWith('/categories.php'), isTrue);
    expect(items.single.description, 'Poultry');
  });

  test('blank query fetches the entire selected category', () async {
    final result = await service([meal]).meals('Chicken', ' ');
    expect(request.path.endsWith('/filter.php'), isTrue);
    expect(request.queryParameters, {'c': 'Chicken'});
    expect(result.single.id, '42');
  });

  test('search encodes the query and excludes other categories', () async {
    final result = await service([
      meal,
      {...meal, 'strCategory': 'Beef'},
    ]).meals('Chicken', ' soup & rice ');
    expect(request.path.endsWith('/search.php'), isTrue);
    expect(request.queryParameters, {'s': 'soup & rice'});
    expect(result.single.name, 'Chicken soup');
  });

  test('null meals give an empty search result', () async {
    expect(await service(null).meals('Chicken', 'xyz'), isEmpty);
  });

  test(
    'lookup preserves quantities and handles gaps and missing measures',
    () async {
      final recipe = await service([meal]).recipe('42');
      expect(request.path.endsWith('/lookup.php'), isTrue);
      expect(request.queryParameters, {'i': '42'});
      expect(recipe.ingredients, [
        (name: 'Water', measure: '1 l'),
        (name: 'Salt', measure: ''),
      ]);
      expect(recipe.youtube.toString(), meal['strYoutube']);
    },
  );

  test('random recipe works without a video', () async {
    final recipe = await service([
      {...meal, 'strYoutube': ''},
    ]).recipe();
    expect(request.path.endsWith('/random.php'), isTrue);
    expect(recipe.youtube, isNull);
    expect(recipe.instructions, 'Simmer');
  });
}
