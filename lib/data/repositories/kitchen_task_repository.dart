import 'package:flutter/foundation.dart';
import '../../domain/models/kitchen_task.dart';
import '../services/smart_kitchen_service.dart';

class KitchenTaskRepository extends ChangeNotifier {
  final SmartKitchenService _service;
  List<KitchenTask> _tasks = [];
  bool _isLoaded = false;

  KitchenTaskRepository(this._service);

  List<KitchenTask> get tasks => List.unmodifiable(_tasks);

  List<KitchenTask> get pendingTasks =>
      _tasks.where((task) => !task.isDone).toList();

  List<KitchenTask> get completedTasks =>
      _tasks.where((task) => task.isDone).toList();

  int get pendingCount => _tasks.where((task) => !task.isDone).length;

  Future<List<KitchenTask>> getTasks({bool forceRefresh = false}) async {
    if (_isLoaded && !forceRefresh) {
      return tasks;
    }
    final raw = await _service.fetchKitchenTasks();
    _tasks = raw.map(KitchenTask.fromJson).toList();
    _isLoaded = true;
    notifyListeners();
    return tasks;
  }

  void toggleTask(String id) {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) return;
    final current = _tasks[index];
    _tasks[index] = current.copyWith(isDone: !current.isDone);
    notifyListeners();
  }

  void addTask(String title, {String category = 'Persiapan'}) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    final newTask = KitchenTask(
      id: 'task_${DateTime.now().millisecondsSinceEpoch}',
      title: trimmed,
      category: category,
      isDone: false,
    );
    _tasks.insert(0, newTask);
    notifyListeners();
  }
}
