import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/recipe.dart';
import '../widgets/async_content.dart';
import '../widgets/network_thumbnail.dart';

/// Shows a full recipe. Used for both a chosen meal and a random one.
class RecipeScreen extends StatelessWidget {
  final String title;
  final Future<Recipe> Function() load;

  const RecipeScreen({super.key, required this.title, required this.load});

  Future<void> _openYoutube(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      opened = false;
    }
    if (!opened) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open the link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: AsyncContent<Recipe>(
        load: load,
        builder: (context, recipe) {
          final youtube = recipe.youtubeUrl;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: NetworkThumbnail(url: recipe.thumbnail),
                ),
              ),
              const SizedBox(height: 16),
              Text(recipe.name, style: textTheme.headlineSmall),
              const SizedBox(height: 16),
              Text('Ingredients', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final ingredient in recipe.ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    ingredient.measure.isEmpty
                        ? '• ${ingredient.name}'
                        : '• ${ingredient.name}: ${ingredient.measure}',
                  ),
                ),
              const SizedBox(height: 16),
              Text('Instructions', style: textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(recipe.instructions),
              if (youtube != null) ...[
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _openYoutube(context, youtube),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Watch on YouTube'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}