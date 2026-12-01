import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../dashboard/presentation/providers/dashboard_providers.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../data/repositories/supabase_inventory_repository.dart';
import '../../domain/entities/inventory_movement.dart';
import '../../domain/repositories/inventory_repository.dart';

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => SupabaseInventoryRepository(ref.watch(supabaseClientProvider)),
);

final recentMovementsProvider =
    FutureProvider.autoDispose<List<InventoryMovement>>(
      (ref) => ref
          .watch(inventoryRepositoryProvider)
          .getMovements(ref.watch(businessIdProvider)),
    );

final productMovementsProvider = FutureProvider.autoDispose
    .family<List<InventoryMovement>, String>(
      (ref, productId) => ref
          .watch(inventoryRepositoryProvider)
          .getMovements(
            ref.watch(businessIdProvider),
            productId: productId,
            limit: 30,
          ),
    );

class InventoryController {
  InventoryController(this._ref);

  final Ref _ref;

  Future<InventoryMovement> adjust({
    required String productId,
    required MovementType type,
    required int quantity,
    required String reason,
    String? notes,
  }) async {
    final movement = await _ref
        .read(inventoryRepositoryProvider)
        .adjustStock(
          productId: productId,
          type: type,
          quantity: quantity,
          reason: reason,
          notes: notes,
        );
    _ref
      ..invalidate(productsProvider)
      ..invalidate(productDetailProvider(productId))
      ..invalidate(productMovementsProvider(productId))
      ..invalidate(recentMovementsProvider)
      ..invalidate(dashboardSummaryProvider)
      ..invalidate(lowStockProductsProvider);
    return movement;
  }
}

final inventoryControllerProvider = Provider<InventoryController>(
  InventoryController.new,
);
