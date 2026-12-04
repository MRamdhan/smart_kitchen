import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import '../data/repositories/kitchen_task_repository.dart';
import '../data/repositories/kitchen_tip_repository.dart';
import '../data/repositories/recipe_repository.dart';
import '../data/repositories/scan_repository.dart';
import '../data/services/smart_kitchen_service.dart';

List<SingleChildWidget> get appDependencies => [
      Provider<SmartKitchenService>(
        create: (_) => SmartKitchenService(),
      ),
      ChangeNotifierProvider<RecipeRepository>(
        create: (context) => RecipeRepository(
          context.read<SmartKitchenService>(),
        ),
      ),
      ChangeNotifierProvider<KitchenTaskRepository>(
        create: (context) => KitchenTaskRepository(
          context.read<SmartKitchenService>(),
        ),
      ),
      Provider<KitchenTipRepository>(
        create: (context) => KitchenTipRepository(
          context.read<SmartKitchenService>(),
        ),
      ),
      ChangeNotifierProvider<ScanRepository>(
        create: (context) => ScanRepository(
          context.read<RecipeRepository>(),
        ),
      ),
    ];
