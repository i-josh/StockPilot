import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../inventory/presentation/providers/inventory_providers.dart';
import '../../../inventory/presentation/widgets/movement_tile.dart';
import '../../../inventory/presentation/widgets/stock_adjustment_sheet.dart';
import '../../domain/entities/product.dart';
import '../providers/product_providers.dart';
import '../widgets/product_widgets.dart';

class ProductDetailScreen extends ConsumerWidget {
  const ProductDetailScreen({required this.productId, super.key});

  final String productId;

  Future<void> _archive(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Archive product?',
      message:
          '${product.name} will be hidden from your catalogue and cannot be sold. '
          'Sales history is kept.',
      confirmLabel: 'Archive',
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(productsControllerProvider).archive(product.id);
      if (!context.mounted) return;
      context.showSuccess('${product.name} archived');
      context.pop();
    } catch (error) {
      if (context.mounted) context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(productDetailProvider(productId));
    final result = detail.value;
    final product = result?.data;
    final canArchive = product != null && !result!.isFromCache;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product details'),
        actions: [
          if (product != null)
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push(Routes.productEdit(productId)),
            ),
          if (canArchive)
            IconButton(
              tooltip: 'Archive',
              icon: const Icon(Icons.archive_outlined),
              onPressed: () => _archive(context, ref, product),
            ),
        ],
      ),
      body: AsyncValueView(
        value: detail,
        onRetry: () => ref.invalidate(productDetailProvider(productId)),
        data: (result) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(productMovementsProvider(productId));
            ref.invalidate(productDetailProvider(productId));
            await ref.read(productDetailProvider(productId).future);
          },
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            children: [
              if (result.isFromCache)
                CachedDataBanner(lastSyncedAt: result.lastSyncedAt),
              _Header(product: result.data),
              const SizedBox(height: AppSpacing.lg),
              _StockCard(product: result.data, readOnly: result.isFromCache),
              const SizedBox(height: AppSpacing.lg),
              _DetailsCard(product: result.data),
              const SizedBox(height: AppSpacing.xxl),
              if (!result.isFromCache) _MovementsSection(productId: productId),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        ProductThumbnail(product: product, size: 76),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(product.name, style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('SKU ${product.sku}', style: textTheme.bodySmall),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: 6,
                children: [
                  StockBadge(product: product),
                  StatusBadge(
                    label: product.status.label,
                    tone: product.status == ProductStatus.active
                        ? BadgeTone.info
                        : BadgeTone.neutral,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StockCard extends ConsumerWidget {
  const _StockCard({required this.product, required this.readOnly});

  final Product product;
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyCodeProvider);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: AppColors.emeraldGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'In stock',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '${product.stockQuantity} ${product.unit}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Value at cost ${CurrencyFormatter.format(product.stockValue, currencyCode: currency)}'
            '  ·  Alert at ${product.lowStockThreshold}',
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
          if (!readOnly) ...[
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.emeraldDeep,
                minimumSize: const Size.fromHeight(44),
              ),
              onPressed: () => showStockAdjustmentSheet(context, product),
              icon: const Icon(Icons.swap_vert_rounded),
              label: const Text('Adjust stock'),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailsCard extends ConsumerWidget {
  const _DetailsCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyCodeProvider);
    String money(int value) =>
        CurrencyFormatter.format(value, currencyCode: currency);
    return AppCard(
      child: Column(
        children: [
          InfoRow(
            label: 'Selling price',
            value: money(product.sellingPrice),
            emphasize: true,
          ),
          InfoRow(label: 'Cost price', value: money(product.costPrice)),
          InfoRow(label: 'Margin per unit', value: money(product.unitMargin)),
          const Divider(height: AppSpacing.xl),
          InfoRow(
            label: 'Category',
            value: product.categoryName ?? 'Uncategorised',
          ),
          InfoRow(label: 'Supplier', value: product.supplierName ?? 'Not set'),
          InfoRow(label: 'Barcode', value: product.barcode ?? 'Not set'),
          InfoRow(label: 'Unit', value: product.unit),
          InfoRow(
            label: 'Last updated',
            value: DateFormatter.dateTime(product.updatedAt),
          ),
          if (product.description != null) ...[
            const Divider(height: AppSpacing.xl),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                product.description!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MovementsSection extends ConsumerWidget {
  const _MovementsSection({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movements = ref.watch(productMovementsProvider(productId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Stock history'),
        movements.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: LoadingView(),
          ),
          error: (error, _) => ErrorView(
            error: error,
            onRetry: () => ref.invalidate(productMovementsProvider(productId)),
          ),
          data: (items) => items.isEmpty
              ? const EmptyView(
                  icon: Icons.history_rounded,
                  title: 'No stock movements yet',
                )
              : AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            indent: AppSpacing.lg,
                            endIndent: AppSpacing.lg,
                          ),
                        MovementTile(movement: items[i], showProduct: false),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
