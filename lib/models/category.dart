class Category {
  final String name, image, description;
  Category.fromJson(Map<String, dynamic> json)
    : name = json['strCategory'],
      image = json['strCategoryThumb'],
      description = json['strCategoryDescription'].toString().trim();
}
