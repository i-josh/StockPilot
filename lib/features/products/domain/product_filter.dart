import 'entities/product.dart';

enum StockFilter { all, low, out }

/// Client-side filtering of an already loaded product list.
abstract final class ProductFilter {
  static List<Product> apply(
    List<Product> products, {
    String query = '',
    String? categoryId,
    StockFilter stock = StockFilter.all,
    bool sellableOnly = false,
  }) {
    final needle = query.trim().toLowerCase();
    return products.where((product) {
      if (categoryId != null && product.categoryId != categoryId) return false;
      if (sellableOnly && !product.isSellable) return false;
      if (stock == StockFilter.low && product.stockLevel != StockLevel.low) {
        return false;
      }
      if (stock == StockFilter.out && product.stockLevel != StockLevel.out) {
        return false;
      }
      if (needle.isEmpty) return true;
      return product.name.toLowerCase().contains(needle) ||
          product.sku.toLowerCase().contains(needle) ||
          (product.barcode?.contains(needle) ?? false) ||
          (product.categoryName?.toLowerCase().contains(needle) ?? false);
    }).toList();
  }
}
