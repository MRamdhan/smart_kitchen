import 'package:flutter/material.dart';
import '../../providers/app_state.dart';
import '../../models/recipe.dart';
import '../../theme/app_theme.dart';
import 'recipe_detail_screen.dart';

class FavoriteAndActivityScreen extends StatefulWidget {
  final AppState appState;

  const FavoriteAndActivityScreen({super.key, required this.appState});

  @override
  State<FavoriteAndActivityScreen> createState() => _FavoriteAndActivityScreenState();
}

class _FavoriteAndActivityScreenState extends State<FavoriteAndActivityScreen> {
  void _onFinishCookingDialog(Recipe activeRecipe) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: const BoxDecoration(
                  color: Color(0xFFD1FAE5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.celebration, color: AppTheme.primaryGreen, size: 40),
              ),
              const SizedBox(height: 18),
              const Text(
                'Selamat, Masakan Selesai! 🎉',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Menu "${activeRecipe.title}" berhasil diselesaikan dan dicatat ke riwayat memasak Anda.',
                style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.appState.completeActiveCooking();
                  Navigator.pop(ctx);
                  setState(() {});
                },
                child: const Text('Mantap, Selesai!'),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Alur Navigasi Alternatif 2 & 3: Favorit & Checklist Aktivitas Memasak
    final favorites = widget.appState.favoriteRecipes;
    final activeRecipe = widget.appState.activeCookingRecipe;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorit & Aktivitas'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // BAGIAN: CHECKLIST AKTIVITAS MEMASAK (Jika ada resep yang sedang dimasak)
          if (activeRecipe != null && activeRecipe.cookingStatus == CookingStatus.inProgress) ...[
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.warmOrange, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.warmOrange.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.soup_kitchen, color: AppTheme.warmOrange, size: 24),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Aktivitas Memasak Aktif',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF92400E),
                              ),
                            ),
                            Text(
                              activeRecipe.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textMain,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Batalkan sesi memasak',
                        icon: const Icon(Icons.close, size: 20, color: Colors.grey),
                        onPressed: () {
                          widget.appState.cancelActiveCooking();
                          setState(() {});
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 8),

                  const Text(
                    'Checklist Langkah Memasak:',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textMain),
                  ),
                  const SizedBox(height: 6),

                  ...activeRecipe.steps.map((step) {
                    // ListTile butuh Material terdekat agar background & ink
                    // splash tidak tertutup Container berdekorasi di atasnya.
                    return Material(
                      type: MaterialType.transparency,
                      child: CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        controlAffinity: ListTileControlAffinity.leading,
                        activeColor: AppTheme.primaryGreen,
                        title: Text(
                          'Langkah ${step.stepNumber}: ${step.title}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            decoration:
                                step.isCompleted ? TextDecoration.lineThrough : null,
                            color: step.isCompleted ? Colors.grey : AppTheme.textMain,
                          ),
                        ),
                        subtitle: Text(
                          step.instruction,
                          style: TextStyle(
                            fontSize: 11,
                            color: step.isCompleted
                                ? Colors.grey.shade400
                                : AppTheme.textMuted,
                          ),
                        ),
                        value: step.isCompleted,
                        onChanged: (val) {
                          widget.appState.toggleStepCompleted(step.stepNumber);
                          setState(() {});
                        },
                      ),
                    );
                  }),

                  const SizedBox(height: 12),

                  // Tombol Tandai Selesai
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.done_all),
                      label: const Text('Tandai Selesai Memasak'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryGreen,
                      ),
                      onPressed: () => _onFinishCookingDialog(activeRecipe),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],

          // BAGIAN: DAFTAR RESEP TERSIMPAN (FAVORIT)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Resep Favorit Tersimpan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMain,
                ),
              ),
              Text(
                '${favorites.length} Resep',
                style: const TextStyle(fontSize: 13, color: AppTheme.textMuted),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (favorites.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    const Icon(Icons.bookmark_border, size: 60, color: Colors.grey),
                    const SizedBox(height: 12),
                    const Text(
                      'Belum Ada Resep Tersimpan',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Simpan resep favorit Anda dengan menekan ikon bookmark di halaman detail resep.',
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 18),
                    OutlinedButton(
                      onPressed: () => widget.appState.setNavIndex(1),
                      child: const Text('Jelajahi Resep Sekarang'),
                    ),
                  ],
                ),
              ),
            )
          else
            ...favorites.map((recipe) {
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.primaryLight,
                    child: Icon(recipe.categoryIcon, color: AppTheme.primaryDark),
                  ),
                  title: Text(
                    recipe.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  subtitle: Text(
                    '${recipe.cookingTimeMinutes} mnt • ${recipe.requiredIngredients.length} Bahan • ${recipe.difficulty}',
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.bookmark, color: AppTheme.warmOrange),
                    onPressed: () {
                      widget.appState.toggleFavorite(recipe.id);
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('"${recipe.title}" dihapus dari Favorit.'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RecipeDetailScreen(
                          recipe: recipe,
                          appState: widget.appState,
                        ),
                      ),
                    ).then((_) => setState(() {}));
                  },
                ),
              );
            }),
        ],
      ),
    );
  }
}
