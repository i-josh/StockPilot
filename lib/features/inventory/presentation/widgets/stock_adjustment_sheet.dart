import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../products/domain/entities/product.dart';
import '../../domain/entities/inventory_movement.dart';
import '../providers/inventory_providers.dart';

Future<void> showStockAdjustmentSheet(
  BuildContext context,
  Product product, {
  MovementType initialType = MovementType.stockIn,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) =>
        StockAdjustmentSheet(product: product, initialType: initialType),
  );
}

class StockAdjustmentSheet extends ConsumerStatefulWidget {
  const StockAdjustmentSheet({
    required this.product,
    super.key,
    this.initialType = MovementType.stockIn,
  });

  final Product product;
  final MovementType initialType;

  @override
  ConsumerState<StockAdjustmentSheet> createState() =>
      _StockAdjustmentSheetState();
}

class _StockAdjustmentSheetState extends ConsumerState<StockAdjustmentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _quantity = TextEditingController();
  final _notes = TextEditingController();
  late MovementType _type = widget.initialType;
  late String _reason = AdjustmentReasons.forType(_type).first;
  bool _decrease = false;
  bool _saving = false;

  @override
  void dispose() {
    _quantity.dispose();
    _notes.dispose();
    super.dispose();
  }

  int get _signedQuantity {
    final value = int.tryParse(_quantity.text) ?? 0;
    return switch (_type) {
      MovementType.stockIn => value,
      MovementType.stockOut => -value,
      _ => _decrease ? -value : value,
    };
  }

  int get _resultingStock => widget.product.stockQuantity + _signedQuantity;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final movement = await ref
          .read(inventoryControllerProvider)
          .adjust(
            productId: widget.product.id,
            type: _type,
            quantity: _type == MovementType.adjustment
                ? _signedQuantity
                : _signedQuantity.abs(),
            reason: _reason,
            notes: _notes.text.nullIfBlank,
          );
      if (!mounted) return;
      context.showSuccess(
        'Stock updated to ${movement.quantityAfter} ${widget.product.unit}',
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.pagePadding,
        0,
        AppSpacing.pagePadding,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Adjust stock', style: textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                '${widget.product.name} · ${widget.product.stockQuantity} ${widget.product.unit} in stock',
                style: textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.lg),
              SegmentedButton<MovementType>(
                segments: const [
                  ButtonSegment(
                    value: MovementType.stockIn,
                    label: Text('Stock in'),
                  ),
                  ButtonSegment(
                    value: MovementType.stockOut,
                    label: Text('Stock out'),
                  ),
                  ButtonSegment(
                    value: MovementType.adjustment,
                    label: Text('Adjust'),
                  ),
                ],
                selected: {_type},
                showSelectedIcon: false,
                onSelectionChanged: (selection) => setState(() {
                  _type = selection.first;
                  _reason = AdjustmentReasons.forType(_type).first;
                }),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_type == MovementType.adjustment)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Increase'),
                        icon: Icon(Icons.add),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Decrease'),
                        icon: Icon(Icons.remove),
                      ),
                    ],
                    selected: {_decrease},
                    onSelectionChanged: (selection) =>
                        setState(() => _decrease = selection.first),
                  ),
                ),
              AppTextField(
                controller: _quantity,
                label: 'Quantity',
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  final parsed = int.tryParse(value ?? '');
                  if (parsed == null || parsed <= 0) {
                    return 'Enter a quantity above zero';
                  }
                  if (_resultingStock < 0) return 'Stock cannot go below zero';
                  return null;
                },
                onFieldSubmitted: (_) => setState(() {}),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: DropdownButtonFormField<String>(
                  key: ValueKey(_type),
                  initialValue: _reason,
                  decoration: const InputDecoration(labelText: 'Reason'),
                  items: [
                    for (final reason in AdjustmentReasons.forType(_type))
                      DropdownMenuItem(value: reason, child: Text(reason)),
                  ],
                  onChanged: (value) =>
                      setState(() => _reason = value ?? _reason),
                ),
              ),
              AppTextField(
                controller: _notes,
                label: 'Notes (optional)',
                textCapitalization: TextCapitalization.sentences,
              ),
              ListenableBuilder(
                listenable: _quantity,
                builder: (context, _) => Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: _resultingStock < 0
                        ? AppColors.dangerSoft
                        : AppColors.emeraldSoft,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Text(
                    'New stock level: $_resultingStock ${widget.product.unit}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _resultingStock < 0
                          ? AppColors.danger
                          : AppColors.emeraldDeep,
                    ),
                  ),
                ),
              ),
              AppButton(
                label: 'Save movement',
                isLoading: _saving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
