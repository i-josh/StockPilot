import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/money.dart';

part 'product.freezed.dart';
part 'product.g.dart';

enum ProductStatus {
  @JsonValue('active')
  active,
  @JsonValue('inactive')
  inactive;

  String get label => switch (this) {
    ProductStatus.active => 'Active',
    ProductStatus.inactive => 'Inactive',
  };
}

enum StockLevel { inStock, low, out }

Object? _readCategoryName(Map<dynamic, dynamic> json, String key) =>
    json[key] ?? (json['category'] as Map<dynamic, dynamic>?)?['name'];

Object? _readSupplierName(Map<dynamic, dynamic> json, String key) =>
    json[key] ?? (json['supplier'] as Map<dynamic, dynamic>?)?['name'];

@freezed
abstract class Product with _$Product {
  const Product._();

  const factory Product({
    required String id,
    required String businessId,
    required String name,
    required String sku,
    @MoneyConverter() required int costPrice,
    @MoneyConverter() required int sellingPrice,
    required int stockQuantity,
    required int lowStockThreshold,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? categoryId,
    @JsonKey(readValue: _readCategoryName) String? categoryName,
    String? supplierId,
    @JsonKey(readValue: _readSupplierName) String? supplierName,
    String? description,
    String? barcode,
    @Default('pcs') String unit,
    @Default(ProductStatus.active) ProductStatus status,
    String? imagePath,
    @JsonKey(includeFromJson: false, includeToJson: false) String? imageUrl,
    DateTime? archivedAt,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) =>
      _$ProductFromJson(json);

  StockLevel get stockLevel {
    if (stockQuantity <= 0) return StockLevel.out;
    if (stockQuantity <= lowStockThreshold) return StockLevel.low;
    return StockLevel.inStock;
  }

  bool get isArchived => archivedAt != null;

  bool get isSellable =>
      status == ProductStatus.active && !isArchived && stockQuantity > 0;

  /// Stock valued at cost price, in minor units.
  int get stockValue => costPrice * stockQuantity;

  int get unitMargin => sellingPrice - costPrice;
}

/// Values captured by the product form for create and update operations.
@freezed
abstract class ProductDraft with _$ProductDraft {
  const factory ProductDraft({
    required String name,
    required String sku,
    required int costPrice,
    required int sellingPrice,
    required int lowStockThreshold,
    String? barcode,
    String? description,
    String? categoryId,
    String? supplierId,
    @Default('pcs') String unit,
    @Default(ProductStatus.active) ProductStatus status,
    @Default(0) int openingStock,
  }) = _ProductDraft;
}

class ProductImageUpload {
  const ProductImageUpload({
    required this.bytes,
    required this.extension,
    required this.mimeType,
  });

  final List<int> bytes;
  final String extension;
  final String mimeType;
}
