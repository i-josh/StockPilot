import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../domain/entities/sale.dart';
import '../providers/sales_providers.dart';
import '../widgets/sale_widgets.dart';

class SalesHistoryScreen extends ConsumerWidget {
  const SalesHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sales = ref.watch(salesHistoryProvider);
    final currency = ref.watch(currencyCodeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Sales history')),
      body: AsyncValueView(
        value: sales,
        onRetry: () => ref.invalidate(salesHistoryProvider),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyView(
              icon: Icons.receipt_long_outlined,
              title: 'No sales yet',
              message: 'Completed sales will appear here.',
            );
          }
          final groups = <DateTime, List<Sale>>{};
          for (final sale in items) {
            final local = sale.createdAt.toLocal();
            groups
                .putIfAbsent(
                  DateTime(local.year, local.month, local.day),
                  () => [],
                )
                .add(sale);
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(salesHistoryProvider.future),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              children: [
                Text(
                  'Showing the latest ${items.length} sales',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                for (final entry in groups.entries) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Text(
                        DateFormatter.date(entry.key),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const Spacer(),
                      Text(
                        CurrencyFormatter.format(
                          entry.value.fold(0, (sum, sale) => sum + sale.total),
                          currencyCode: currency,
                        ),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < entry.value.length; i++) ...[
                          if (i > 0)
                            const Divider(
                              indent: AppSpacing.lg,
                              endIndent: AppSpacing.lg,
                            ),
                          SaleTile(
                            sale: entry.value[i],
                            onTap: () =>
                                context.push(Routes.sale(entry.value[i].id)),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
