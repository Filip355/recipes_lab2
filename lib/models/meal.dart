
class Meal {
  final String id;
  final String name;
  final String image;
  final String? category;
  final String? instructions;
  final String? youtubeUrl;
  final List<String> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.image,
    this.category,
    this.instructions,
    this.youtubeUrl,
    this.ingredients = const [],
  });

  factory Meal.fromJson(Map<String, dynamic> json) {
    List<String> ingredients = [];

    for (int i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i'];
      final measure = json['strMeasure$i'];

      if (ingredient != null &&
          ingredient.toString().trim().isNotEmpty) {
        final ingredientName = ingredient.toString().trim();
        final measureText = measure?.toString().trim() ?? '';

        ingredients.add(
          measureText.isEmpty
              ? ingredientName
              : '$measureText $ingredientName',
        );
      }
    }

    return Meal(
      id: json['idMeal'] ?? '',
      name: json['strMeal'] ?? '',
      image: json['strMealThumb'] ?? '',
      category: json['strCategory'],
      instructions: json['strInstructions'],
      youtubeUrl: json['strYoutube'],
      ingredients: ingredients,
    );
  }
}
