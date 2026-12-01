import 'package:flutter_test/flutter_test.dart';
import 'package:stockpilot/features/products/domain/entities/product.dart';
import 'package:stockpilot/features/products/domain/product_filter.dart';

import '../../helpers/fixtures.dart';

void main() {
  group('Product', () {
    test('parses an API row with joined category and supplier names', () {
      final product = Product.fromJson({
        'id': 'p1',
        'business_id': 'b1',
        'name': 'Indomie Chicken Noodles 70g',
        'sku': 'GRC-005',
        'cost_price': 240,
        'selling_price': '300.00',
        'stock_quantity': 4,
        'low_stock_threshold': 60,
        'is_low_stock': true,
        'status': 'active',
        'created_at': '2026-11-01T08:00:00+00:00',
        'updated_at': '2026-11-02T08:00:00+00:00',
        'category': {'name': 'Groceries & Staples'},
        'supplier': {'name': 'Lagos Central Wholesale'},
      });

      expect(product.costPrice, 24000);
      expect(product.sellingPrice, 30000);
      expect(product.categoryName, 'Groceries & Staples');
      expect(product.supplierName, 'Lagos Central Wholesale');
      expect(product.stockLevel, StockLevel.low);
    });

    test('round-trips through the cache JSON format', () {
      final original = buildProduct();
      final restored = Product.fromJson(original.toJson());
      expect(restored, original);
    });

    test('derives stock level from quantity and threshold', () {
      expect(buildProduct(stockQuantity: 0).stockLevel, StockLevel.out);
      expect(buildProduct(stockQuantity: 5).stockLevel, StockLevel.low);
      expect(buildProduct(stockQuantity: 6).stockLevel, StockLevel.inStock);
    });
  });

  group('ProductFilter', () {
    final products = [
      buildProduct(
        id: 'a',
        name: 'Coca-Cola 50cl',
        sku: 'BEV-001',
        categoryId: 'bev',
      ),
      buildProduct(
        id: 'b',
        name: 'Milo 400g',
        sku: 'DRY-005',
        stockQuantity: 2,
      ),
      buildProduct(id: 'c', name: 'Bread', sku: 'BKR-001', stockQuantity: 0),
    ];

    test('matches name and SKU case-insensitively', () {
      expect(ProductFilter.apply(products, query: 'cola').map((p) => p.id), [
        'a',
      ]);
      expect(ProductFilter.apply(products, query: 'dry-005').map((p) => p.id), [
        'b',
      ]);
    });

    test('filters by category and stock level', () {
      expect(
        ProductFilter.apply(products, categoryId: 'bev').map((p) => p.id),
        ['a'],
      );
      expect(
        ProductFilter.apply(products, stock: StockFilter.low).map((p) => p.id),
        ['b'],
      );
      expect(
        ProductFilter.apply(products, stock: StockFilter.out).map((p) => p.id),
        ['c'],
      );
      expect(ProductFilter.apply(products, sellableOnly: true), hasLength(2));
    });
  });
}
