import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/domain/product_filter.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../../products/presentation/widgets/product_widgets.dart';
import '../widgets/stock_adjustment_sheet.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  String _query = '';
  StockFilter _filter = StockFilter.all;

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            tooltip: 'Movement history',
            icon: const Icon(Icons.history_rounded),
            onPressed: () => context.push(Routes.inventoryMovements),
          ),
        ],
      ),
      body: AsyncValueView(
        value: products,
        onRetry: () => ref.invalidate(productsProvider),
        data: (result) {
          final all = result.data;
          final filtered = ProductFilter.apply(
            all,
            query: _query,
            stock: _filter,
          );
          return RefreshIndicator(
            onRefresh: () => ref.refresh(productsProvider.future),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                AppSpacing.sm,
                AppSpacing.pagePadding,
                AppSpacing.xxxl,
              ),
              children: [
                if (result.isFromCache)
                  CachedDataBanner(lastSyncedAt: result.lastSyncedAt),
                _StockSummaryCard(products: all),
                const SizedBox(height: AppSpacing.lg),
                SearchField(
                  hint: 'Search items, categories...',
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: AppSpacing.md),
                SegmentedButton<StockFilter>(
                  segments: const [
                    ButtonSegment(value: StockFilter.all, label: Text('All')),
                    ButtonSegment(value: StockFilter.low, label: Text('Low')),
                    ButtonSegment(value: StockFilter.out, label: Text('Out')),
                  ],
                  selected: {_filter},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) =>
                      setState(() => _filter = selection.first),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: 'Stock levels', count: filtered.length),
                if (filtered.isEmpty)
                  const EmptyView(
                    icon: Icons.inventory_outlined,
                    title: 'Nothing to show',
                    message: 'No products match this filter.',
                  )
                else
                  for (final product in filtered) ...[
                    ProductCard(
                      product: product,
                      showCost: true,
                      onTap: () => context.push(Routes.product(product.id)),
                    ),
                    if (!result.isFromCache)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () =>
                              showStockAdjustmentSheet(context, product),
                          icon: const Icon(Icons.swap_vert_rounded, size: 18),
                          label: const Text('Adjust'),
                        ),
                      )
                    else
                      const SizedBox(height: AppSpacing.md),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StockSummaryCard extends ConsumerWidget {
  const _StockSummaryCard({required this.products});

  final List<Product> products;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyCodeProvider);
    final value = products.fold<int>(
      0,
      (sum, product) => sum + product.stockValue,
    );
    final attention = products
        .where((p) => p.stockLevel != StockLevel.inStock)
        .length;
    final inStockPercent = products.isEmpty
        ? 0
        : (products.where((p) => p.stockQuantity > 0).length *
                  100 /
                  products.length)
              .round();

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.emeraldGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppColors.emeraldDeep.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -40,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Total stock value',
                        style: TextStyle(color: Colors.white70, fontSize: 15),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusMd,
                        ),
                      ),
                      child: const Icon(
                        Icons.storefront_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    CurrencyFormatter.format(value, currencyCode: currency),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Divider(color: Colors.white.withValues(alpha: 0.2)),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    _SummaryStat(
                      icon: Icons.inventory_2_outlined,
                      value: '${products.length}',
                      label: 'Total items',
                    ),
                    _SummaryStat(
                      icon: Icons.warning_amber_rounded,
                      value: '$attention',
                      label: 'Low / out',
                      highlight: attention > 0,
                    ),
                    _SummaryStat(
                      icon: Icons.trending_up_rounded,
                      value: '$inStockPercent%',
                      label: 'In stock',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.icon,
    required this.value,
    required this.label,
    this.highlight = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: highlight
                  ? const Color(0xFFFDE68A)
                  : Colors.white.withValues(alpha: 0.15),
            ),
            child: Icon(
              icon,
              size: 16,
              color: highlight ? AppColors.warning : Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: highlight ? const Color(0xFFFDE68A) : Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
