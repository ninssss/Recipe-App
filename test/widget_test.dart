import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_app/models/recipe.dart';

void main() {
  test('Recipe.fromJson skips empty ingredients and empty YouTube link', () {
    final recipe = Recipe.fromJson({
      'idMeal': '1',
      'strMeal': 'Test',
      'strIngredient1': 'Flour',
      'strMeasure1': '200g',
      'strIngredient2': '',
      'strMeasure2': ' ',
      'strIngredient3': null,
      'strYoutube': '',
    });

    expect(recipe.ingredients.length, 1);
    expect(recipe.ingredients.first.name, 'Flour');
    expect(recipe.youtubeUrl, isNull);
  });
}