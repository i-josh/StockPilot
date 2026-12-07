import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/money.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../suppliers/presentation/providers/supplier_providers.dart';
import '../../domain/entities/product.dart';
import '../providers/product_providers.dart';
import '../widgets/product_widgets.dart';

/// Loads the product (when editing) before showing the form.
class ProductFormScreen extends ConsumerWidget {
  const ProductFormScreen({super.key, this.productId});

  final String? productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = productId;
    if (id == null) return const _ProductForm();
    final detail = ref.watch(productDetailProvider(id));
    return detail.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: error,
          onRetry: () => ref.invalidate(productDetailProvider(id)),
        ),
      ),
      data: (result) => _ProductForm(product: result.data),
    );
  }
}

class _ProductForm extends ConsumerStatefulWidget {
  const _ProductForm({this.product});

  final Product? product;

  @override
  ConsumerState<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<_ProductForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product?.name);
  late final _sku = TextEditingController(text: widget.product?.sku);
  late final _barcode = TextEditingController(text: widget.product?.barcode);
  late final _description = TextEditingController(
    text: widget.product?.description,
  );
  late final _unit = TextEditingController(text: widget.product?.unit ?? 'pcs');
  late final _cost = TextEditingController(
    text: widget.product == null
        ? ''
        : Money.toInput(widget.product!.costPrice),
  );
  late final _price = TextEditingController(
    text: widget.product == null
        ? ''
        : Money.toInput(widget.product!.sellingPrice),
  );
  late final _threshold = TextEditingController(
    text: (widget.product?.lowStockThreshold ?? 5).toString(),
  );
  final _openingStock = TextEditingController(text: '0');

  late String? _categoryId = widget.product?.categoryId;
  late String? _supplierId = widget.product?.supplierId;
  late ProductStatus _status = widget.product?.status ?? ProductStatus.active;
  XFile? _image;
  bool _saving = false;

  bool get _isEditing => widget.product != null;

  @override
  void dispose() {
    for (final controller in [
      _name,
      _sku,
      _barcode,
      _description,
      _unit,
      _cost,
      _price,
      _threshold,
      _openingStock,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: AppConstants.maxImageDimension,
        maxHeight: AppConstants.maxImageDimension,
        imageQuality: 85,
      );
      if (file != null) setState(() => _image = file);
    } catch (error) {
      if (mounted) context.showError(error);
    }
  }

  Future<ProductImageUpload?> _readImage() async {
    final file = _image;
    if (file == null) return null;
    final name = file.name.toLowerCase();
    final extension = name.endsWith('.png')
        ? 'png'
        : name.endsWith('.webp')
        ? 'webp'
        : 'jpg';
    return ProductImageUpload(
      bytes: await file.readAsBytes(),
      extension: extension,
      mimeType: extension == 'jpg' ? 'image/jpeg' : 'image/$extension',
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final cost = Money.parseInput(_cost.text)!;
    final price = Money.parseInput(_price.text)!;
    if (price < cost) {
      final proceed = await showConfirmSellingBelowCost();
      if (!proceed) return;
    }
    setState(() => _saving = true);
    final draft = ProductDraft(
      name: _name.text.trim(),
      sku: _sku.text.trim().toUpperCase(),
      barcode: _barcode.text.nullIfBlank,
      description: _description.text.nullIfBlank,
      categoryId: _categoryId,
      supplierId: _supplierId,
      unit: _unit.text.trim().isEmpty ? 'pcs' : _unit.text.trim(),
      costPrice: cost,
      sellingPrice: price,
      lowStockThreshold: int.parse(_threshold.text.trim()),
      status: _status,
      openingStock: _isEditing ? 0 : int.parse(_openingStock.text.trim()),
    );
    try {
      final image = await _readImage();
      final controller = ref.read(productsControllerProvider);
      if (_isEditing) {
        await controller.update(widget.product!.id, draft, image: image);
        if (!mounted) return;
        context.showSuccess('Product updated');
        context.pop();
      } else {
        final product = await controller.create(draft, image: image);
        if (!mounted) return;
        context.showSuccess('${product.name} added');
        context.pushReplacement(Routes.product(product.id));
      }
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<bool> showConfirmSellingBelowCost() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Selling below cost'),
        content: const Text(
          'The selling price is lower than the cost price. Save anyway?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Review'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final syncError = _isEditing
        ? ref.watch(cachedProductProvider(widget.product!.id)).value?.syncError
        : null;
    final categories = ref.watch(categoriesProvider).value?.data ?? const [];
    final suppliers = ref.watch(suppliersProvider).value ?? const [];
    final moneyFormatter = [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
    ];
    final digitsOnly = [FilteringTextInputFormatter.digitsOnly];

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit product' : 'New product')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            if (syncError != null)
              Text(
                '$syncError Review and save again.',
                style: const TextStyle(color: AppColors.danger),
              ),
            _ImagePickerField(
              image: _image,
              existingUrl: widget.product?.imageUrl,
              onPick: _pickImage,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppTextField(
              controller: _name,
              label: 'Product name',
              textCapitalization: TextCapitalization.words,
              validator: (value) => Validators.required(value, field: 'Name'),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _sku,
                    label: 'SKU',
                    textCapitalization: TextCapitalization.characters,
                    validator: (value) =>
                        Validators.required(value, field: 'SKU'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    controller: _barcode,
                    label: 'Barcode (optional)',
                    keyboardType: TextInputType.number,
                    inputFormatters: digitsOnly,
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: DropdownButtonFormField<String?>(
                initialValue: categories.any((c) => c.id == _categoryId)
                    ? _categoryId
                    : null,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  const DropdownMenuItem(child: Text('Uncategorised')),
                  for (final category in categories)
                    DropdownMenuItem(
                      value: category.id,
                      child: Text(category.name),
                    ),
                ],
                onChanged: (value) => setState(() => _categoryId = value),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: DropdownButtonFormField<String?>(
                initialValue: suppliers.any((s) => s.id == _supplierId)
                    ? _supplierId
                    : null,
                decoration: const InputDecoration(labelText: 'Supplier'),
                items: [
                  const DropdownMenuItem(child: Text('No supplier')),
                  for (final supplier in suppliers)
                    DropdownMenuItem(
                      value: supplier.id,
                      child: Text(supplier.name),
                    ),
                ],
                onChanged: (value) => setState(() => _supplierId = value),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _cost,
                    label: 'Cost price',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: moneyFormatter,
                    validator: (value) =>
                        Validators.money(value, field: 'Cost price'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    controller: _price,
                    label: 'Selling price',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: moneyFormatter,
                    validator: (value) =>
                        Validators.money(value, field: 'Selling price'),
                  ),
                ),
              ],
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!_isEditing) ...[
                  Expanded(
                    child: AppTextField(
                      controller: _openingStock,
                      label: 'Opening stock',
                      keyboardType: TextInputType.number,
                      inputFormatters: digitsOnly,
                      validator: (value) =>
                          Validators.wholeNumber(value, field: 'Opening stock'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: AppTextField(
                    controller: _threshold,
                    label: 'Low-stock alert',
                    keyboardType: TextInputType.number,
                    inputFormatters: digitsOnly,
                    validator: (value) =>
                        Validators.wholeNumber(value, field: 'Threshold'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(controller: _unit, label: 'Unit'),
                ),
              ],
            ),
            if (_isEditing)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  'Stock quantity is changed from the product page using "Adjust stock".',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            AppTextField(
              controller: _description,
              label: 'Description (optional)',
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Available for sale'),
              subtitle: const Text(
                'Inactive products are hidden from checkout',
              ),
              value: _status == ProductStatus.active,
              onChanged: (value) => setState(
                () => _status = value
                    ? ProductStatus.active
                    : ProductStatus.inactive,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: _isEditing ? 'Save changes' : 'Create product',
              isLoading: _saving,
              onPressed: _save,
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }
}

class _ImagePickerField extends StatelessWidget {
  const _ImagePickerField({
    required this.image,
    required this.existingUrl,
    required this.onPick,
  });

  final XFile? image;
  final String? existingUrl;
  final ValueChanged<ImageSource> onPick;

  void _choose(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from gallery'),
              onTap: () {
                Navigator.pop(context);
                onPick(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Take a photo'),
              onTap: () {
                Navigator.pop(context);
                onPick(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final selected = image;
    Widget preview;
    if (selected != null) {
      preview = FutureBuilder(
        future: selected.readAsBytes(),
        builder: (context, snapshot) => snapshot.hasData
            ? Image.memory(snapshot.data!, fit: BoxFit.cover)
            : const LoadingView(),
      );
    } else if (existingUrl != null) {
      preview = Image.network(
        existingUrl!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const _ImagePlaceholder(),
      );
    } else {
      preview = const _ImagePlaceholder();
    }

    return Center(
      child: InkWell(
        onTap: () => _choose(context),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: Container(
          width: 132,
          height: 132,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.emeraldSoft,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(color: AppColors.border),
          ),
          child: preview,
        ),
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_a_photo_outlined,
          color: AppColors.emeraldDark,
          size: 32,
        ),
        SizedBox(height: AppSpacing.sm),
        Text(
          'Add photo',
          style: TextStyle(
            color: AppColors.emeraldDark,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
