import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/money.dart';
import '../../domain/entities/product.dart';

abstract interface class ProductRemoteDataSource {
  Future<List<Product>> fetchProducts(String businessId);

  Future<Product> fetchProduct(String id);

  Future<List<Product>> fetchProductsBySupplier(String supplierId);

  Future<Product> insertProduct(String businessId, ProductDraft draft);

  Future<Product> updateProduct(String id, ProductDraft draft);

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
  Future<Product> insertProduct(String businessId, ProductDraft draft) async {
    final row = await _client
        .from('products')
        .insert({
          ..._toRow(draft),
          'business_id': businessId,
          'stock_quantity': draft.openingStock,
        })
        .select(_select)
        .single();
    return Product.fromJson(row);
  }

  @override
  Future<Product> updateProduct(String id, ProductDraft draft) async {
    final row = await _client
        .from('products')
        .update(_toRow(draft))
        .eq('id', id)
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

  Map<String, dynamic> _toRow(ProductDraft draft) => {
    'name': draft.name.trim(),
    'sku': draft.sku.trim(),
    'barcode': draft.barcode,
    'description': draft.description,
    'category_id': draft.categoryId,
    'supplier_id': draft.supplierId,
    'unit': draft.unit,
    'cost_price': Money.toDecimalString(draft.costPrice),
    'selling_price': Money.toDecimalString(draft.sellingPrice),
    'low_stock_threshold': draft.lowStockThreshold,
    'status': draft.status.name,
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
