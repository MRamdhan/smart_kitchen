import 'package:flutter/foundation.dart';
import '../../data/repositories/kitchen_task_repository.dart';
import '../../data/repositories/recipe_repository.dart';
import '../../domain/models/kitchen_task.dart';
import '../../domain/models/recipe.dart';

class HomeViewModel extends ChangeNotifier {
  final RecipeRepository _recipeRepository;
  final KitchenTaskRepository _taskRepository;

  bool isLoading = false;
  String? error;
  List<Recipe> todayRecipes = [];

  HomeViewModel(this._recipeRepository, this._taskRepository) {
    _taskRepository.addListener(_onTasksChanged);
  }

  List<KitchenTask> get pendingTasks => _taskRepository.pendingTasks;

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _recipeRepository.getTodayRecipes(),
        _taskRepository.getTasks(),
      ]);
      todayRecipes = results[0] as List<Recipe>;
    } catch (e) {
      error = 'Gagal memuat beranda: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void toggleTask(String id) {
    _taskRepository.toggleTask(id);
  }

  void _onTasksChanged() {
    notifyListeners();
  }

  @override
  void dispose() {
    _taskRepository.removeListener(_onTasksChanged);
    super.dispose();
  }
}
