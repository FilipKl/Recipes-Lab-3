import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:recipes/services/favorites.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:recipes/screens/meals_screen.dart';
import 'package:recipes/services/meal_service.dart';

void main() {
  testWidgets('typing a search updates the grid and clearing restores it', (
    tester,
  ) async {
    final service = MealService(
      MockClient((request) async {
        final query = request.url.queryParameters['s'];
        return http.Response(
          jsonEncode({
            'meals': [
              {
                'idMeal': '1',
                'strMeal': query == 'cake' ? 'Carrot cake' : 'Apple pie',
                'strCategory': 'Dessert',
                'strMealThumb': 'https://example.org/food.png',
              },
            ],
          }),
          200,
        );
      }),
    );
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => Favorites(prefs),
        child: MaterialApp(
          home: MealsScreen(service: service, category: 'Dessert'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Apple pie'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'cake');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Carrot cake'), findsOneWidget);
    expect(find.text('Apple pie'), findsNothing);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('Apple pie'), findsOneWidget);
  });
}
