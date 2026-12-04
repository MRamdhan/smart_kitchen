import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/kitchen_task_repository.dart';
import '../../data/repositories/scan_repository.dart';
import '../checklist/checklist_screen.dart';
import '../core/app_theme.dart';
import '../home/home_screen.dart';
import '../kitchen_tips/kitchen_tips_screen.dart';
import '../recipes/recipes_screen.dart';
import '../scan_flow/media_picker_dialog.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;

  void _openTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final taskRepository = context.read<KitchenTaskRepository>();
    final scanRepository = context.read<ScanRepository>();

    final pages = [
      HomeScreen(onNavigateToTab: _openTab),
      const RecipesScreen(),
      const ChecklistScreen(),
      const KitchenTipsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      floatingActionButton: _currentIndex == 2
          ? null
          : FloatingActionButton.extended(
              backgroundColor: AppTheme.primaryGreen,
              foregroundColor: Colors.white,
              elevation: 4,
              icon: const Icon(Icons.camera_alt),
              label: const Text(
                'Foto Bahan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                MediaPickerDialog.show(context, scanRepository);
              },
            ),
      bottomNavigationBar: ListenableBuilder(
        listenable: taskRepository,
        builder: (context, _) {
          final pendingCount = taskRepository.pendingCount;

          return NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: _openTab,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Beranda',
              ),
              const NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Resep',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  child: const Icon(Icons.checklist_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: pendingCount > 0,
                  label: Text('$pendingCount'),
                  child: const Icon(Icons.checklist),
                ),
                label: 'Checklist',
              ),
              const NavigationDestination(
                icon: Icon(Icons.lightbulb_outline),
                selectedIcon: Icon(Icons.lightbulb),
                label: 'Tips Dapur',
              ),
            ],
          );
        },
      ),
    );
  }
}
