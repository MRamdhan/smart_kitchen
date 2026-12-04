import 'package:flutter/material.dart';

class RecipeStep {
  final int stepNumber;
  final String title;
  final String instruction;

  const RecipeStep({
    required this.stepNumber,
    required this.title,
    required this.instruction,
  });

  factory RecipeStep.fromJson(Map<String, dynamic> json) {
    return RecipeStep(
      stepNumber: (json['stepNumber'] as num?)?.toInt() ?? 1,
      title: json['title'] as String? ?? '',
      instruction: json['instruction'] as String? ?? '',
    );
  }
}

class Recipe {
  final String id;
  final String title;
  final String description;
  final String category;
  final int cookingTimeMinutes;
  final int calories;
  final String difficulty;
  final String imageUrl;
  final IconData categoryIcon;
  final List<String> requiredIngredients;
  final List<RecipeStep> steps;
  final bool isTodayRecommended;

  const Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.cookingTimeMinutes,
    required this.calories,
    required this.difficulty,
    this.imageUrl = '',
    this.categoryIcon = Icons.restaurant,
    required this.requiredIngredients,
    required this.steps,
    this.isTodayRecommended = false,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final rawIngredients = json['requiredIngredients'] as List<dynamic>? ?? [];
    final rawSteps = json['steps'] as List<dynamic>? ?? [];
    final category = json['category'] as String? ?? 'Lainnya';
    return Recipe(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: category,
      cookingTimeMinutes: (json['cookingTimeMinutes'] as num?)?.toInt() ?? 15,
      calories: (json['calories'] as num?)?.toInt() ?? 250,
      difficulty: json['difficulty'] as String? ?? 'Mudah',
      imageUrl: json['imageUrl'] as String? ?? '',
      categoryIcon: _iconForCategory(category),
      requiredIngredients: rawIngredients.map((e) => e.toString()).toList(),
      steps: rawSteps
          .map((e) => RecipeStep.fromJson(e as Map<String, dynamic>))
          .toList(),
      isTodayRecommended: json['isTodayRecommended'] as bool? ?? false,
    );
  }

  static IconData _iconForCategory(String category) {
    switch (category) {
      case 'Sarapan':
        return Icons.breakfast_dining;
      case 'Makan Siang':
        return Icons.lunch_dining;
      case 'Makan Malam':
        return Icons.dinner_dining;
      default:
        return Icons.restaurant;
    }
  }

  static String _normalizeIngredient(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static bool isIngredientAvailable(
    String requiredIngredient,
    Iterable<String> userIngredients,
  ) {
    final required = _normalizeIngredient(requiredIngredient);
    if (required.isEmpty) return false;
    final requiredWords = required.split(' ');

    for (final item in userIngredients) {
      final owned = _normalizeIngredient(item);
      if (owned.isEmpty) continue;
      if (required == owned) return true;

      final ownedWords = owned.split(' ');
      if (ownedWords.every(requiredWords.contains) ||
          requiredWords.every(ownedWords.contains)) {
        return true;
      }
    }
    return false;
  }

  double matchPercentage(List<String> userIngredients) {
    if (requiredIngredients.isEmpty) return 0;
    int matchCount = 0;
    for (final req in requiredIngredients) {
      if (isIngredientAvailable(req, userIngredients)) {
        matchCount++;
      }
    }
    return (matchCount / requiredIngredients.length) * 100;
  }

  List<String> getMissingIngredients(List<String> userIngredients) {
    return requiredIngredients
        .where((req) => !isIngredientAvailable(req, userIngredients))
        .toList();
  }
}
