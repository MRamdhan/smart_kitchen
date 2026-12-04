import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/kitchen_task_repository.dart';
import '../../data/repositories/recipe_repository.dart';
import '../core/app_theme.dart';
import '../core/async_state_view.dart';
import '../recipes/recipe_detail_screen.dart';
import 'checklist_view_model.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  late final ChecklistViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ChecklistViewModel(
      context.read<KitchenTaskRepository>(),
      context.read<RecipeRepository>(),
    )..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _showAddTaskDialog() async {
    final controller = TextEditingController();
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Persiapan Dapur'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Contoh: Beli bawang putih 250 gr',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (title != null && title.trim().isNotEmpty) {
      _viewModel.addTask(title);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Checklist Dapur'),
          bottom: const TabBar(
            indicatorColor: AppTheme.primaryGreen,
            labelColor: AppTheme.primaryGreen,
            unselectedLabelColor: AppTheme.textMuted,
            tabs: [
              Tab(icon: Icon(Icons.checklist), text: 'Checklist'),
              Tab(icon: Icon(Icons.bookmark_outline), text: 'Favorit'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: _showAddTaskDialog,
          backgroundColor: AppTheme.primaryGreen,
          foregroundColor: Colors.white,
          child: const Icon(Icons.add),
        ),
        body: ListenableBuilder(
          listenable: _viewModel,
          builder: (context, _) {
            return AsyncStateView(
              isLoading: _viewModel.isLoading,
              error: _viewModel.error,
              onRetry: _viewModel.load,
              child: TabBarView(
                children: [
                  _buildChecklistTab(),
                  _buildFavoritesTab(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildChecklistTab() {
    final pending = _viewModel.pendingTasks;
    final completed = _viewModel.completedTasks;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      children: [
        Text(
          'Perlu Disiapkan (${pending.length})',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (pending.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Semua item checklist sudah selesai.'),
            ),
          )
        else
          ...pending.map(
            (task) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: CheckboxListTile(
                value: task.isDone,
                activeColor: AppTheme.primaryGreen,
                title: Text(task.title),
                subtitle: Text(task.category),
                onChanged: (_) => _viewModel.toggleTask(task.id),
              ),
            ),
          ),
        const SizedBox(height: 20),
        Text(
          'Selesai (${completed.length})',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        if (completed.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Belum ada item yang selesai.'),
            ),
          )
        else
          ...completed.map(
            (task) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              color: const Color(0xFFF1F5F9),
              child: CheckboxListTile(
                value: task.isDone,
                activeColor: AppTheme.primaryGreen,
                title: Text(
                  task.title,
                  style: const TextStyle(
                    decoration: TextDecoration.lineThrough,
                    color: AppTheme.textMuted,
                  ),
                ),
                subtitle: Text(task.category),
                onChanged: (_) => _viewModel.toggleTask(task.id),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFavoritesTab() {
    final favorites = _viewModel.favoriteRecipes;
    if (favorites.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bookmark_border,
                size: 56,
                color: AppTheme.textMuted,
              ),
              SizedBox(height: 12),
              Text(
                'Belum ada resep favorit',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 6),
              Text(
                'Buka detail resep lalu tekan ikon bookmark untuk menyimpannya di sini.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.textMuted),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final recipe = favorites[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(recipe.categoryIcon, color: AppTheme.primaryDark),
            ),
            title: Text(
              recipe.title,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${recipe.category} • ${recipe.cookingTimeMinutes} menit',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.bookmark, color: AppTheme.warmOrange),
              onPressed: () => _viewModel.toggleFavorite(recipe),
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RecipeDetailScreen(recipe: recipe),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
