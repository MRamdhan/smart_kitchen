import 'package:flutter/material.dart';

class Ingredient {
  final String id;
  final String name;
  final String category;
  final IconData icon;

  const Ingredient({
    required this.id,
    required this.name,
    required this.category,
    this.icon = Icons.eco,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Ingredient &&
          runtimeType == other.runtimeType &&
          name.toLowerCase() == other.name.toLowerCase();

  @override
  int get hashCode => name.toLowerCase().hashCode;
}

class RecipeStep {
  final int stepNumber;
  final String title;
  final String instruction;
  bool isCompleted;

  RecipeStep({
    required this.stepNumber,
    required this.title,
    required this.instruction,
    this.isCompleted = false,
  });

  RecipeStep copyWith({bool? isCompleted}) {
    return RecipeStep(
      stepNumber: stepNumber,
      title: title,
      instruction: instruction,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

enum CookingStatus {
  notStarted,
  inProgress,
  completed,
}

class Recipe {
  final String id;
  final String title;
  final String description;
  final String category;
  final int cookingTimeMinutes;
  final int calories;
  final String difficulty; // Mudah, Sedang, Sulit
  final String imageUrl;
  final IconData categoryIcon;
  final List<String> requiredIngredients; // Daftar nama bahan
  final List<RecipeStep> steps;
  bool isFavorite;
  CookingStatus cookingStatus;

  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.cookingTimeMinutes,
    required this.calories,
    required this.difficulty,
    required this.imageUrl,
    required this.categoryIcon,
    required this.requiredIngredients,
    required this.steps,
    this.isFavorite = false,
    this.cookingStatus = CookingStatus.notStarted,
  });

  static String _normalizeIngredient(String value) {
    return value
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Mencocokkan bahan resep dengan bahan pengguna secara toleran.
  /// Contoh: "Bayam" cocok dengan "Bayam Segar", "Ayam" cocok dengan
  /// "Daging Ayam". Ini penting untuk hasil rekomendasi dari AI yang
  /// kadang menambahkan kata keterangan pada nama bahan.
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

      // Cocokkan per kata, bukan per potongan huruf. Dengan begitu
      // "Bayam" tidak dianggap sama dengan "Ayam".
      final ownedWords = owned.split(' ');
      if (ownedWords.every(requiredWords.contains) ||
          requiredWords.every(ownedWords.contains)) {
        return true;
      }
    }

    return false;
  }

  // Menghitung berapa persentase bahan yang dimiliki
  double matchPercentage(List<String> userIngredients) {
    if (requiredIngredients.isEmpty) return 0.0;
    int matchedCount = 0;
    for (final ing in requiredIngredients) {
      if (isIngredientAvailable(ing, userIngredients)) {
        matchedCount++;
      }
    }
    return (matchedCount / requiredIngredients.length) * 100.0;
  }

  // Mengembalikan bahan yang belum dimiliki pengguna
  List<String> getMissingIngredients(List<String> userIngredients) {
    return requiredIngredients
        .where((ing) => !isIngredientAvailable(ing, userIngredients))
        .toList();
  }
}
