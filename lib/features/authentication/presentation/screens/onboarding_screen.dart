import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../providers/session_providers.dart';
import '../widgets/auth_scaffold.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref
          .read(currentBusinessProvider.notifier)
          .create(
            name: _name.text.trim(),
            phone: _phone.text.nullIfBlank,
            email: _email.text.nullIfBlank,
            address: _address.text.nullIfBlank,
          );
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Set up your business',
      subtitle: 'Tell us about your shop. You can change these details later.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _name,
              label: 'Business name',
              prefixIcon: Icons.storefront_outlined,
              textCapitalization: TextCapitalization.words,
              validator: (value) {
                final error = Validators.required(
                  value,
                  field: 'Business name',
                );
                if (error != null) return error;
                return value!.trim().length < 2
                    ? 'Use at least 2 characters'
                    : null;
              },
            ),
            AppTextField(
              controller: _phone,
              label: 'Business phone (optional)',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.optionalPhone,
            ),
            AppTextField(
              controller: _email,
              label: 'Business email (optional)',
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.optionalEmail,
            ),
            AppTextField(
              controller: _address,
              label: 'Address (optional)',
              prefixIcon: Icons.place_outlined,
              maxLines: 2,
            ),
            const InputDecorator(
              decoration: InputDecoration(
                labelText: 'Currency',
                prefixIcon: Icon(Icons.payments_outlined, size: 20),
                helperText: 'Additional currencies will be supported later.',
              ),
              child: Text('Nigerian Naira (₦ NGN)'),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppButton(
              label: 'Create business',
              isLoading: _loading,
              onPressed: _submit,
            ),
            TextButton(
              onPressed: _loading
                  ? null
                  : () => ref.read(authControllerProvider).signOut(),
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    );
  }
}
