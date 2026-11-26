import 'package:flutter/material.dart';
import '../../providers/app_state.dart';
import '../../data/sample_data.dart';
import '../../models/recipe.dart';
import '../../theme/app_theme.dart';
import 'recipe_detail_screen.dart';
import 'scan_flow/media_picker_dialog.dart';

class RecipeCatalogScreen extends StatefulWidget {
  final AppState appState;

  const RecipeCatalogScreen({super.key, required this.appState});

  @override
  State<RecipeCatalogScreen> createState() => _RecipeCatalogScreenState();
}

class _RecipeCatalogScreenState extends State<RecipeCatalogScreen> {
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Alur Navigasi Alternatif: Beranda → Resep → Pilih Kategori → Detail Resep
    final currentCategory = widget.appState.selectedRecipeCategory;
    final allCategoryRecipes = widget.appState.filteredCatalogRecipes;

    final recipes = allCategoryRecipes.where((r) {
      if (_searchQuery.isEmpty) return true;
      return r.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.requiredIngredients.any((i) => i.toLowerCase().contains(_searchQuery.toLowerCase()));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog & Kategori Resep'),
        actions: [
          IconButton(
            tooltip: 'Foto Bahan Makanan',
            icon: const Icon(Icons.camera_alt, color: AppTheme.primaryGreen),
            onPressed: () {
              MediaPickerDialog.show(context, widget.appState);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Bar Pencarian
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari resep atau bahan...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.textMuted),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          setState(() {
                            _searchQuery = '';
                            _searchController.clear();
                          });
                        },
                      )
                    : null,
              ),
              onChanged: (val) {
                setState(() {
                  _searchQuery = val;
                });
              },
            ),
          ),

          // Horizontal Category Filter Selector (Pilih Kategori)
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: SampleData.availableCategories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = SampleData.availableCategories[index];
                final isSelected = cat == currentCategory;

                return ChoiceChip(
                  label: Text(cat),
                  selected: isSelected,
                  selectedColor: AppTheme.primaryGreen,
                  backgroundColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textMain,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 12,
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      widget.appState.selectRecipeCategory(cat);
                    }
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          // Daftar Resep Berdasarkan Kategori
          Expanded(
            child: recipes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.search_off, size: 60, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(
                          'Tidak ada resep untuk kategori "$currentCategory"',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Coba pilih kategori lain atau gunakan kata kunci berbeda.',
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: recipes.length,
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];
                      return _buildRecipeItem(recipe);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecipeItem(Recipe recipe) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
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
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: AppTheme.primaryLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  recipe.categoryIcon,
                  size: 34,
                  color: AppTheme.primaryDark,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE0F2FE),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            recipe.category,
                            style: const TextStyle(
                              color: Color(0xFF0369A1),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          recipe.isFavorite ? Icons.bookmark : Icons.bookmark_border,
                          size: 18,
                          color: recipe.isFavorite ? AppTheme.warmOrange : Colors.grey,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      recipe.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textMain,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined, size: 13, color: AppTheme.textMuted),
                        const SizedBox(width: 3),
                        Text('${recipe.cookingTimeMinutes} mnt',
                            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                        const SizedBox(width: 10),
                        const Icon(Icons.local_fire_department, size: 13, color: Colors.orange),
                        const SizedBox(width: 3),
                        Text('${recipe.calories} kkal',
                            style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                        const SizedBox(width: 10),
                        Text(
                          '• ${recipe.requiredIngredients.length} Bahan',
                          style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
