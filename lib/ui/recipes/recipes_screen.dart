import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/recipe_repository.dart';
import '../core/app_theme.dart';
import '../core/async_state_view.dart';
import 'recipe_detail_screen.dart';
import 'recipes_view_model.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  late final RecipesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = RecipesViewModel(context.read<RecipeRepository>())..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Resep')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return AsyncStateView(
            isLoading: _viewModel.isLoading,
            error: _viewModel.error,
            onRetry: _viewModel.load,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SegmentedButton<String>(
                      segments: RecipesViewModel.categories
                          .map(
                            (category) => ButtonSegment<String>(
                              value: category,
                              label: Text(category),
                            ),
                          )
                          .toList(),
                      selected: {_viewModel.selectedCategory},
                      onSelectionChanged: (selection) {
                        if (selection.isNotEmpty) {
                          _viewModel.selectCategory(selection.first);
                        }
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _viewModel.filteredRecipes.length,
                    itemBuilder: (context, index) {
                      final recipe = _viewModel.filteredRecipes[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primaryLight,
                            child: const Icon(
                              Icons.restaurant,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                          title: Text(
                            recipe.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${recipe.category} • ${recipe.cookingTimeMinutes} menit • ${recipe.difficulty}\n${recipe.description}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    RecipeDetailScreen(recipe: recipe),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
