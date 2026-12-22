import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../screens/meals_screen.dart';
import '../services/meal_service.dart';
import 'common.dart';

class CategoryCard extends StatelessWidget {
  final Category item;
  final int index;
  final MealService service;
  const CategoryCard({
    super.key,
    required this.item,
    required this.index,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MealsScreen(service: service, category: item.name),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 104,
                height: 102,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const [
                    Color(0xfffae8dc),
                    Color(0xfff8edcd),
                    Color(0xfff6e3e7),
                    Color(0xffe2ecdf),
                  ][index % 4],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: FoodImage(item.image, fit: BoxFit.contain),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right, size: 20),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xff59635e),
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
