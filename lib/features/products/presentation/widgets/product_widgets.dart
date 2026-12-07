import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/providers.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../domain/entities/product.dart';
import '../providers/product_providers.dart';

final cachedProductProvider = StreamProvider.autoDispose
    .family<CachedProduct?, String>((ref, id) {
      final db = ref.watch(appDatabaseProvider);
      return (db.select(
        db.cachedProducts,
      )..where((t) => t.id.equals(id))).watchSingleOrNull();
    });

enum SyncStatus { none, pending, synced, failed }

/// Remembers products that were pending, so they show as synced afterwards.
final syncStatusProvider = StreamProvider.family<SyncStatus, String>((
  ref,
  id,
) async* {
  final db = ref.watch(appDatabaseProvider);
  final query = db.select(db.cachedProducts)..where((t) => t.id.equals(id));
  var wasPending = false;
  await for (final row in query.watchSingleOrNull()) {
    if (row == null || !row.pendingSync) {
      yield wasPending ? SyncStatus.synced : SyncStatus.none;
    } else {
      wasPending = true;
      yield row.syncError == null ? SyncStatus.pending : SyncStatus.failed;
    }
  }
});

class SyncBadge extends ConsumerWidget {
  const SyncBadge({required this.productId, super.key});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(syncStatusProvider(productId)).value;
    final syncing = ref.watch(isSyncingProvider);
    return switch (status) {
      SyncStatus.pending => StatusBadge(
        label: syncing ? 'Syncing...' : 'Pending sync',
        tone: BadgeTone.info,
      ),
      SyncStatus.synced => const StatusBadge(
        label: 'Synced',
        tone: BadgeTone.success,
      ),
      SyncStatus.failed => const StatusBadge(
        label: 'Sync failed',
        tone: BadgeTone.danger,
      ),
      _ => const SizedBox.shrink(),
    };
  }
}

extension StockLevelStyle on StockLevel {
  Color get color => switch (this) {
    StockLevel.inStock => AppColors.emerald,
    StockLevel.low => AppColors.warning,
    StockLevel.out => AppColors.danger,
  };

  Color get softColor => switch (this) {
    StockLevel.inStock => AppColors.emeraldSoft,
    StockLevel.low => AppColors.warningSoft,
    StockLevel.out => AppColors.dangerSoft,
  };

  BadgeTone get tone => switch (this) {
    StockLevel.inStock => BadgeTone.success,
    StockLevel.low => BadgeTone.warning,
    StockLevel.out => BadgeTone.danger,
  };
}

class StockBadge extends StatelessWidget {
  const StockBadge({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final level = product.stockLevel;
    return StatusBadge(
      tone: level.tone,
      icon: switch (level) {
        StockLevel.inStock => Icons.check_circle_rounded,
        StockLevel.low => Icons.warning_rounded,
        StockLevel.out => Icons.cancel_rounded,
      },
      label: level == StockLevel.out
          ? 'Out of stock'
          : '${product.stockQuantity} ${product.unit}',
    );
  }
}

class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({required this.product, super.key, this.size = 52});

  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    final level = product.stockLevel;
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: level.softColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Icon(
        Icons.inventory_2_outlined,
        color: level.color,
        size: size * 0.45,
      ),
    );
    final url = product.imageUrl;
    if (url == null) return fallback;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

class ProductCard extends ConsumerWidget {
  const ProductCard({
    required this.product,
    super.key,
    this.onTap,
    this.trailing,
    this.showCost = false,
  });

  final Product product;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool showCost;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyCodeProvider);
    final textTheme = Theme.of(context).textTheme;
    final price = showCost ? product.costPrice : product.sellingPrice;
    return AppCard(
      onTap: onTap,
      accentColor: product.stockLevel.color,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          ProductThumbnail(product: product),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    StatusBadge(label: product.categoryName ?? 'Uncategorised'),
                    SyncBadge(productId: product.id),
                    if (product.status == ProductStatus.inactive)
                      const StatusBadge(
                        label: 'Inactive',
                        tone: BadgeTone.info,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          trailing ??
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StockBadge(product: product),
                  const SizedBox(height: 6),
                  Text(
                    '${CurrencyFormatter.format(price, currencyCode: currency)} / ${product.unit}',
                    style: textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}
