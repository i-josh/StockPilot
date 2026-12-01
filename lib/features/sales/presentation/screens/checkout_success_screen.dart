import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../providers/sales_providers.dart';

class CheckoutSuccessScreen extends ConsumerWidget {
  const CheckoutSuccessScreen({required this.saleId, super.key});

  final String saleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sale = ref.watch(saleDetailProvider(saleId)).value;
    final currency = ref.watch(currencyCodeProvider);
    final textTheme = Theme.of(context).textTheme;
    final change = sale?.change;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            children: [
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.emerald.withValues(alpha: 0.12),
                ),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.emerald.withValues(alpha: 0.2),
                  ),
                  child: const CircleAvatar(
                    radius: 48,
                    backgroundColor: AppColors.emerald,
                    child: Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 56,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text('Sale completed', style: textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                sale == null
                    ? 'Stock has been updated.'
                    : '${sale.reference} · ${CurrencyFormatter.format(sale.total, currencyCode: currency)}'
                          ' via ${sale.paymentMethod.label.toLowerCase()}',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              if (change != null && change > 0) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Change due: ${CurrencyFormatter.format(change, currencyCode: currency)}',
                  style: textTheme.titleMedium?.copyWith(
                    color: AppColors.emeraldDeep,
                  ),
                ),
              ],
              const Spacer(),
              FilledButton.icon(
                onPressed: () => context.pushReplacement(Routes.sale(saleId)),
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('View receipt'),
              ),
              const SizedBox(height: AppSpacing.md),
              OutlinedButton(
                onPressed: () => context.go(Routes.sell),
                child: const Text('New sale'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
