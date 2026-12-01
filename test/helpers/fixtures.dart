import 'package:stockpilot/features/products/domain/entities/product.dart';

final _timestamp = DateTime.utc(2026, 11, 20, 9);

Product buildProduct({
  String id = 'product-1',
  String name = 'Peak Evaporated Milk 160g',
  String sku = 'DRY-001',
  int costPrice = 52000,
  int sellingPrice = 65000,
  int stockQuantity = 20,
  int lowStockThreshold = 5,
  ProductStatus status = ProductStatus.active,
  String? categoryId = 'category-1',
  String? categoryName = 'Dairy & Breakfast',
  DateTime? archivedAt,
}) {
  return Product(
    id: id,
    businessId: 'business-1',
    name: name,
    sku: sku,
    costPrice: costPrice,
    sellingPrice: sellingPrice,
    stockQuantity: stockQuantity,
    lowStockThreshold: lowStockThreshold,
    status: status,
    categoryId: categoryId,
    categoryName: categoryName,
    createdAt: _timestamp,
    updatedAt: _timestamp,
    archivedAt: archivedAt,
  );
}
