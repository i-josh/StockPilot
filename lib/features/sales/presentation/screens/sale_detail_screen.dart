import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../providers/sales_providers.dart';

class SaleDetailScreen extends ConsumerWidget {
  const SaleDetailScreen({required this.saleId, super.key});

  final String saleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sale = ref.watch(saleDetailProvider(saleId));
    final currency = ref.watch(currencyCodeProvider);
    final business = ref.watch(currentBusinessProvider).value;
    String money(int value) =>
        CurrencyFormatter.format(value, currencyCode: currency);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Sale details')),
      body: AsyncValueView(
        value: sale,
        onRetry: () => ref.invalidate(saleDetailProvider(saleId)),
        data: (sale) => ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  Text(business?.name ?? '', style: textTheme.titleMedium),
                  if (business?.address != null)
                    Text(
                      business!.address!,
                      style: textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(money(sale.total), style: textTheme.headlineMedium),
                  const SizedBox(height: AppSpacing.sm),
                  StatusBadge(
                    label: 'Paid · ${sale.paymentMethod.label}',
                    tone: BadgeTone.success,
                    icon: Icons.check_circle_rounded,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Divider(),
                  const SizedBox(height: AppSpacing.sm),
                  InfoRow(label: 'Reference', value: sale.reference),
                  InfoRow(
                    label: 'Date',
                    value: DateFormatter.dateTime(sale.createdAt),
                  ),
                  if (sale.customerId != null)
                    InkWell(
                      onTap: () =>
                          context.push(Routes.customer(sale.customerId!)),
                      child: InfoRow(
                        label: 'Customer',
                        value: sale.customerName ?? 'Customer',
                      ),
                    )
                  else
                    const InfoRow(label: 'Customer', value: 'Walk-in customer'),
                  if (sale.notes != null)
                    InfoRow(label: 'Notes', value: sale.notes!),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(title: 'Items'),
            AppCard(
              child: Column(
                children: [
                  for (final item in sale.items)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.productName,
                                  style: textTheme.titleSmall,
                                ),
                                Text(
                                  '${item.quantity} × ${money(item.unitPrice)}',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            money(item.lineTotal),
                            style: textTheme.titleSmall,
                          ),
                        ],
                      ),
                    ),
                  const Divider(height: AppSpacing.xl),
                  InfoRow(label: 'Subtotal', value: money(sale.subtotal)),
                  if (sale.discount > 0)
                    InfoRow(
                      label: 'Discount',
                      value: '- ${money(sale.discount)}',
                    ),
                  InfoRow(
                    label: 'Total',
                    value: money(sale.total),
                    emphasize: true,
                  ),
                  if (sale.amountReceived != null) ...[
                    InfoRow(
                      label: 'Amount received',
                      value: money(sale.amountReceived!),
                    ),
                    InfoRow(label: 'Change', value: money(sale.change ?? 0)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Refunds and reversals are not yet supported.',
              textAlign: TextAlign.center,
              style: textTheme.bodySmall?.copyWith(color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}
