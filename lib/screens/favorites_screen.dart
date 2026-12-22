import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/favorites.dart';
import '../services/meal_service.dart';
import '../widgets/common.dart';
import '../widgets/meal_grid.dart';

class FavoritesScreen extends StatelessWidget {
  final MealService service;
  const FavoritesScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final meals = context.watch<Favorites>().meals;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Омилени рецепти'),
        actions: [RandomButton(service)],
      ),
      body: SafeArea(
        child: meals.isNotEmpty
            ? MealGrid(meals: meals, service: service)
            : const Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        radius: 38,
                        backgroundColor: Color(0xffffe6d9),
                        child: Icon(
                          Icons.favorite_border_rounded,
                          size: 36,
                          color: Color(0xffb44428),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Сè уште немате омилени рецепти',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Допрете го срцето на рецепт за да го зачувате тука.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
