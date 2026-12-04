import 'package:flutter/foundation.dart';
import '../../data/repositories/recipe_repository.dart';
import '../../domain/models/recipe.dart';

class RecipesViewModel extends ChangeNotifier {
  final RecipeRepository _recipeRepository;

  static const List<String> categories = [
    'Semua',
    'Sarapan',
    'Makan Siang',
    'Makan Malam',
  ];

  bool isLoading = false;
  String? error;
  String selectedCategory = 'Semua';
  List<Recipe> _allRecipes = [];

  RecipesViewModel(this._recipeRepository);

  List<Recipe> get filteredRecipes {
    if (selectedCategory == 'Semua') {
      return _allRecipes;
    }
    return _allRecipes
        .where((recipe) => recipe.category == selectedCategory)
        .toList();
  }

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _allRecipes = await _recipeRepository.getRecipes();
    } catch (e) {
      error = 'Gagal memuat daftar resep: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(String category) {
    if (selectedCategory == category) return;
    selectedCategory = category;
    notifyListeners();
  }
}
