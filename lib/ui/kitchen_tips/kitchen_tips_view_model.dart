import 'package:flutter/foundation.dart';
import '../../data/repositories/kitchen_tip_repository.dart';
import '../../domain/models/kitchen_tip.dart';

class KitchenTipsViewModel extends ChangeNotifier {
  final KitchenTipRepository _tipRepository;

  bool isLoading = false;
  String? error;
  String selectedCategory = 'Semua';
  String searchQuery = '';
  List<KitchenTip> _tips = [];

  KitchenTipsViewModel(this._tipRepository);

  List<String> get categories {
    final unique = <String>{'Semua'};
    for (final tip in _tips) {
      unique.add(tip.category);
    }
    return unique.toList();
  }

  List<KitchenTip> get filteredTips {
    return _tips.where((tip) {
      final matchesCategory =
          selectedCategory == 'Semua' || tip.category == selectedCategory;
      final q = searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          tip.title.toLowerCase().contains(q) ||
          tip.summary.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  Future<void> load() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      _tips = await _tipRepository.getTips();
    } catch (e) {
      error = 'Gagal memuat tips dapur: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(String category) {
    if (selectedCategory == category) return;
    selectedCategory = category;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (searchQuery == query) return;
    searchQuery = query;
    notifyListeners();
  }
}
