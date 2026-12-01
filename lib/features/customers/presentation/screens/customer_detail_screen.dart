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
import '../../../../core/widgets/contact_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../sales/presentation/providers/sales_providers.dart';
import '../../../sales/presentation/widgets/sale_widgets.dart';
import '../providers/customer_providers.dart';

class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({required this.customerId, super.key});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerDetailProvider(customerId));
    final sales = ref.watch(customerSalesProvider(customerId));
    final currency = ref.watch(currencyCodeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer'),
        actions: [
          if (customer.hasValue)
            IconButton(
              tooltip: 'Edit',
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push(Routes.customerEdit(customerId)),
            ),
        ],
      ),
      body: AsyncValueView(
        value: customer,
        onRetry: () => ref.invalidate(customerDetailProvider(customerId)),
        data: (customer) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(customerSalesProvider(customerId));
            ref.invalidate(customerDetailProvider(customerId));
            await ref.read(customerDetailProvider(customerId).future);
          },
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            children: [
              Center(
                child: ContactAvatar(
                  name: customer.fullName,
                  radius: 36,
                  color: AppColors.emeraldDark,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                customer.fullName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (customer.createdAt != null)
                Text(
                  'Customer since ${DateFormatter.date(customer.createdAt!)}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              const SizedBox(height: AppSpacing.xl),
              ContactDetailsCard(
                rows: [
                  (Icons.phone_outlined, customer.phone),
                  (Icons.mail_outline_rounded, customer.email),
                  (Icons.place_outlined, customer.address),
                  (Icons.notes_rounded, customer.notes),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
              sales.when(
                loading: () => const LoadingView(),
                error: (error, _) => ErrorView(
                  error: error,
                  onRetry: () =>
                      ref.invalidate(customerSalesProvider(customerId)),
                ),
                data: (items) {
                  final spent = items.fold<int>(
                    0,
                    (sum, sale) => sum + sale.total,
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: _StatTile(
                              label: 'Purchases',
                              value: '${items.length}',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: _StatTile(
                              label: 'Total spent',
                              value: CurrencyFormatter.format(
                                spent,
                                currencyCode: currency,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const SectionHeader(title: 'Purchase history'),
                      if (items.isEmpty)
                        const EmptyView(
                          icon: Icons.receipt_long_outlined,
                          title: 'No purchases yet',
                        )
                      else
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
                                SaleTile(
                                  sale: items[i],
                                  onTap: () =>
                                      context.push(Routes.sale(items[i].id)),
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(value, style: Theme.of(context).textTheme.titleLarge),
          ),
        ],
      ),
    );
  }
}
