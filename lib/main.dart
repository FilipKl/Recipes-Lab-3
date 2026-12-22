import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_screen.dart';
import 'screens/recipe_screen.dart';
import 'services/favorites.dart';
import 'services/meal_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final service = MealService(http.Client());
  final notifications = NotificationService();
  final navigator = GlobalKey<NavigatorState>();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => Favorites(prefs)),
        ChangeNotifierProvider.value(value: notifications),
      ],
      child: RecipeApp(service: service, navigatorKey: navigator),
    ),
  );

  WidgetsBinding.instance.addPostFrameCallback((_) async {
    try {
      await notifications.initialize(() {
        navigator.currentState?.push(
          MaterialPageRoute(
            builder: (_) => RecipeScreen(service: service, daily: true),
          ),
        );
      });
    } catch (error) {
      debugPrint('Could not start notifications: $error');
    }
  });
}

class RecipeApp extends StatelessWidget {
  final MealService service;
  final GlobalKey<NavigatorState>? navigatorKey;
  const RecipeApp({super.key, required this.service, this.navigatorKey});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xff193f35);
    const cream = Color(0xfffaf8f2);
    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Рецепти',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          primary: green,
          surface: cream,
          onSurface: green,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          scrolledUnderElevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            color: green,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      home: HomeScreen(service: service),
    );
  }
}
