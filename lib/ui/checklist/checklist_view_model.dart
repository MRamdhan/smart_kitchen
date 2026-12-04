import 'package:flutter/foundation.dart';
import '../../data/repositories/kitchen_task_repository.dart';
import '../../data/repositories/recipe_repository.dart';
import '../../domain/models/kitchen_task.dart';
import '../../domain/models/recipe.dart';

class ChecklistViewModel extends ChangeNotifier {
  final KitchenTaskRepository _taskRepository;
  final RecipeRepository _recipeRepository;

  bool isLoading = false;
  String? error;

  ChecklistViewModel(this._taskRepository, this._recipeRepository) {
    _taskRepository.addListener(_onRepositoryChanged);
    _recipeRepository.addListener(_onRepositoryChanged);
  }

  List<KitchenTask> get pendingTasks => _taskRepository.pendingTasks;
  List<KitchenTask> get completedTasks => _taskRepository.completedTasks;
  List<Recipe> get favoriteRecipes => _recipeRepository.favoriteRecipes;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      await Future.wait([
        _taskRepository.getTasks(),
        _recipeRepository.getRecipes(),
      ]);
    } catch (e) {
      error = 'Gagal memuat checklist dapur: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void toggleTask(String id) {
    _taskRepository.toggleTask(id);
  }

  void addTask(String title, {String category = 'Persiapan'}) {
    _taskRepository.addTask(title, category: category);
  }

  void toggleFavorite(Recipe recipe) {
    _recipeRepository.toggleFavorite(recipe);
  }

  void _onRepositoryChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _taskRepository.removeListener(_onRepositoryChanged);
    _recipeRepository.removeListener(_onRepositoryChanged);
    super.dispose();
  }
}
