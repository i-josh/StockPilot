import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../providers/inventory_providers.dart';
import '../widgets/movement_tile.dart';

class MovementsScreen extends ConsumerWidget {
  const MovementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final movements = ref.watch(recentMovementsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Stock movements')),
      body: AsyncValueView(
        value: movements,
        onRetry: () => ref.invalidate(recentMovementsProvider),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyView(
              icon: Icons.history_rounded,
              title: 'No movements yet',
              message: 'Stock-ins, stock-outs and sales will appear here.',
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(recentMovementsProvider.future),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              children: [
                Text(
                  'Latest ${items.length} movements',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            indent: AppSpacing.lg,
                            endIndent: AppSpacing.lg,
                          ),
                        MovementTile(
                          movement: items[i],
                          onTap: () =>
                              context.push(Routes.product(items[i].productId)),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
