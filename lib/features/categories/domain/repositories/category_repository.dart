import '../../../../core/providers.dart';
import '../entities/category.dart';

abstract interface class CategoryRepository {
  Future<CachedResult<List<Category>>> getCategories(String businessId);

  Future<Category> createCategory(
    String businessId, {
    required String name,
    String? description,
  });

  Future<Category> updateCategory(Category category);

  /// Deletes the category. Products in it become uncategorised.
  Future<void> deleteCategory(String id);
}
