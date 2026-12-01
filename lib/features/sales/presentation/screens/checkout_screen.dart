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
import '../../../../core/widgets/app_text_field.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../customers/presentation/providers/customer_providers.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/sale.dart';
import '../providers/sales_providers.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({super.key});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _received = TextEditingController();
  final _notes = TextEditingController();
  PaymentMethod _method = PaymentMethod.cash;
  String? _customerId;
  bool _submitting = false;

  @override
  void dispose() {
    _received.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final receivedText = _received.text.trim();
    final received = receivedText.isEmpty
        ? null
        : Money.parseInput(receivedText);
    if (receivedText.isNotEmpty && received == null) {
      context.showError('Enter a valid amount received');
      return;
    }
    setState(() => _submitting = true);
    try {
      final saleId = await ref
          .read(checkoutControllerProvider)
          .checkout(
            paymentMethod: _method,
            customerId: _customerId,
            amountReceived: received,
            notes: _notes.text.nullIfBlank,
          );
      if (!mounted) return;
      context.pushReplacement(Routes.checkoutSuccess(saleId));
    } on CartException catch (error) {
      if (mounted) context.showError(error.message);
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = ref.watch(cartProvider);
    final currency = ref.watch(currencyCodeProvider);
    final customers = ref.watch(customersProvider).value ?? const [];
    String money(int value) =>
        CurrencyFormatter.format(value, currencyCode: currency);

    return Scaffold(
      appBar: AppBar(title: const Text('Charge')),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: AppButton(
            label: 'Complete sale',
            icon: Icons.check_circle_outline_rounded,
            isLoading: _submitting,
            onPressed: cart.isEmpty ? null : _submit,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          _TotalDueCard(total: money(cart.total), itemCount: cart.itemCount),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Payment method',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (final method in PaymentMethod.values) ...[
                if (method != PaymentMethod.values.first)
                  const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _PaymentOption(
                    method: method,
                    selected: _method == method,
                    onTap: () => setState(() => _method = method),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Payments are recorded only. No card or transfer is processed.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xl),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String?>(
                  initialValue: _customerId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Customer',
                    prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
                  ),
                  items: [
                    const DropdownMenuItem(child: Text('Walk-in customer')),
                    for (final customer in customers)
                      DropdownMenuItem(
                        value: customer.id,
                        child: Text(customer.fullName),
                      ),
                  ],
                  onChanged: (value) => setState(() => _customerId = value),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (_method == PaymentMethod.cash) ...[
                  AppTextField(
                    controller: _received,
                    label: 'Amount received (optional)',
                    hint: Money.toInput(cart.total),
                    prefixIcon: Icons.payments_outlined,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                  ),
                  ListenableBuilder(
                    listenable: _received,
                    builder: (context, _) {
                      final received = Money.parseInput(_received.text);
                      if (received == null) return const SizedBox.shrink();
                      final change = cart.changeFor(received);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Text(
                          change == null
                              ? 'Amount received is less than the total'
                              : 'Change due: ${money(change)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: change == null
                                ? AppColors.danger
                                : AppColors.emeraldDeep,
                          ),
                        ),
                      );
                    },
                  ),
                ],
                AppTextField(
                  controller: _notes,
                  label: 'Notes (optional)',
                  prefixIcon: Icons.notes_rounded,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalDueCard extends StatelessWidget {
  const _TotalDueCard({required this.total, required this.itemCount});

  final String total;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 150,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.emeraldGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -50,
            top: -20,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            right: -20,
            bottom: -60,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Total amount due',
                  style: TextStyle(color: Colors.white70),
                ),
                const SizedBox(height: AppSpacing.sm),
                FittedBox(
                  child: Text(
                    total,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '$itemCount ${itemCount == 1 ? 'item' : 'items'}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final PaymentMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = method == PaymentMethod.cash
        ? Icons.payments_outlined
        : Icons.account_balance_outlined;
    return Material(
      color: selected ? AppColors.navy : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: selected ? AppColors.navy : AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Column(
            children: [
              Icon(
                icon,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                method.label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
