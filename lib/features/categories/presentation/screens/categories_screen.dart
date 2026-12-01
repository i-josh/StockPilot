import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../domain/entities/category.dart';
import '../providers/category_providers.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Category category,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete category?',
      message: 'Products in "${category.name}" will become uncategorised.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(categoriesControllerProvider).delete(category.id);
      if (context.mounted) context.showSuccess('Category deleted');
    } catch (error) {
      if (context.mounted) context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final products = ref.watch(productsProvider).value?.data ?? const [];
    final counts = <String, int>{};
    for (final product in products) {
      final id = product.categoryId;
      if (id != null) counts[id] = (counts[id] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Categories')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCategorySheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New category'),
      ),
      body: AsyncValueView(
        value: categories,
        onRetry: () => ref.invalidate(categoriesProvider),
        data: (result) {
          if (result.data.isEmpty) {
            return const EmptyView(
              icon: Icons.category_outlined,
              title: 'No categories yet',
              message: 'Group products to find them faster.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.sm,
              AppSpacing.pagePadding,
              96,
            ),
            itemCount: result.data.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              if (index == 0) {
                return result.isFromCache
                    ? CachedDataBanner(lastSyncedAt: result.lastSyncedAt)
                    : const SizedBox.shrink();
              }
              final category = result.data[index - 1];
              return AppCard(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: ListTile(
                  leading: const IconBadge(
                    icon: Icons.category_outlined,
                    size: 40,
                  ),
                  title: Text(category.name),
                  subtitle: Text(
                    '${counts[category.id] ?? 0} products'
                    '${category.description == null ? '' : ' · ${category.description}'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: result.isFromCache
                      ? null
                      : PopupMenuButton<String>(
                          onSelected: (value) => value == 'edit'
                              ? showCategorySheet(context, category: category)
                              : _delete(context, ref, category),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'edit', child: Text('Edit')),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('Delete'),
                            ),
                          ],
                        ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

Future<Category?> showCategorySheet(
  BuildContext context, {
  Category? category,
}) {
  return showModalBottomSheet<Category>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _CategorySheet(category: category),
  );
}

class _CategorySheet extends ConsumerStatefulWidget {
  const _CategorySheet({this.category});

  final Category? category;

  @override
  ConsumerState<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends ConsumerState<_CategorySheet> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name);
  late final _description = TextEditingController(
    text: widget.category?.description,
  );
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final controller = ref.read(categoriesControllerProvider);
    try {
      final existing = widget.category;
      Category saved;
      if (existing == null) {
        saved = await controller.create(
          _name.text.trim(),
          description: _description.text.nullIfBlank,
        );
      } else {
        saved = existing.copyWith(
          name: _name.text.trim(),
          description: _description.text.nullIfBlank,
        );
        await controller.update(saved);
      }
      if (mounted) Navigator.of(context).pop(saved);
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        0,
        AppSpacing.pagePadding,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.category == null ? 'New category' : 'Edit category',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _name,
              label: 'Name',
              textCapitalization: TextCapitalization.words,
              validator: (value) => Validators.required(value, field: 'Name'),
            ),
            AppTextField(
              controller: _description,
              label: 'Description (optional)',
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: AppSpacing.sm),
            AppButton(label: 'Save', isLoading: _saving, onPressed: _save),
          ],
        ),
      ),
    );
  }
}
