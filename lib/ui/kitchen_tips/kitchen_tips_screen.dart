import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/repositories/kitchen_tip_repository.dart';
import '../../domain/models/kitchen_tip.dart';
import '../core/app_theme.dart';
import '../core/async_state_view.dart';
import 'kitchen_tips_view_model.dart';

class KitchenTipsScreen extends StatefulWidget {
  const KitchenTipsScreen({super.key});

  @override
  State<KitchenTipsScreen> createState() => _KitchenTipsScreenState();
}

class _KitchenTipsScreenState extends State<KitchenTipsScreen> {
  late final KitchenTipsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = KitchenTipsViewModel(context.read<KitchenTipRepository>())
      ..load();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  void _showTipDetail(KitchenTip tip) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Chip(label: Text('${tip.category} • ${tip.readTime}')),
            const SizedBox(height: 10),
            Text(
              tip.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(
              tip.content,
              style: const TextStyle(fontSize: 14.5, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tips Dapur')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return AsyncStateView(
            isLoading: _viewModel.isLoading,
            error: _viewModel.error,
            onRetry: _viewModel.load,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Cari tips dapur...',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: _viewModel.setSearchQuery,
                  ),
                ),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: _viewModel.categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = _viewModel.categories[index];
                      final selected = _viewModel.selectedCategory == category;
                      return ChoiceChip(
                        label: Text(category),
                        selected: selected,
                        selectedColor: AppTheme.primaryLight,
                        onSelected: (_) => _viewModel.selectCategory(category),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _viewModel.filteredTips.length,
                    itemBuilder: (context, index) {
                      final tip = _viewModel.filteredTips[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: AppTheme.primaryLight,
                            child: const Icon(
                              Icons.lightbulb_outline,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                          title: Text(
                            tip.title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${tip.category} • ${tip.readTime}\n${tip.summary}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => _showTipDetail(tip),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
