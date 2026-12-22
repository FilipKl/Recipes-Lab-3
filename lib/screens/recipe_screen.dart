import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../services/meal_service.dart';
import '../widgets/common.dart';
import '../widgets/favorite_button.dart';

class RecipeScreen extends StatefulWidget {
  final MealService service;
  final String? id;
  final bool daily;
  const RecipeScreen({
    super.key,
    required this.service,
    this.id,
    this.daily = false,
  });
  @override
  State<RecipeScreen> createState() => _RecipeScreenState();
}

class _RecipeScreenState extends State<RecipeScreen> {
  late var recipe = load();
  Future<Recipe> load() => widget.daily
      ? widget.service.recipeOfTheDay()
      : widget.service.recipe(widget.id);
  Future<void> openVideo(Uri link) async {
    try {
      if (await launchUrl(link)) return;
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: SelectableText('Отвори го линкот во прелистувач: $link'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const heading = TextStyle(fontSize: 21, fontWeight: FontWeight.bold);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.daily
              ? 'Рецепт на денот'
              : widget.id == null
              ? 'Случаен рецепт'
              : 'Рецепт',
        ),
      ),
      body: SafeArea(
        child: ResultView(
          recipe,
          () => setState(() {
            recipe = load();
          }),
          (item) => ListView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 32),
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: AspectRatio(
                      aspectRatio: 1.4,
                      child: FoodImage(item.image),
                    ),
                  ),
                  Positioned(top: 10, right: 10, child: FavoriteButton(item)),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                [
                  item.category,
                  item.area,
                ].where((s) => s.isNotEmpty).join('  •  ').toUpperCase(),
                style: const TextStyle(
                  letterSpacing: 1.4,
                  color: Color(0xffa43f20),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 28,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (item.youtube != null)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: FilledButton.icon(
                    onPressed: () => openVideo(item.youtube!),
                    icon: const Icon(Icons.play_circle_outline),
                    label: const Text('Гледај на YouTube'),
                  ),
                ),
              const SizedBox(height: 22),
              const Text('Состојки', style: heading),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  children: [
                    for (final ingredient in item.ingredients)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                ingredient.name,
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                ingredient.measure,
                                textAlign: TextAlign.end,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('Подготовка', style: heading),
              const SizedBox(height: 10),
              SelectableText(
                item.instructions,
                style: const TextStyle(fontSize: 16, height: 1.55),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
