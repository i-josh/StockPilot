import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../data/repositories/supabase_category_repository.dart';
import '../../domain/entities/category.dart';
import '../../domain/repositories/category_repository.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => SupabaseCategoryRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(appDatabaseProvider),
  ),
);

final categoriesProvider = FutureProvider<CachedResult<List<Category>>>(
  (ref) => ref
      .watch(categoryRepositoryProvider)
      .getCategories(ref.watch(businessIdProvider)),
);

class CategoriesController {
  CategoriesController(this._ref);

  final Ref _ref;

  CategoryRepository get _repository => _ref.read(categoryRepositoryProvider);

  Future<Category> create(String name, {String? description}) async {
    final category = await _repository.createCategory(
      _ref.read(businessIdProvider),
      name: name,
      description: description,
    );
    _ref.invalidate(categoriesProvider);
    return category;
  }

  Future<void> update(Category category) async {
    await _repository.updateCategory(category);
    _ref
      ..invalidate(categoriesProvider)
      ..invalidate(productsProvider);
  }

  Future<void> delete(String id) async {
    await _repository.deleteCategory(id);
    _ref
      ..invalidate(categoriesProvider)
      ..invalidate(productsProvider);
  }
}

final categoriesControllerProvider = Provider<CategoriesController>(
  CategoriesController.new,
);
