import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../products/presentation/widgets/product_widgets.dart';
import '../../domain/entities/cart.dart';
import '../providers/sales_providers.dart';
import '../widgets/sale_widgets.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  void _guard(BuildContext context, VoidCallback action) {
    try {
      action();
    } on CartException catch (error) {
      context.showError(error.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final notifier = ref.read(cartProvider.notifier);
    final currency = ref.watch(currencyCodeProvider);
    String money(int value) =>
        CurrencyFormatter.format(value, currencyCode: currency);

    return Scaffold(
      appBar: AppBar(
        title: Text('Cart (${cart.itemCount})'),
        actions: [
          if (!cart.isEmpty)
            TextButton(
              onPressed: () async {
                final confirmed = await showConfirmDialog(
                  context,
                  title: 'Clear cart?',
                  message: 'All items will be removed from this sale.',
                  confirmLabel: 'Clear',
                  destructive: true,
                );
                if (confirmed) notifier.clear();
              },
              child: const Text('Clear'),
            ),
        ],
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.pagePadding),
                child: AppButton(
                  label: 'Charge ${money(cart.total)}',
                  icon: Icons.point_of_sale_rounded,
                  onPressed: () => context.push(Routes.checkout),
                ),
              ),
            ),
      body: cart.isEmpty
          ? EmptyView(
              icon: Icons.shopping_cart_outlined,
              title: 'Your cart is empty',
              message: 'Add products from the sell screen.',
              action: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(160, 44),
                ),
                onPressed: () => context.pop(),
                child: const Text('Browse products'),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              children: [
                for (final item in cart.items) ...[
                  AppCard(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        ProductThumbnail(product: item.product, size: 64),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.product.name,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                    ),
                                  ),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    tooltip: 'Remove',
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: AppColors.danger,
                                    ),
                                    onPressed: () =>
                                        notifier.remove(item.product.id),
                                  ),
                                ],
                              ),
                              Text(
                                '${money(item.product.sellingPrice)} each',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  Text(
                                    money(item.lineTotal),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  const Spacer(),
                                  QuantityStepper(
                                    quantity: item.quantity,
                                    onIncrement: () => _guard(
                                      context,
                                      () => notifier.increment(item.product.id),
                                    ),
                                    onDecrement: () =>
                                        notifier.decrement(item.product.id),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                const SizedBox(height: AppSpacing.sm),
                AppCard(
                  child: Column(
                    children: [
                      InfoRow(label: 'Subtotal', value: money(cart.subtotal)),
                      InkWell(
                        onTap: () => _editDiscount(context, ref, cart),
                        child: Row(
                          children: [
                            Expanded(
                              child: InfoRow(
                                label: 'Discount',
                                value: cart.discount == 0
                                    ? 'Add'
                                    : '- ${money(cart.discount)}',
                              ),
                            ),
                            const Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: AppColors.textMuted,
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: AppSpacing.xl),
                      InfoRow(
                        label: 'Total',
                        value: money(cart.total),
                        emphasize: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _editDiscount(
    BuildContext context,
    WidgetRef ref,
    Cart cart,
  ) async {
    final controller = TextEditingController(
      text: cart.discount == 0 ? '' : Money.toInput(cart.discount),
    );
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discount amount'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
          ],
          decoration: const InputDecoration(hintText: '0'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value == null || !context.mounted) return;
    final discount = value.trim().isEmpty ? 0 : Money.parseInput(value);
    if (discount == null) {
      context.showError('Enter a valid amount');
      return;
    }
    _guard(
      context,
      () => ref.read(cartProvider.notifier).setDiscount(discount),
    );
  }
}
