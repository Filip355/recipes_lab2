
class MealCategory {
  final String id;
  final String name;
  final String image;
  final String description;

  MealCategory({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
  });

  factory MealCategory.fromJson(Map<String, dynamic> json) {
    return MealCategory(
      id: json['idCategory'] ?? '',
      name: json['strCategory'] ?? '',
      image: json['strCategoryThumb'] ?? '',
      description: json['strCategoryDescription'] ?? '',
    );
  }
}
