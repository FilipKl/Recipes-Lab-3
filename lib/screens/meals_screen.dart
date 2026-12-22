import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/meal_service.dart';
import '../widgets/common.dart';
import '../widgets/meal_grid.dart';
import 'favorites_screen.dart';

class MealsScreen extends StatefulWidget {
  final MealService service;
  final String category;
  const MealsScreen({super.key, required this.service, required this.category});
  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  String query = '';
  late var meals = widget.service.meals(widget.category, query);
  Timer? timer;
  void reload() => setState(() {
    meals = widget.service.meals(widget.category, query);
  });
  void search(String text) {
    timer?.cancel();
    query = text.trim();
    if (query.isEmpty) {
      reload();
    } else {
      timer = Timer(const Duration(milliseconds: 350), reload);
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.category),
      actions: [
        IconButton(
          tooltip: 'Омилени рецепти',
          icon: const Icon(Icons.favorite_border_rounded),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FavoritesScreen(service: widget.service),
            ),
          ),
        ),
        RandomButton(widget.service),
      ],
    ),
    body: SafeArea(
      child: Column(
        children: [
          SearchField('Пребарај јадења', search),
          Expanded(
            child: ResultView(meals, reload, (data) {
              if (data.isEmpty) {
                return const Center(child: Text('Нема пронајдени јадења.'));
              }
              return MealGrid(meals: data, service: widget.service);
            }),
          ),
        ],
      ),
    ),
  );
}
