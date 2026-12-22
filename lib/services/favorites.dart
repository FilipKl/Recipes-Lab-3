import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

class Favorites extends ChangeNotifier {
  final SharedPreferences _prefs;
  final Map<String, Meal> _items = {};

  Favorites(this._prefs) {
    for (final entry in _prefs.getStringList('favorites') ?? <String>[]) {
      try {
        final meal = Meal.fromJson(jsonDecode(entry));
        _items[meal.id] = meal;
      } on FormatException {
        continue;
      } on TypeError {
        continue;
      }
    }
  }

  int get count => _items.length;
  List<Meal> get meals => _items.values.toList().reversed.toList();
  bool contains(String id) => _items.containsKey(id);

  Future<void> _pending = Future.value();

  Future<void> toggle(Meal meal) {
    // Serialize taps so an older write cannot overwrite a newer selection.
    final change = _pending.then((_) async {
      final next = Map.of(_items);
      if (next.remove(meal.id) == null) next[meal.id] = meal;
      final saved = await _prefs.setStringList(
        'favorites',
        next.values.map((item) => jsonEncode(item.toJson())).toList(),
      );
      if (!saved) throw StateError('Could not save favorites');
      _items
        ..clear()
        ..addAll(next);
      notifyListeners();
    });
    _pending = change.catchError((Object _) {});
    return change;
  }
}
