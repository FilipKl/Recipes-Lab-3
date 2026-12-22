import 'package:material_ui/material_ui.dart';

import '../services/meal_service.dart';
import '../services/notification_service.dart';
import '../widgets/category_card.dart';
import '../widgets/common.dart';
import '../widgets/daily_card.dart';
import '../widgets/reminder_button.dart';

class CategoriesScreen extends StatefulWidget {
  final MealService service;
  const CategoriesScreen({super.key, required this.service});
  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late var categories = widget.service.categories();
  String query = '';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Рецепти'),
      actions: [
        if (NotificationService.supported) const ReminderButton(),
        RandomButton(widget.service),
      ],
    ),
    body: SafeArea(
      child: ResultView(
        categories,
        () => setState(() => categories = widget.service.categories()),
        (data) {
          final items = data
              .where((item) => item.name.toLowerCase().contains(query))
              .toList();
          return ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(bottom: 10),
            children: [
              Offstage(
                offstage: query.isNotEmpty,
                child: DailyCard(service: widget.service),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(18, 12, 18, 0),
                child: Text(
                  'Категории',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 21),
                ),
              ),
              SearchField('Пребарај категории', (text) {
                setState(() => query = text.trim().toLowerCase());
              }),
              if (items.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: Text('Нема пронајдени категории.')),
                ),
              for (var i = 0; i < items.length; i++)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: CategoryCard(
                    item: items[i],
                    index: i,
                    service: widget.service,
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}
