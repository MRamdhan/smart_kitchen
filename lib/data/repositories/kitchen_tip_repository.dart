import '../../domain/models/kitchen_tip.dart';
import '../services/smart_kitchen_service.dart';

class KitchenTipRepository {
  final SmartKitchenService _service;
  List<KitchenTip>? _cachedTips;

  KitchenTipRepository(this._service);

  Future<List<KitchenTip>> getTips({bool forceRefresh = false}) async {
    if (_cachedTips != null && !forceRefresh) {
      return _cachedTips!;
    }
    final raw = await _service.fetchKitchenTips();
    _cachedTips = raw.map(KitchenTip.fromJson).toList();
    return _cachedTips!;
  }
}
