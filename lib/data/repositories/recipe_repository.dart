import 'package:flutter/foundation.dart';
import '../../domain/models/recipe.dart';
import '../services/smart_kitchen_service.dart';

class RecipeRepository extends ChangeNotifier {
  final SmartKitchenService _service;
  List<Recipe>? _cachedRecipes;
  final Set<String> _favoriteIds = {};
  final Map<String, Recipe> _customFavoriteRecipes = {};

  RecipeRepository(this._service);

  Future<List<Recipe>> getRecipes({bool forceRefresh = false}) async {
    if (_cachedRecipes != null && !forceRefresh) {
      return _cachedRecipes!;
    }
    final raw = await _service.fetchRecipes();
    _cachedRecipes = raw.map(Recipe.fromJson).toList();
    return _cachedRecipes!;
  }

  Future<List<Recipe>> getTodayRecipes() async {
    final recipes = await getRecipes();
    return recipes.where((r) => r.isTodayRecommended).toList();
  }

  Future<List<Recipe>> getRecipesByCategory(String category) async {
    final recipes = await getRecipes();
    if (category == 'Semua') {
      return recipes;
    }
    return recipes.where((r) => r.category == category).toList();
  }

  bool isFavorite(String recipeId) => _favoriteIds.contains(recipeId);

  List<Recipe> get favoriteRecipes {
    final fromCatalog =
        (_cachedRecipes ?? []).where((r) => _favoriteIds.contains(r.id));
    final catalogIds = fromCatalog.map((r) => r.id).toSet();
    final extra = _customFavoriteRecipes.values
        .where((r) => _favoriteIds.contains(r.id) && !catalogIds.contains(r.id));
    return [...fromCatalog, ...extra];
  }

  bool toggleFavorite(Recipe recipe) {
    if (_favoriteIds.contains(recipe.id)) {
      _favoriteIds.remove(recipe.id);
      _customFavoriteRecipes.remove(recipe.id);
      notifyListeners();
      return false;
    } else {
      _favoriteIds.add(recipe.id);
      final inCatalog =
          (_cachedRecipes ?? []).any((r) => r.id == recipe.id);
      if (!inCatalog) {
        _customFavoriteRecipes[recipe.id] = recipe;
      }
      notifyListeners();
      return true;
    }
  }
}
