import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/product.dart';

abstract interface class ProductRemoteDataSource {
  Future<List<Product>> fetchProducts(String businessId);

  Future<Product> fetchProduct(String id);

  Future<List<Product>> fetchProductsBySupplier(String supplierId);

  Future<Product> insertProduct(Product product);

  /// Inserts several products in one request. If one is rejected, none are saved.
  Future<List<Product>> insertProducts(List<Product> products);

  Future<Product> updateProduct(Product product);

  Future<void> setImagePath(String id, String path);

  Future<void> archiveProduct(String id);

  Future<String> uploadImage(
    String businessId,
    String productId,
    ProductImageUpload image,
  );
}

class SupabaseProductRemoteDataSource implements ProductRemoteDataSource {
  const SupabaseProductRemoteDataSource(this._client);

  final SupabaseClient _client;

  static const _select =
      '*, category:categories(name), supplier:suppliers(name)';

  StorageFileApi get _bucket =>
      _client.storage.from(AppConstants.productImagesBucket);

  @override
  Future<List<Product>> fetchProducts(String businessId) async {
    final rows = await _client
        .from('products')
        .select(_select)
        .eq('business_id', businessId)
        .isFilter('archived_at', null)
        .order('name');
    return _withImageUrls(rows.map(Product.fromJson).toList());
  }

  @override
  Future<Product> fetchProduct(String id) async {
    final row = await _client
        .from('products')
        .select(_select)
        .eq('id', id)
        .single();
    final products = await _withImageUrls([Product.fromJson(row)]);
    return products.single;
  }

  @override
  Future<List<Product>> fetchProductsBySupplier(String supplierId) async {
    final rows = await _client
        .from('products')
        .select(_select)
        .eq('supplier_id', supplierId)
        .isFilter('archived_at', null)
        .order('name');
    return rows.map(Product.fromJson).toList();
  }

  @override
  Future<Product> insertProduct(Product product) async {
    final row = await _client
        .from('products')
        .insert({
          ..._toRow(product),
          'id': product.id,
          'business_id': product.businessId,
          'stock_quantity': product.stockQuantity,
        })
        .select(_select)
        .single();
    return Product.fromJson(row);
  }

  @override
  Future<List<Product>> insertProducts(List<Product> products) async {
    final rows = await _client
        .from('products')
        .insert([
          for (final product in products)
            {
              ..._toRow(product),
              'id': product.id,
              'business_id': product.businessId,
              'stock_quantity': product.stockQuantity,
            },
        ])
        .select(_select);
    return rows.map(Product.fromJson).toList();
  }

  @override
  Future<Product> updateProduct(Product product) async {
    final row = await _client
        .from('products')
        .update(_toRow(product))
        .eq('id', product.id)
        .select(_select)
        .single();
    return Product.fromJson(row);
  }

  @override
  Future<void> setImagePath(String id, String path) =>
      _client.from('products').update({'image_path': path}).eq('id', id);

  @override
  Future<void> archiveProduct(String id) => _client
      .from('products')
      .update({'archived_at': DateTime.now().toUtc().toIso8601String()})
      .eq('id', id);

  @override
  Future<String> uploadImage(
    String businessId,
    String productId,
    ProductImageUpload image,
  ) async {
    final path =
        '$businessId/$productId/${DateTime.now().millisecondsSinceEpoch}.${image.extension}';
    await _bucket.uploadBinary(
      path,
      Uint8List.fromList(image.bytes),
      fileOptions: FileOptions(contentType: image.mimeType, upsert: true),
    );
    return path;
  }

  Map<String, dynamic> _toRow(Product product) => {
    'name': product.name.trim(),
    'sku': product.sku.trim(),
    'barcode': product.barcode,
    'description': product.description,
    'category_id': product.categoryId,
    'supplier_id': product.supplierId,
    'unit': product.unit,
    'cost_price': Money.toDecimalString(product.costPrice),
    'selling_price': Money.toDecimalString(product.sellingPrice),
    'low_stock_threshold': product.lowStockThreshold,
    'status': product.status.name,
  };

  Future<List<Product>> _withImageUrls(List<Product> products) async {
    final paths = products
        .map((product) => product.imagePath)
        .whereType<String>()
        .toList();
    if (paths.isEmpty) return products;
    try {
      final signed = await _bucket.createSignedUrlsResult(
        paths,
        AppConstants.signedUrlExpirySeconds,
      );
      final urls = {
        for (final result in signed.whereType<SignedUrlSuccess>())
          result.path: result.signedUrl,
      };
      return [
        for (final product in products)
          product.imagePath == null
              ? product
              : product.copyWith(imageUrl: urls[product.imagePath]),
      ];
    } on Object {
      return products;
    }
  }
}
