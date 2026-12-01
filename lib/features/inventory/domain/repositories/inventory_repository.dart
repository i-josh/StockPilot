import '../entities/inventory_movement.dart';

abstract interface class InventoryRepository {
  Future<List<InventoryMovement>> getMovements(
    String businessId, {
    String? productId,
    int limit,
  });

  /// Atomically changes stock on the server and records the movement.
  /// For [MovementType.adjustment], [quantity] is a signed change.
  Future<InventoryMovement> adjustStock({
    required String productId,
    required MovementType type,
    required int quantity,
    required String reason,
    String? notes,
  });
}
