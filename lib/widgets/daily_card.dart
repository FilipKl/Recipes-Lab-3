import 'package:material_ui/material_ui.dart';

import '../screens/recipe_screen.dart';
import '../services/meal_service.dart';
import 'common.dart';
import 'favorite_button.dart';

class DailyCard extends StatefulWidget {
  final MealService service;
  const DailyCard({super.key, required this.service});

  @override
  State<DailyCard> createState() => _DailyCardState();
}

class _DailyCardState extends State<DailyCard> {
  late var recipe = widget.service.recipeOfTheDay();
  late final AppLifecycleListener listener;

  @override
  void initState() {
    super.initState();
    listener = AppLifecycleListener(onResume: reload);
  }

  void reload() => setState(() => recipe = widget.service.recipeOfTheDay());

  @override
  void dispose() {
    listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: SizedBox(
      height: 157 + MediaQuery.textScalerOf(context).scale(24) * 2,
      child: ResultView(
        recipe,
        reload,
        (meal) => Material(
          borderRadius: BorderRadius.circular(22),
          color: const Color(0xff193f35),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              FoodImage(meal.image),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0x24000000),
                      Color(0x12000000),
                      Color(0xe00b211a),
                    ],
                    stops: [0, 0.3, 1],
                  ),
                ),
              ),
              Positioned(
                left: 16,
                top: 16,
                right: 64,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xfff9e5bb),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.wb_sunny_outlined,
                          size: 16,
                          color: Color(0xff6a391e),
                        ),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Рецепт на денот',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              color: Color(0xff56311d),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 18,
                left: 18,
                right: 16,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        meal.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 24,
                          height: 1.14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          RecipeScreen(service: widget.service, daily: true),
                    ),
                  ),
                ),
              ),
              Positioned(top: 8, right: 8, child: FavoriteButton(meal)),
            ],
          ),
        ),
      ),
    ),
  );
}
