import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/kitchen_task_repository.dart';
import '../../data/repositories/recipe_repository.dart';
import '../../data/repositories/scan_repository.dart';
import '../../domain/models/recipe.dart';
import '../core/app_theme.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  void _onToggleFavorite() {
    final recipeRepo = context.read<RecipeRepository>();
    final isFav = recipeRepo.toggleFavorite(widget.recipe);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFav
              ? 'Resep "${widget.recipe.title}" disimpan ke Favorit!'
              : 'Resep "${widget.recipe.title}" dihapus dari Favorit.',
        ),
        backgroundColor: isFav ? AppTheme.primaryDark : null,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _onAddToChecklist() {
    final taskRepo = context.read<KitchenTaskRepository>();
    final scanRepo = context.read<ScanRepository>();
    final missing = widget.recipe.getMissingIngredients(scanRepo.userIngredients);
    final itemsToAdd = missing.isNotEmpty
        ? missing
        : widget.recipe.requiredIngredients;

    for (final item in itemsToAdd) {
      taskRepo.addTask(
        'Siapkan $item (${widget.recipe.title})',
        category: 'Masak: ${widget.recipe.category}',
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${itemsToAdd.length} bahan ditambahkan ke Checklist Dapur!',
        ),
        backgroundColor: AppTheme.primaryDark,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final userIngs = context.read<ScanRepository>().userIngredients;
    final recipeRepo = context.read<RecipeRepository>();

    return ListenableBuilder(
      listenable: recipeRepo,
      builder: (context, _) {
        final isFav = recipeRepo.isFavorite(recipe.id);
        return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppTheme.primaryGreen,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                recipe.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF047857), Color(0xFF10B981)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Icon(
                    recipe.categoryIcon,
                    size: 90,
                    color: Colors.white.withValues(alpha: 0.35),
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  isFav ? Icons.bookmark : Icons.bookmark_border,
                  color: isFav ? AppTheme.warmOrange : Colors.white,
                  size: 28,
                ),
                tooltip: 'Simpan ke Favorit',
                onPressed: _onToggleFavorite,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoBadge(
                        Icons.timer_outlined,
                        '${recipe.cookingTimeMinutes} Menit',
                        'Waktu',
                      ),
                      _buildInfoBadge(
                        Icons.local_fire_department_outlined,
                        '${recipe.calories} kkal',
                        'Kalori',
                      ),
                      _buildInfoBadge(
                        Icons.speed_outlined,
                        recipe.difficulty,
                        'Kesulitan',
                      ),
                      _buildInfoBadge(
                        Icons.category_outlined,
                        recipe.category,
                        'Kategori',
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                  const Text(
                    'Tentang Masakan Ini',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textMain,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    recipe.description,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textMuted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Bahan-Bahan yang Dibutuhkan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textMain,
                        ),
                      ),
                      Text(
                        '${recipe.requiredIngredients.length} Bahan',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...recipe.requiredIngredients.map((ingredient) {
                    final hasIt = Recipe.isIngredientAvailable(
                      ingredient,
                      userIngs,
                    );
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: hasIt
                            ? AppTheme.primaryLight.withValues(alpha: 0.4)
                            : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: hasIt
                              ? AppTheme.primaryGreen.withValues(alpha: 0.3)
                              : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            hasIt
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: hasIt ? AppTheme.primaryGreen : Colors.grey,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              ingredient,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight:
                                    hasIt ? FontWeight.w600 : FontWeight.normal,
                                color: AppTheme.textMain,
                              ),
                            ),
                          ),
                          Text(
                            hasIt ? 'Anda Memiliki Ini' : 'Perlu Disiapkan',
                            style: TextStyle(
                              fontSize: 11,
                              color: hasIt
                                  ? AppTheme.primaryDark
                                  : Colors.grey.shade600,
                              fontWeight:
                                  hasIt ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 24),
                  const Text(
                    'Langkah Memasak',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textMain,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...recipe.steps.map((step) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: AppTheme.primaryGreen,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${step.stepNumber}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: AppTheme.textMain,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  step.instruction,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textMuted,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 90),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          children: [
            IconButton.filledTonal(
              icon: Icon(isFav ? Icons.bookmark : Icons.bookmark_border),
              color: isFav ? AppTheme.warmOrange : AppTheme.primaryDark,
              onPressed: _onToggleFavorite,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.playlist_add_check),
                label: const Text('Tambahkan Bahan ke Checklist'),
                onPressed: _onAddToChecklist,
              ),
            ),
          ],
        ),
      ),
        );
      },
    );
  }

  Widget _buildInfoBadge(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryGreen, size: 24),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 13,
            color: AppTheme.textMain,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
      ],
    );
  }
}
