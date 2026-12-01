import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/contact_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../../products/presentation/widgets/product_widgets.dart';
import '../../domain/entities/supplier.dart';
import '../providers/supplier_providers.dart';

class SupplierDetailScreen extends ConsumerWidget {
  const SupplierDetailScreen({required this.supplierId, super.key});

  final String supplierId;

  Future<void> _archive(
    BuildContext context,
    WidgetRef ref,
    Supplier supplier,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Archive supplier?',
      message: '${supplier.name} will be removed from your supplier list.',
      confirmLabel: 'Archive',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(suppliersControllerProvider).archive(supplier.id);
      if (!context.mounted) return;
      context.showSuccess('Supplier archived');
      context.pop();
    } catch (error) {
      if (context.mounted) context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final supplier = ref.watch(supplierDetailProvider(supplierId));
    final products = ref.watch(supplierProductsProvider(supplierId));
    final loaded = supplier.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Supplier'),
        actions: [
          if (loaded != null) ...[
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push(Routes.supplierEdit(supplierId)),
            ),
            IconButton(
              tooltip: 'Archive',
              icon: const Icon(Icons.archive_outlined),
              onPressed: () => _archive(context, ref, loaded),
            ),
          ],
        ],
      ),
      body: AsyncValueView(
        value: supplier,
        onRetry: () => ref.invalidate(supplierDetailProvider(supplierId)),
        data: (supplier) => ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            Center(child: ContactAvatar(name: supplier.name, radius: 36)),
            const SizedBox(height: AppSpacing.md),
            Text(
              supplier.name,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            if (supplier.contactPerson != null)
              Text(
                supplier.contactPerson!,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: AppSpacing.xl),
            ContactDetailsCard(
              rows: [
                (Icons.phone_outlined, supplier.phone),
                (Icons.mail_outline_rounded, supplier.email),
                (Icons.place_outlined, supplier.address),
                (Icons.notes_rounded, supplier.notes),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            products.when(
              loading: () => const LoadingView(),
              error: (error, _) => ErrorView(
                error: error,
                onRetry: () =>
                    ref.invalidate(supplierProductsProvider(supplierId)),
              ),
              data: (items) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(
                    title: 'Products supplied',
                    count: items.length,
                  ),
                  if (items.isEmpty)
                    const EmptyView(
                      icon: Icons.inventory_2_outlined,
                      title: 'No linked products',
                      message: 'Select this supplier when editing a product.',
                    ),
                  for (final product in items) ...[
                    ProductCard(
                      product: product,
                      showCost: true,
                      onTap: () => context.push(Routes.product(product.id)),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
