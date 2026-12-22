import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../screens/recipe_screen.dart';
import '../services/meal_service.dart';
import 'common.dart';
import 'favorite_button.dart';

class MealGrid extends StatelessWidget {
  final List<Meal> meals;
  final MealService service;

  const MealGrid({super.key, required this.meals, required this.service});

  @override
  Widget build(BuildContext context) => GridView.builder(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 250,
      mainAxisSpacing: 14,
      crossAxisSpacing: 14,
      mainAxisExtent: 188 + MediaQuery.textScalerOf(context).scale(16) * 2.5,
    ),
    itemCount: meals.length,
    itemBuilder: (_, i) {
      final meal = meals[i];
      return Material(
        key: ValueKey(meal.id),
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RecipeScreen(service: service, id: meal.id),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: FoodImage(meal.image)),
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      meal.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(top: 5, right: 5, child: FavoriteButton(meal)),
          ],
        ),
      );
    },
  );
}
