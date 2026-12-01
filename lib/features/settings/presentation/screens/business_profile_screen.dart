import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../authentication/domain/entities/business.dart';
import '../../../authentication/presentation/providers/session_providers.dart';

class BusinessProfileScreen extends ConsumerWidget {
  const BusinessProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final business = ref.watch(currentBusinessProvider).value;
    if (business == null) return const Scaffold(body: LoadingView());
    return _BusinessForm(business: business);
  }
}

class _BusinessForm extends ConsumerStatefulWidget {
  const _BusinessForm({required this.business});

  final Business business;

  @override
  ConsumerState<_BusinessForm> createState() => _BusinessFormState();
}

class _BusinessFormState extends ConsumerState<_BusinessForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.business.name);
  late final _phone = TextEditingController(text: widget.business.phone);
  late final _email = TextEditingController(text: widget.business.email);
  late final _address = TextEditingController(text: widget.business.address);
  late String _currency = widget.business.currencyCode;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(currentBusinessProvider.notifier)
          .save(
            widget.business.copyWith(
              name: _name.text.trim(),
              phone: _phone.text.nullIfBlank,
              email: _email.text.nullIfBlank,
              address: _address.text.nullIfBlank,
              currencyCode: _currency,
            ),
          );
      if (!mounted) return;
      context.showSuccess('Business profile updated');
      context.pop();
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Business profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            AppTextField(
              controller: _name,
              label: 'Business name',
              prefixIcon: Icons.storefront_outlined,
              textCapitalization: TextCapitalization.words,
              validator: (value) =>
                  Validators.required(value, field: 'Business name'),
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
            DropdownButtonFormField<String>(
              initialValue: CurrencyFormatter.supported.containsKey(_currency)
                  ? _currency
                  : CurrencyFormatter.defaultCurrencyCode,
              decoration: const InputDecoration(
                labelText: 'Display currency',
                prefixIcon: Icon(Icons.payments_outlined, size: 20),
                helperText: 'Amounts are shown in this currency. No conversion is applied.',
              ),
              items: [
                for (final config in CurrencyFormatter.supported.values)
                  DropdownMenuItem(
                    value: config.code,
                    child: Text(
                      '${config.name} (${config.symbol} ${config.code})',
                    ),
                  ),
              ],
              onChanged: (value) =>
                  setState(() => _currency = value ?? _currency),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              label: 'Save changes',
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
