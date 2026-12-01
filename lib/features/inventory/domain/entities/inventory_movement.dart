import 'package:freezed_annotation/freezed_annotation.dart';

part 'inventory_movement.freezed.dart';
part 'inventory_movement.g.dart';

enum MovementType {
  @JsonValue('stock_in')
  stockIn,
  @JsonValue('stock_out')
  stockOut,
  @JsonValue('adjustment')
  adjustment,
  @JsonValue('sale')
  sale;

  String get label => switch (this) {
    MovementType.stockIn => 'Stock in',
    MovementType.stockOut => 'Stock out',
    MovementType.adjustment => 'Adjustment',
    MovementType.sale => 'Sale',
  };

  String get apiValue => switch (this) {
    MovementType.stockIn => 'stock_in',
    MovementType.stockOut => 'stock_out',
    MovementType.adjustment => 'adjustment',
    MovementType.sale => 'sale',
  };
}

/// Reasons offered in the adjustment form for each manual movement type.
abstract final class AdjustmentReasons {
  static const stockIn = [
    'Supplier delivery',
    'Customer return',
    'Transfer in',
    'Other',
  ];
  static const stockOut = [
    'Damaged / expired',
    'Theft / loss',
    'Internal use',
    'Returned to supplier',
    'Other',
  ];
  static const adjustment = [
    'Stock count correction',
    'Data entry error',
    'Other',
  ];

  static List<String> forType(MovementType type) => switch (type) {
    MovementType.stockIn => stockIn,
    MovementType.stockOut => stockOut,
    MovementType.adjustment || MovementType.sale => adjustment,
  };
}

Object? _readProductField(Map<dynamic, dynamic> json, String key) {
  if (json.containsKey(key)) return json[key];
  final product = json['product'] as Map<dynamic, dynamic>?;
  return switch (key) {
    'product_name' => product?['name'],
    'product_unit' => product?['unit'],
    _ => null,
  };
}

@freezed
abstract class InventoryMovement with _$InventoryMovement {
  const factory InventoryMovement({
    required String id,
    required String productId,
    required MovementType movementType,
    required int quantityChange,
    required int quantityBefore,
    required int quantityAfter,
    required String reason,
    required DateTime createdAt,
    @JsonKey(readValue: _readProductField) String? productName,
    @JsonKey(readValue: _readProductField) String? productUnit,
    String? notes,
    String? saleId,
  }) = _InventoryMovement;

  factory InventoryMovement.fromJson(Map<String, dynamic> json) =>
      _$InventoryMovementFromJson(json);
}
