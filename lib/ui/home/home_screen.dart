import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/kitchen_task_repository.dart';
import '../../data/repositories/recipe_repository.dart';
import '../../data/repositories/scan_repository.dart';
import '../core/app_theme.dart';
import '../core/async_state_view.dart';
import '../recipes/recipe_detail_screen.dart';
import '../scan_flow/media_picker_dialog.dart';
import 'home_view_model.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;

  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HomeViewModel(
      context.read<RecipeRepository>(),
      context.read<KitchenTaskRepository>(),
    )..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scanRepository = context.read<ScanRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.restaurant_menu, color: AppTheme.primaryGreen),
            SizedBox(width: 8),
            Text('Dapur Pintar'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Pindai Bahan Makanan',
            icon: const Icon(Icons.camera_alt_outlined),
            onPressed: () => MediaPickerDialog.show(context, scanRepository),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return AsyncStateView(
            isLoading: _viewModel.isLoading,
            error: _viewModel.error,
            onRetry: _viewModel.load,
            child: RefreshIndicator(
              onRefresh: _viewModel.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                children: [
                  _buildGreeting(),
                  const SizedBox(height: 16),
                  _buildScanHeroBanner(context, scanRepository),
                  const SizedBox(height: 20),
                  _buildQuickShortcuts(context, scanRepository),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Menu Pilihan Hari Ini',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      TextButton(
                        onPressed: () => widget.onNavigateToTab?.call(1),
                        child: const Text('Lihat Semua'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_viewModel.todayRecipes.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text('Belum ada menu pilihan hari ini.'),
                      ),
                    )
                  else
                    ..._viewModel.todayRecipes.map(
                      (recipe) => Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryLight,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              recipe.categoryIcon,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                          title: Text(
                            recipe.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${recipe.category} • ${recipe.cookingTimeMinutes} menit • ${recipe.calories} kkal',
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
                      ),
                    ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Checklist Dapur Belum Selesai',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Chip(
                        label: Text('${_viewModel.pendingTasks.length} tersisa'),
                        backgroundColor: AppTheme.primaryLight,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_viewModel.pendingTasks.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: AppTheme.primaryGreen,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text('Semua persiapan dapur sudah selesai!'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._viewModel.pendingTasks.map(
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
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGreeting() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selamat datang di Dapur Pintar!',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppTheme.textMain,
          ),
        ),
        SizedBox(height: 4),
        Text(
          'Foto bahan di kulkas untuk rekomendasi resep AI atau kelola persiapan masak hari ini.',
          style: TextStyle(fontSize: 13.5, color: AppTheme.textMuted),
        ),
      ],
    );
  }

  Widget _buildScanHeroBanner(
    BuildContext context,
    ScanRepository scanRepository,
  ) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryGreen, AppTheme.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryGreen.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => MediaPickerDialog.show(context, scanRepository),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Deteksi Bahan AI',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Foto Bahan Makanan',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Ambil foto isi kulkas & dapatkan rekomendasi resep otomatis.',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.camera_alt_rounded,
                    color: AppTheme.primaryGreen,
                    size: 28,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickShortcuts(
    BuildContext context,
    ScanRepository scanRepository,
  ) {
    return Row(
      children: [
        Expanded(
          child: _ShortcutTile(
            icon: Icons.camera_enhance_rounded,
            label: 'Scan Foto',
            color: AppTheme.primaryGreen,
            onTap: () => MediaPickerDialog.show(context, scanRepository),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ShortcutTile(
            icon: Icons.menu_book_rounded,
            label: 'Katalog Resep',
            color: AppTheme.warmOrange,
            onTap: () => widget.onNavigateToTab?.call(1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ShortcutTile(
            icon: Icons.checklist_rounded,
            label: 'Checklist',
            color: Colors.blueAccent,
            onTap: () => widget.onNavigateToTab?.call(2),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _ShortcutTile(
            icon: Icons.lightbulb_rounded,
            label: 'Tips Dapur',
            color: AppTheme.accentCoral,
            onTap: () => widget.onNavigateToTab?.call(3),
          ),
        ),
      ],
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ShortcutTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
