import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../services/favorites.dart';
import '../services/meal_service.dart';
import 'categories_screen.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  final MealService service;
  const HomeScreen({super.key, required this.service});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;

  @override
  Widget build(BuildContext context) {
    final count = context.select<Favorites, int>((f) => f.count);
    return Scaffold(
      body: IndexedStack(
        index: index,
        children: [
          CategoriesScreen(service: widget.service),
          FavoritesScreen(service: widget.service),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xffe1eee4),
        selectedIndex: index,
        height: 70,
        onDestinationSelected: (value) {
          FocusScope.of(context).unfocus();
          setState(() => index = value);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Почетна',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: count,
              isLabelVisible: count > 0,
              backgroundColor: const Color(0xffc34a24),
              child: Icon(
                index == 1
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
              ),
            ),
            label: 'Омилени',
          ),
        ],
      ),
    );
  }
}
