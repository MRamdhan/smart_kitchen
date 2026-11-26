import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kitchen/providers/app_state.dart';

void main() {
  test('AppState and recipe matching algorithm test', () {
    final appState = AppState();

    // Verify initial recipes loaded
    expect(appState.allRecipes.isNotEmpty, true);

    // Add ingredients
    appState.addIngredient('Telur');
    appState.addIngredient('Tomat');
    appState.addIngredient('Bawang Merah');

    expect(appState.userIngredients.length, 3);

    // Get recommendations
    final recommendations = appState.matchedRecipeRecommendations;
    expect(recommendations.isNotEmpty, true);

    // The highest matched recipe should be Omelet or Telur Balado
    final topRecipe = recommendations.first;
    expect(topRecipe.value > 50.0, true);
    expect(topRecipe.key.title.contains('Telur') || topRecipe.key.title.contains('Omelet'), true);
  });

  test('Egg ingredient recommendation matching test', () {
    final appState = AppState();
    appState.addIngredient('Telur');

    final matches = appState.matchedRecipeRecommendations;
    expect(matches.isNotEmpty, true);

    // Recipes containing egg must have > 0 match
    final eggRecipes = matches.where((e) => e.key.requiredIngredients.contains('Telur')).toList();
    expect(eggRecipes.length >= 3, true);
    for (final r in eggRecipes) {
      expect(r.value > 0, true);
    }
  });
}
