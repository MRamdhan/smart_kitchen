import 'package:flutter/material.dart';
import '../../providers/app_state.dart';
import '../../models/recipe.dart';
import '../../theme/app_theme.dart';
import '../recipe_detail_screen.dart';

class RecipeRecommendationScreen extends StatefulWidget {
  final AppState appState;

  const RecipeRecommendationScreen({super.key, required this.appState});

  @override
  State<RecipeRecommendationScreen> createState() =>
      _RecipeRecommendationScreenState();
}

class _RecipeRecommendationScreenState extends State<RecipeRecommendationScreen> {
  @override
  void initState() {
    super.initState();
    widget.appState.addListener(_onAppStateChanged);

    // Minta Gemini menyusun resep khusus dari bahan hasil foto.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.appState.generateAiRecommendations();
    });
  }

  void _onAppStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onAppStateChanged);
    super.dispose();
  }

  List<MapEntry<Recipe, double>> _sortedAiRecipes() {
    final userIngredients = widget.appState.userIngredients;
    final list = widget.appState.aiRecommendations
        .map((recipe) =>
            MapEntry(recipe, recipe.matchPercentage(userIngredients)))
        .toList();

    list.sort((a, b) => b.value.compareTo(a.value));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final localMatches = widget.appState.matchedRecipeRecommendations
        .where((entry) => entry.value > 0)
        .toList();
    final highMatches = localMatches.where((e) => e.value >= 70).toList();
    final partialMatches = localMatches.where((e) => e.value < 70).toList();

    final aiRecipes = _sortedAiRecipes();
    final isLoadingAi = widget.appState.isAiRecommendationLoading;
    final aiError = widget.appState.aiRecommendationError;

    final totalCount = localMatches.length + aiRecipes.length;
    final hasAnything = totalCount > 0;

    // Permintaan AI otomatis berjalan tepat setelah layar pertama kali dibuka.
    final isAiPending = isLoadingAi ||
        (!hasAnything &&
            aiError == null &&
            widget.appState.userIngredients.isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rekomendasi Makanan'),
        actions: [
          IconButton(
            tooltip: isAiPending
                ? 'Sedang menyusun resep...'
                : 'Buat Ulang Rekomendasi',
            icon: isAiPending
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: AppTheme.primaryGreen,
                    ),
                  )
                : const Icon(Icons.auto_awesome),
            onPressed: isAiPending
                ? null
                : () => widget.appState.generateAiRecommendations(force: true),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Status permintaan rekomendasi AI
          if (isAiPending) ...[
            _buildAiLoadingCard(),
            const SizedBox(height: 20),
          ] else if (aiError != null && aiRecipes.isEmpty) ...[
            _buildAiErrorCard(),
            const SizedBox(height: 20),
          ],

          // Ringkasan hasil
          if (hasAnything) ...[
            _buildSummaryBanner(totalCount: totalCount),
            const SizedBox(height: 20),
          ],

          // Resep hasil Gemini AI (utama, paling atas)
          if (aiRecipes.isNotEmpty) ...[
            _buildAiSectionHeader(),
            const SizedBox(height: 12),
            ...aiRecipes.map(
              (entry) => _buildRecipeCard(entry.key, entry.value),
            ),
            const SizedBox(height: 20),
          ],

          // Resep lokal yang sangat cocok (alternatif dari katalog)
          if (highMatches.isNotEmpty) ...[
            const Text(
              'Alternatif Resep dari Katalog:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textMain,
              ),
            ),
            const SizedBox(height: 12),
            ...highMatches.map(
              (entry) => _buildRecipeCard(entry.key, entry.value),
            ),
            const SizedBox(height: 20),
          ],

          // Saran bahan + resep lokal yang cocok sebagian
          if (partialMatches.isNotEmpty) ...[
            _buildMissingIngredientsCard(partialMatches),
            const SizedBox(height: 20),
            const Text(
              'Rekomendasi Menu Alternatif Lainnya:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.textMain,
              ),
            ),
            const SizedBox(height: 12),
            ...partialMatches.map(
              (entry) => _buildRecipeCard(entry.key, entry.value),
            ),
            const SizedBox(height: 20),
          ],

          // Tidak ada hasil sama sekali
          if (!hasAnything && !isAiPending)
            _buildNoMatchState(context),
        ],
      ),
    );
  }

  Widget _buildSummaryBanner({required int totalCount}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryLight.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.primaryGreen.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          const Icon(Icons.auto_awesome, color: AppTheme.primaryGreen),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Ditemukan $totalCount resep yang dapat diolah dari bahan Anda!',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiLoadingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0FDF4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryGreen.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppTheme.primaryGreen,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sedang meracik resep...',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Menganalisis kombinasi bahan Anda dan menyusun menu yang paling pas. Biasanya 5-15 detik.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiErrorCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.cloud_off_rounded, color: Colors.redAccent, size: 22),
              SizedBox(width: 8),
              Text(
                'Rekomendasi Belum Berhasil',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF991B1B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'Katalog resep lokal tetap bisa dipakai. Silakan coba lagi beberapa saat lagi.',
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF7F1D1D),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Coba Lagi'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.redAccent,
              side: BorderSide(
                color: Colors.redAccent.withValues(alpha: 0.5),
              ),
            ),
            onPressed: () => widget.appState.generateAiRecommendations(
              force: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiSectionHeader() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFECFDF5), Color(0xFFF0F9FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.primaryGreen.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: AppTheme.primaryGreen,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rekomendasi Resep',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Diracik khusus berdasarkan bahan yang Anda miliki.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissingIngredientsCard(
    List<MapEntry<Recipe, double>> partialMatches,
  ) {
    final userIngredients = widget.appState.userIngredients;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.warmOrange.withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tips_and_updates_outlined,
                  color: AppTheme.warmOrange),
              SizedBox(width: 8),
              Text(
                'Saran Menambah Bahan Makanan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF92400E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Tambahkan sedikit bahan di bawah ini untuk membuka lebih banyak resep lezat:',
            style: TextStyle(fontSize: 12, color: Color(0xFF78350F)),
          ),
          const SizedBox(height: 12),
          ...partialMatches.take(2).map((entry) {
            final missing = entry.key.getMissingIngredients(userIngredients);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '• Untuk "${entry.key.title}", kurang: ${missing.take(2).join(", ")}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  if (missing.isNotEmpty)
                    TextButton(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () {
                        widget.appState.addIngredient(missing.first);
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Bahan "${missing.first}" berhasil ditambahkan!',
                            ),
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      child: Text(
                        '+ Tambah ${missing.first}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // Tampilan ketika tidak ada resep yang cocok
  Widget _buildNoMatchState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.soup_kitchen_outlined,
            size: 70,
            color: AppTheme.warmOrange,
          ),
          const SizedBox(height: 20),
          const Text(
            'Belum Ada Resep yang Cocok',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          const Text(
            'Bahan yang Anda miliki belum cukup untuk resep spesifik. Coba tambahkan bumbu dasar seperti Bawang, Telur, atau Cabai, lalu minta rekomendasi lagi.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.auto_awesome, size: 18),
            label: const Text('Minta Rekomendasi'),
            onPressed: () =>
                widget.appState.generateAiRecommendations(force: true),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Tambah Bahan Tambahan'),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () {
              // Tampilkan alternatif resep populer
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => RecipeDetailScreen(
                    recipe: widget.appState.allRecipes.first,
                    appState: widget.appState,
                  ),
                ),
              );
            },
            child: const Text('Lihat Resep Populer Sebagai Alternatif'),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeCard(Recipe recipe, double matchPercentage) {
    final missing = recipe.getMissingIngredients(widget.appState.userIngredients);
    final isFullMatch = matchPercentage >= 80;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: InkWell(
        onTap: () {
          // Navigasi ke Detail Resep
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => RecipeDetailScreen(
                recipe: recipe,
                appState: widget.appState,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: isFullMatch
                          ? AppTheme.primaryLight
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      recipe.categoryIcon,
                      color: isFullMatch
                          ? AppTheme.primaryGreen
                          : AppTheme.warmOrange,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textMain,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.schedule,
                                  size: 14,
                                  color: AppTheme.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${recipe.cookingTimeMinutes} mnt',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.local_fire_department,
                                  size: 14,
                                  color: Colors.orange,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${recipe.calories} kkal',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                recipe.difficulty,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                recipe.category,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Progress Bar Kecocokan Bahan
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: matchPercentage / 100.0,
                        minHeight: 8,
                        backgroundColor: Colors.grey.shade200,
                        color: isFullMatch
                            ? AppTheme.primaryGreen
                            : AppTheme.warmOrange,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${matchPercentage.toStringAsFixed(0)}% Cocok',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isFullMatch
                          ? AppTheme.primaryDark
                          : const Color(0xFF92400E),
                    ),
                  ),
                ],
              ),

              if (missing.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Perlu tambahan: ${missing.join(", ")}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
