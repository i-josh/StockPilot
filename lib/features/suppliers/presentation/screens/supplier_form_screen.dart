import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/supplier.dart';
import '../providers/supplier_providers.dart';

class SupplierFormScreen extends ConsumerWidget {
  const SupplierFormScreen({super.key, this.supplierId});

  final String? supplierId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = supplierId;
    if (id == null) return const _SupplierForm();
    return ref
        .watch(supplierDetailProvider(id))
        .when(
          loading: () => const Scaffold(body: LoadingView()),
          error: (error, _) => Scaffold(
            appBar: AppBar(),
            body: ErrorView(
              error: error,
              onRetry: () => ref.invalidate(supplierDetailProvider(id)),
            ),
          ),
          data: (supplier) => _SupplierForm(supplier: supplier),
        );
  }
}

class _SupplierForm extends ConsumerStatefulWidget {
  const _SupplierForm({this.supplier});

  final Supplier? supplier;

  @override
  ConsumerState<_SupplierForm> createState() => _SupplierFormState();
}

class _SupplierFormState extends ConsumerState<_SupplierForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.supplier?.name);
  late final _contact = TextEditingController(
    text: widget.supplier?.contactPerson,
  );
  late final _phone = TextEditingController(text: widget.supplier?.phone);
  late final _email = TextEditingController(text: widget.supplier?.email);
  late final _address = TextEditingController(text: widget.supplier?.address);
  late final _notes = TextEditingController(text: widget.supplier?.notes);
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _contact, _phone, _email, _address, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final draft = SupplierDraft(
      name: _name.text.trim(),
      contactPerson: _contact.text.nullIfBlank,
      phone: _phone.text.nullIfBlank,
      email: _email.text.nullIfBlank,
      address: _address.text.nullIfBlank,
      notes: _notes.text.nullIfBlank,
    );
    final controller = ref.read(suppliersControllerProvider);
    try {
      final existing = widget.supplier;
      if (existing == null) {
        final supplier = await controller.create(draft);
        if (!mounted) return;
        context.showSuccess('Supplier added');
        context.pushReplacement(Routes.supplier(supplier.id));
      } else {
        await controller.update(existing.id, draft);
        if (!mounted) return;
        context.showSuccess('Supplier updated');
        context.pop();
      }
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.supplier == null ? 'New supplier' : 'Edit supplier'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            AppTextField(
              controller: _name,
              label: 'Supplier name',
              prefixIcon: Icons.business_outlined,
              textCapitalization: TextCapitalization.words,
              validator: (value) => Validators.required(value, field: 'Name'),
            ),
            AppTextField(
              controller: _contact,
              label: 'Contact person',
              prefixIcon: Icons.person_outline_rounded,
              textCapitalization: TextCapitalization.words,
            ),
            AppTextField(
              controller: _phone,
              label: 'Phone',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.optionalPhone,
            ),
            AppTextField(
              controller: _email,
              label: 'Email',
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.optionalEmail,
            ),
            AppTextField(
              controller: _address,
              label: 'Address',
              prefixIcon: Icons.place_outlined,
              maxLines: 2,
            ),
            AppTextField(controller: _notes, label: 'Notes', maxLines: 3),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Save supplier',
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
