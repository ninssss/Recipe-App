import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/category.dart';
import '../models/meal.dart';
import '../models/recipe.dart';

class MealApiService {
  static const _host = 'www.themealdb.com';
  static const _basePath = '/api/json/v1/1';

  Future<List<Category>> fetchCategories() async {
    final data = await _get('categories.php');
    return _list(data, 'categories').map(Category.fromJson).toList();
  }

  Future<List<Meal>> fetchMealsByCategory(String category) async {
    final data = await _get('filter.php', {'c': category});
    return _list(data, 'meals').map(Meal.fromJson).toList();
  }

  Future<List<Meal>> searchMeals(String query, String category) async {
    final data = await _get('search.php', {'s': query});
    return _list(data, 'meals')
      .map(Meal.fromJson)
      .where((meal) => meal.category == category)
      .toList();
  }

  Future<Recipe> fetchRecipe(String id) async {
    final data = await _get('lookup.php', {'i': id});
    return _firstRecipe(data);
  }

  Future<Recipe> fetchRandomRecipe() async {
    final data = await _get('random.php');
    return _firstRecipe(data);
  }

  Future<Map<String, dynamic>> _get(
    String endpoint, [
      Map<String, String>? query,
    ]) async {
      final uri = Uri.https(_host, '$_basePath/$endpoint', query);
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw Exception('Request failed (${response.statusCode})');
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
  }

  List<Map<String, dynamic>> _list(Map<String, dynamic> data, String key) {
    final items = data[key] as List<dynamic>? ?? [];
    return items.cast<Map<String, dynamic>>();
  }

  Recipe _firstRecipe(Map<String, dynamic> data) {
    final meals = _list(data, 'meals');
    if (meals.isEmpty) throw Exception('Recipe not found');
    return Recipe.fromJson(meals.first);
  }
}