import 'package:flutter_test/flutter_test.dart';
import 'package:smart_kitchen/data/repositories/kitchen_tip_repository.dart';
import 'package:smart_kitchen/data/services/smart_kitchen_service.dart';
import 'package:smart_kitchen/ui/kitchen_tips/kitchen_tips_view_model.dart';

void main() {
  group('KitchenTipsViewModel', () {
    test('load() mengambil data tips dan mengelola isLoading serta error',
        () async {
      final service = SmartKitchenService();
      final repository = KitchenTipRepository(service);
      final viewModel = KitchenTipsViewModel(repository);

      expect(viewModel.isLoading, false);
      expect(viewModel.error, isNull);

      final future = viewModel.load();
      expect(viewModel.isLoading, true);

      await future;

      expect(viewModel.isLoading, false);
      expect(viewModel.error, isNull);
      expect(viewModel.filteredTips.length, greaterThanOrEqualTo(5));
    });

    test('selectCategory() dan setSearchQuery() memfilter tips dengan benar',
        () async {
      final service = SmartKitchenService();
      final repository = KitchenTipRepository(service);
      final viewModel = KitchenTipsViewModel(repository);

      await viewModel.load();
      final totalCount = viewModel.filteredTips.length;

      viewModel.selectCategory('Teknik Masak');
      expect(viewModel.selectedCategory, 'Teknik Masak');
      expect(viewModel.filteredTips.length, lessThan(totalCount));
      expect(
        viewModel.filteredTips.every((t) => t.category == 'Teknik Masak'),
        isTrue,
      );

      viewModel.selectCategory('Semua');
      viewModel.setSearchQuery('telur');
      expect(viewModel.filteredTips.length, 1);
      expect(viewModel.filteredTips.first.title.toLowerCase(), contains('telur'));
    });
  });
}
