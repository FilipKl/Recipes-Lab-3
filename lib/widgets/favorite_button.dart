import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/meal.dart';
import '../services/favorites.dart';

class FavoriteButton extends StatelessWidget {
  final Meal meal;
  const FavoriteButton(this.meal, {super.key});

  @override
  Widget build(BuildContext context) {
    final saved = context.select<Favorites, bool>((f) => f.contains(meal.id));
    return IconButton.filled(
      tooltip: saved ? 'Отстрани од омилени' : 'Додај во омилени',
      style: IconButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: saved
            ? const Color(0xffc44832)
            : const Color(0xff193f35),
      ),
      onPressed: () async {
        try {
          await context.read<Favorites>().toggle(meal);
        } catch (_) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Промената не се зачува. Обидете се повторно.'),
              ),
            );
          }
        }
      },
      icon: Icon(
        saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
      ),
    );
  }
}
