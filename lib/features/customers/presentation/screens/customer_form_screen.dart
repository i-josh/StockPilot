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
import '../../domain/entities/customer.dart';
import '../providers/customer_providers.dart';

class CustomerFormScreen extends ConsumerWidget {
  const CustomerFormScreen({super.key, this.customerId});

  final String? customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = customerId;
    if (id == null) return const _CustomerForm();
    return ref
        .watch(customerDetailProvider(id))
        .when(
          loading: () => const Scaffold(body: LoadingView()),
          error: (error, _) => Scaffold(
            appBar: AppBar(),
            body: ErrorView(
              error: error,
              onRetry: () => ref.invalidate(customerDetailProvider(id)),
            ),
          ),
          data: (customer) => _CustomerForm(customer: customer),
        );
  }
}

class _CustomerForm extends ConsumerStatefulWidget {
  const _CustomerForm({this.customer});

  final Customer? customer;

  @override
  ConsumerState<_CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends ConsumerState<_CustomerForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.customer?.fullName);
  late final _phone = TextEditingController(text: widget.customer?.phone);
  late final _email = TextEditingController(text: widget.customer?.email);
  late final _address = TextEditingController(text: widget.customer?.address);
  late final _notes = TextEditingController(text: widget.customer?.notes);
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _address, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final draft = CustomerDraft(
      fullName: _name.text.trim(),
      phone: _phone.text.nullIfBlank,
      email: _email.text.nullIfBlank,
      address: _address.text.nullIfBlank,
      notes: _notes.text.nullIfBlank,
    );
    final controller = ref.read(customersControllerProvider);
    try {
      final existing = widget.customer;
      if (existing == null) {
        final customer = await controller.create(draft);
        if (!mounted) return;
        context.showSuccess('Customer added');
        context.pushReplacement(Routes.customer(customer.id));
      } else {
        await controller.update(existing.id, draft);
        if (!mounted) return;
        context.showSuccess('Customer updated');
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
        title: Text(widget.customer == null ? 'New customer' : 'Edit customer'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            AppTextField(
              controller: _name,
              label: 'Full name',
              prefixIcon: Icons.person_outline_rounded,
              textCapitalization: TextCapitalization.words,
              validator: (value) => Validators.required(value, field: 'Name'),
            ),
            AppTextField(
              controller: _phone,
              label: 'Phone number',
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
              label: 'Save customer',
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
