// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Product _$ProductFromJson(Map<String, dynamic> json) => _Product(
  id: json['id'] as String,
  businessId: json['business_id'] as String,
  name: json['name'] as String,
  sku: json['sku'] as String,
  costPrice: const MoneyConverter().fromJson(json['cost_price']),
  sellingPrice: const MoneyConverter().fromJson(json['selling_price']),
  stockQuantity: (json['stock_quantity'] as num).toInt(),
  lowStockThreshold: (json['low_stock_threshold'] as num).toInt(),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
  categoryId: json['category_id'] as String?,
  categoryName: _readCategoryName(json, 'category_name') as String?,
  supplierId: json['supplier_id'] as String?,
  supplierName: _readSupplierName(json, 'supplier_name') as String?,
  description: json['description'] as String?,
  barcode: json['barcode'] as String?,
  unit: json['unit'] as String? ?? 'pcs',
  status:
      $enumDecodeNullable(_$ProductStatusEnumMap, json['status']) ??
      ProductStatus.active,
  imagePath: json['image_path'] as String?,
  archivedAt: json['archived_at'] == null
      ? null
      : DateTime.parse(json['archived_at'] as String),
);

Map<String, dynamic> _$ProductToJson(_Product instance) => <String, dynamic>{
  'id': instance.id,
  'business_id': instance.businessId,
  'name': instance.name,
  'sku': instance.sku,
  'cost_price': const MoneyConverter().toJson(instance.costPrice),
  'selling_price': const MoneyConverter().toJson(instance.sellingPrice),
  'stock_quantity': instance.stockQuantity,
  'low_stock_threshold': instance.lowStockThreshold,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
  'category_id': instance.categoryId,
  'category_name': instance.categoryName,
  'supplier_id': instance.supplierId,
  'supplier_name': instance.supplierName,
  'description': instance.description,
  'barcode': instance.barcode,
  'unit': instance.unit,
  'status': _$ProductStatusEnumMap[instance.status]!,
  'image_path': instance.imagePath,
  'archived_at': instance.archivedAt?.toIso8601String(),
};

const _$ProductStatusEnumMap = {
  ProductStatus.active: 'active',
  ProductStatus.inactive: 'inactive',
};
