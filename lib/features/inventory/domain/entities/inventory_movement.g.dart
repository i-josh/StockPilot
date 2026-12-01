// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory_movement.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InventoryMovement _$InventoryMovementFromJson(Map<String, dynamic> json) =>
    _InventoryMovement(
      id: json['id'] as String,
      productId: json['product_id'] as String,
      movementType: $enumDecode(_$MovementTypeEnumMap, json['movement_type']),
      quantityChange: (json['quantity_change'] as num).toInt(),
      quantityBefore: (json['quantity_before'] as num).toInt(),
      quantityAfter: (json['quantity_after'] as num).toInt(),
      reason: json['reason'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      productName: _readProductField(json, 'product_name') as String?,
      productUnit: _readProductField(json, 'product_unit') as String?,
      notes: json['notes'] as String?,
      saleId: json['sale_id'] as String?,
    );

Map<String, dynamic> _$InventoryMovementToJson(_InventoryMovement instance) =>
    <String, dynamic>{
      'id': instance.id,
      'product_id': instance.productId,
      'movement_type': _$MovementTypeEnumMap[instance.movementType]!,
      'quantity_change': instance.quantityChange,
      'quantity_before': instance.quantityBefore,
      'quantity_after': instance.quantityAfter,
      'reason': instance.reason,
      'created_at': instance.createdAt.toIso8601String(),
      'product_name': instance.productName,
      'product_unit': instance.productUnit,
      'notes': instance.notes,
      'sale_id': instance.saleId,
    };

const _$MovementTypeEnumMap = {
  MovementType.stockIn: 'stock_in',
  MovementType.stockOut: 'stock_out',
  MovementType.adjustment: 'adjustment',
  MovementType.sale: 'sale',
};
