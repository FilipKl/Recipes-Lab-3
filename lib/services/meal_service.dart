import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/category.dart';
import '../models/meal.dart';

class MealService {
  final http.Client client;
  MealService(this.client);

  Future<List<Map<String, dynamic>>> _get(
    String endpoint, [
    Map<String, String>? params,
  ]) async {
    final uri = Uri.https(
      'www.themealdb.com',
      '/api/json/v1/1/$endpoint.php',
      params,
    );
    final response = await client.get(uri).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', uri);
    }
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    final List rows =
        data[endpoint == 'categories' ? 'categories' : 'meals'] ?? [];
    return rows.cast<Map<String, dynamic>>();
  }

  Future<List<Category>> categories() async =>
      (await _get('categories')).map(Category.fromJson).toList();

  Future<List<Meal>> meals(String category, String query) async {
    final term = query.trim();
    final rows = term.isEmpty
        ? await _get('filter', {'c': category})
        : (await _get('search', {
            's': term,
          })).where((row) => row['strCategory'] == category);
    return rows.map(Meal.fromJson).toList();
  }

  // The home card and a notification can ask for today's recipe at the same time.
  String? _day;
  Future<Recipe>? _daily;

  Future<Recipe> recipeOfTheDay() {
    final today = DateTime.now().toIso8601String().split('T').first;
    if (_day != today) {
      _day = today;
      _daily = null;
    }
    return _daily ??= _loadDaily(today);
  }

  Future<Recipe> _loadDaily(String today) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getStringList('dailyRecipe');
      if (saved != null && saved.length == 2 && saved.first == today) {
        return await recipe(saved.last);
      }
      final item = await recipe();
      await prefs.setStringList('dailyRecipe', [today, item.id]);
      return item;
    } catch (_) {
      if (_day == today) _daily = null;
      rethrow;
    }
  }

  Future<Recipe> recipe([String? id]) async {
    final rows = id == null
        ? await _get('random')
        : await _get('lookup', {'i': id});
    return Recipe.fromJson(rows.first);
  }
}
