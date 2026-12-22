class Meal {
  final String id, name, image;

  Meal.fromJson(Map<String, dynamic> json)
    : id = json['idMeal'],
      name = json['strMeal'],
      image = json['strMealThumb'];

  Map<String, dynamic> toJson() => {
    'idMeal': id,
    'strMeal': name,
    'strMealThumb': image,
  };
}

class Recipe extends Meal {
  final String instructions, category, area;
  final Uri? youtube;
  final List<({String name, String measure})> ingredients = [];

  Recipe.fromJson(Map<String, dynamic> json)
    : instructions = (json['strInstructions'] ?? '')
          .toString()
          .replaceAll(RegExp(r'\r+\n?'), '\n')
          .trim(),
      category = json['strCategory'] ?? '',
      area = json['strArea'] ?? '',
      youtube = videoLink(json['strYoutube']),
      super.fromJson(json) {
    for (var i = 1; i <= 20; i++) {
      final String name = (json['strIngredient$i'] ?? '').trim();
      if (name.isNotEmpty) {
        ingredients.add((
          name: name,
          measure: (json['strMeasure$i'] ?? '').trim(),
        ));
      }
    }
  }

  static Uri? videoLink(String? value) {
    final uri = Uri.tryParse(value?.trim() ?? '');
    if (uri == null || !['https', 'http'].contains(uri.scheme)) return null;
    return [
          'youtube.com',
          'www.youtube.com',
          'm.youtube.com',
          'youtu.be',
        ].contains(uri.host)
        ? uri
        : null;
  }
}
