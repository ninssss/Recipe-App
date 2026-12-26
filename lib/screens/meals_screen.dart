import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../widgets/async_content.dart';
import '../widgets/meal_card.dart';
import '../widgets/search_field.dart';
import 'recipe_screen.dart';

class MealsScreen extends StatefulWidget {
  final String category;

  const MealsScreen({super.key, required this.category});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final _api = MealApiService();
  Timer? _debounce;
  String _query = '';

  /// Results from search.php for the current query, null until they arrive.
  List<Meal>? _searchResults;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    final query = value.trim();
    setState(() {
      _query = query;
      _searchResults = null;
    });
    if (query.isEmpty) return;

    // Wait for a pause in typing before calling the API.
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final results = await _api.searchMeals(query, widget.category);
        // Ignore responses for a query the user has already changed.
        if (!mounted || query != _query) return;
        setState(() => _searchResults = results);
      } catch (_) {
        if (!mounted || query != _query) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Online search failed.')),
        );
      }
    });
  }

  /// Local matches appear immediately; API matches are added when they arrive.
  /// The free API key can limit results, so neither source is used alone.
  List<Meal> _visibleMeals(List<Meal> all) {
    if (_query.isEmpty) return all;

    final query = _query.toLowerCase();
    final byId = <String, Meal>{
      for (final meal in all)
        if (meal.name.toLowerCase().contains(query)) meal.id: meal,
      for (final meal in _searchResults ?? <Meal>[]) meal.id: meal,
    };
    return byId.values.toList();
  }

  void _openRecipe(Meal meal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeScreen(
          title: meal.name,
          load: () => _api.fetchRecipe(meal.id),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: Column(
        children: [
          SearchField(hint: 'Search meals', onChanged: _onSearchChanged),
          Expanded(
            child: AsyncContent<List<Meal>>(
              load: () => _api.fetchMealsByCategory(widget.category),
              builder: (context, meals) {
                final visible = _visibleMeals(meals);

                if (visible.isEmpty) {
                  return const Center(child: Text('No meals found.'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    childAspectRatio: 0.8,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: visible.length,
                  itemBuilder: (context, index) => MealCard(
                    meal: visible[index],
                    onTap: () => _openRecipe(visible[index]),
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