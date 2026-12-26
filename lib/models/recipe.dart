class Ingredient {
  final String name;
  final String measure;

  const Ingredient({
    required this.name,
    required this.measure,
  });
}

class Recipe {
  final String id;
  final String name;
  final String thumbnail;
  final String instructions;
  final List<Ingredient> ingredients;
  final String? youtubeUrl;

  const Recipe({
    required this.id,
    required this.name,
    required this.thumbnail,
    required this.instructions,
    required this.ingredients,
    this.youtubeUrl,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for(var i = 1; i <= 20; i++) {
      final name = (json['strIngredient$i'] as String? ?? '').trim();
      if (name.isEmpty) continue;
      final measure = (json['strMeasure$i'] as String? ?? '').trim();
      ingredients.add(Ingredient(name: name, measure: measure));
    }
     final youtube = (json['strYoutube'] as String? ?? '').trim();

     return Recipe(
      id: json['idMeal'] as String,
      name: json['strMeal'] as String,
      thumbnail: json['strMealThumb'] as String? ?? '',
      instructions: (json['strInstructions'] as String? ?? '').trim(),
      ingredients: ingredients,
      youtubeUrl: youtube.isEmpty ? null : youtube,
     );
  }
}