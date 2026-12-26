import 'package:material_ui/material_ui.dart';

import '../models/category.dart';
import '../services/meal_api_service.dart';
import '../widgets/async_content.dart';
import '../widgets/category_card.dart';
import '../widgets/search_field.dart';
import 'meals_screen.dart';
import 'recipe_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _api = MealApiService();
  String _query = '';

  void _openRandomRecipe() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeScreen(
          title: 'Random recipe',
          load: _api.fetchRandomRecipe,
        ),
      ),
    );
  }

  void _openCategory(Category category) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MealsScreen(category: category.name),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Random recipe of the day',
            onPressed: _openRandomRecipe,
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(
            hint: 'Search categories',
            onChanged: (value) => setState(() => _query = value),
          ),
          Expanded(
            child: AsyncContent<List<Category>>(
              load: _api.fetchCategories,
              builder: (context, categories) {
                final query = _query.trim().toLowerCase();
                final visible = categories
                    .where((c) => c.name.toLowerCase().contains(query))
                    .toList();

                if (visible.isEmpty) {
                  return const Center(child: Text('No categories found.'));
                }
                return ListView.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) => CategoryCard(
                    category: visible[index],
                    onTap: () => _openCategory(visible[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}