import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../products/domain/entities/product.dart';
import '../../../products/domain/product_filter.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../../products/presentation/widgets/product_widgets.dart';
import '../../domain/entities/cart.dart';
import '../providers/sales_providers.dart';

class SellScreen extends ConsumerStatefulWidget {
  const SellScreen({super.key});

  @override
  ConsumerState<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends ConsumerState<SellScreen> {
  String _query = '';

  void _add(Product product) {
    try {
      ref.read(cartProvider.notifier).add(product);
    } on CartException catch (error) {
      context.showError(error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final cart = ref.watch(cartProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('New sale'),
        actions: [
          IconButton(
            tooltip: 'Sales history',
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => context.push(Routes.sales),
          ),
        ],
      ),
      bottomNavigationBar: cart.isEmpty ? null : _CartBar(cart: cart),
      body: AsyncValueView(
        value: products,
        onRetry: () => ref.invalidate(productsProvider),
        data: (result) {
          if (result.isFromCache) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              child: Column(
                children: [
                  CachedDataBanner(lastSyncedAt: result.lastSyncedAt),
                  const Expanded(
                    child: EmptyView(
                      icon: Icons.wifi_off_rounded,
                      title: 'Sales need a connection',
                      message: 'Checkout validates stock on the server. Reconnect to record sales.',
                    ),
                  ),
                ],
              ),
            );
          }
          final active = result.data
              .where((p) => p.status == ProductStatus.active)
              .toList();
          final filtered = ProductFilter.apply(active, query: _query);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pagePadding,
                  AppSpacing.sm,
                  AppSpacing.pagePadding,
                  AppSpacing.md,
                ),
                child: SearchField(
                  hint: 'Search products to sell',
                  onChanged: (value) => setState(() => _query = value),
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? const EmptyView(
                        icon: Icons.search_off_rounded,
                        title: 'No products found',
                      )
                    : RefreshIndicator(
                        onRefresh: () => ref.refresh(productsProvider.future),
                        child: GridView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.pagePadding,
                            0,
                            AppSpacing.pagePadding,
                            AppSpacing.xxl,
                          ),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 220,
                                mainAxisExtent: 190,
                                crossAxisSpacing: AppSpacing.md,
                                mainAxisSpacing: AppSpacing.md,
                              ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final product = filtered[index];
                            return _SellTile(
                              product: product,
                              inCart: cart.quantityOf(product.id),
                              onTap: () => _add(product),
                            );
                          },
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SellTile extends ConsumerWidget {
  const _SellTile({
    required this.product,
    required this.inCart,
    required this.onTap,
  });

  final Product product;
  final int inCart;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyCodeProvider);
    final available = product.isSellable;
    final textTheme = Theme.of(context).textTheme;
    return Opacity(
      opacity: available ? 1 : 0.5,
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: BorderSide(
            color: inCart > 0 ? AppColors.emerald : AppColors.border,
            width: inCart > 0 ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: available ? onTap : null,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProductThumbnail(product: product, size: 48),
                    const Spacer(),
                    if (inCart > 0)
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: AppColors.emerald,
                        child: Text(
                          '$inCart',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  product.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                const Spacer(),
                Text(
                  CurrencyFormatter.format(
                    product.sellingPrice,
                    currencyCode: currency,
                  ),
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.emeraldDeep,
                  ),
                ),
                Text(
                  available
                      ? '${product.stockQuantity} ${product.unit} left'
                      : product.stockQuantity <= 0
                      ? 'Out of stock'
                      : 'Unavailable',
                  style: textTheme.bodySmall?.copyWith(
                    color: product.stockLevel == StockLevel.inStock
                        ? AppColors.textSecondary
                        : product.stockLevel.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CartBar extends ConsumerWidget {
  const _CartBar({required this.cart});

  final Cart cart;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyCodeProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.sm,
          AppSpacing.pagePadding,
          AppSpacing.md,
        ),
        child: FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.navy,
            minimumSize: const Size.fromHeight(58),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
            ),
          ),
          onPressed: () => context.push(Routes.cart),
          child: Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.emerald,
                child: Text(
                  '${cart.itemCount}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              const Text('View cart'),
              const Spacer(),
              Text(
                CurrencyFormatter.format(cart.total, currencyCode: currency),
              ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}
