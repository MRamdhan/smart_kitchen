import 'package:flutter/material.dart';
import '../../providers/app_state.dart';
import '../../models/recipe.dart';
import '../../theme/app_theme.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;
  final AppState appState;

  const RecipeDetailScreen({
    super.key,
    required this.recipe,
    required this.appState,
  });

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late bool _isFav;

  @override
  void initState() {
    super.initState();
    _isFav = widget.recipe.isFavorite;
  }

  void _onToggleFavorite() {
    final newStatus = widget.appState.toggleFavorite(widget.recipe.id);
    setState(() {
      _isFav = newStatus;
    });

    // KONDISI 4: Jika resep berhasil disimpan, tampilkan notifikasi berhasil
    if (newStatus) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.bookmark_added, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Resep "${widget.recipe.title}" berhasil disimpan ke Favorit!'),
              ),
            ],
          ),
          backgroundColor: AppTheme.primaryDark,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Resep "${widget.recipe.title}" dihapus dari Favorit.'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 1),
        ),
      );
    }
  }

  void _onStartCooking() {
    widget.appState.startCookingRecipe(widget.recipe);
    // Beralih ke tab Favorit (Index 2) di mana Checklist Aktivitas Memasak berada
    widget.appState.setNavIndex(2);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Memulai memasak "${widget.recipe.title}"! Checklist dibuka di menu Favorit.'),
        backgroundColor: AppTheme.warmOrange,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );

    // Kembali ke root navigation
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final userIngs = widget.appState.userIngredients;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Sliver App Bar dengan ilustrasi & ikon aksi
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            backgroundColor: AppTheme.primaryGreen,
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
                  _isFav ? Icons.bookmark : Icons.bookmark_border,
                  color: _isFav ? AppTheme.warmOrange : Colors.white,
                  size: 28,
                ),
                tooltip: 'Simpan ke Favorit',
                onPressed: _onToggleFavorite,
              ),
            ],
          ),

          // Konten Detail Resep
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Badges Ringkasan
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoBadge(Icons.timer_outlined, '${recipe.cookingTimeMinutes} Menit', 'Waktu'),
                      _buildInfoBadge(Icons.local_fire_department_outlined, '${recipe.calories} kkal', 'Kalori'),
                      _buildInfoBadge(Icons.speed_outlined, recipe.difficulty, 'Kesulitan'),
                      _buildInfoBadge(Icons.category_outlined, recipe.category, 'Kategori'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),

                  // Deskripsi
                  const Text(
                    'Tentang Masakan Ini',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    recipe.description,
                    style: const TextStyle(fontSize: 14, color: AppTheme.textMuted, height: 1.5),
                  ),
                  const SizedBox(height: 24),

                  // Bagian Bahan-Bahan
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Bahan-Bahan yang Dibutuhkan',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain),
                      ),
                      Text(
                        '${recipe.requiredIngredients.length} Bahan',
                        style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // List Bahan dengan indikator ketersediaan
                  ...recipe.requiredIngredients.map((ingredient) {
                    final hasIt = Recipe.isIngredientAvailable(
                      ingredient,
                      userIngs,
                    );
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: hasIt ? AppTheme.primaryLight.withValues(alpha: 0.4) : const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: hasIt ? AppTheme.primaryGreen.withValues(alpha: 0.3) : const Color(0xFFE2E8F0),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            hasIt ? Icons.check_circle : Icons.radio_button_unchecked,
                            color: hasIt ? AppTheme.primaryGreen : Colors.grey,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              ingredient,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: hasIt ? FontWeight.w600 : FontWeight.normal,
                                color: AppTheme.textMain,
                              ),
                            ),
                          ),
                          Text(
                            hasIt ? 'Anda Memiliki Ini' : 'Perlu Disiapkan',
                            style: TextStyle(
                              fontSize: 11,
                              color: hasIt ? AppTheme.primaryDark : Colors.grey.shade600,
                              fontWeight: hasIt ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 24),

                  // Bagian Langkah Memasak
                  const Text(
                    'Langkah Memasak',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain),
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

                  const SizedBox(height: 90), // Ruang untuk tombol bawah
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
              icon: Icon(_isFav ? Icons.bookmark : Icons.bookmark_border),
              color: _isFav ? AppTheme.warmOrange : AppTheme.primaryDark,
              onPressed: _onToggleFavorite,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Tandai / Mulai Memasak Resep Ini'),
                onPressed: _onStartCooking,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primaryGreen, size: 24),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textMain),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
        ),
      ],
    );
  }
}
