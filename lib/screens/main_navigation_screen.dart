import 'package:flutter/material.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'recipe_catalog_screen.dart';
import 'favorite_and_activity_screen.dart';
import 'kitchen_tips_screen.dart';
import 'scan_flow/media_picker_dialog.dart';

class MainNavigationScreen extends StatefulWidget {
  final AppState appState;

  const MainNavigationScreen({super.key, required this.appState});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  @override
  void initState() {
    super.initState();
    widget.appState.addListener(_onStateUpdated);
  }

  void _onStateUpdated() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onStateUpdated);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.appState.currentNavIndex;

    // Empat Bagian Utama
    final screens = [
      HomeScreen(appState: widget.appState),
      RecipeCatalogScreen(appState: widget.appState),
      FavoriteAndActivityScreen(appState: widget.appState),
      KitchenTipsScreen(appState: widget.appState),
    ];

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.camera_alt),
        label: const Text(
          'Foto Bahan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () {
          // Aksi Cepat: Membuka Kamera atau Galeri
          MediaPickerDialog.show(context, widget.appState);
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        shape: const CircularNotchedRectangle(),
        notchMargin: 8,
        color: Colors.white,
        elevation: 8,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Tab 1: Beranda
              _buildNavItem(
                icon: Icons.home_rounded,
                label: 'Beranda',
                index: 0,
                currentIndex: currentIndex,
              ),
              // Tab 2: Resep
              _buildNavItem(
                icon: Icons.menu_book_rounded,
                label: 'Resep',
                index: 1,
                currentIndex: currentIndex,
              ),
              const SizedBox(width: 48), // Ruang untuk FloatingActionButton
              // Tab 3: Favorit
              _buildNavItem(
                icon: Icons.bookmark_rounded,
                label: 'Favorit',
                index: 2,
                currentIndex: currentIndex,
                badgeCount: widget.appState.favoriteRecipes.length,
              ),
              // Tab 4: Tips Dapur
              _buildNavItem(
                icon: Icons.lightbulb_rounded,
                label: 'Tips Dapur',
                index: 3,
                currentIndex: currentIndex,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
    required int currentIndex,
    int? badgeCount,
  }) {
    final isSelected = index == currentIndex;
    final color = isSelected ? AppTheme.primaryGreen : Colors.grey.shade500;

    return InkWell(
      onTap: () => widget.appState.setNavIndex(index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Icon(icon, color: color, size: 22),
                if (badgeCount != null && badgeCount > 0)
                  Positioned(
                    right: -6,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppTheme.warmOrange,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$badgeCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
