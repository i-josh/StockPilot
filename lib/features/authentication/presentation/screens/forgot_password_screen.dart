import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../providers/session_providers.dart';
import '../widgets/auth_scaffold.dart';

/// Two-step password recovery using an e-mailed one-time code, which avoids
/// the need for deep links.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  bool _codeSent = false;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final controller = ref.read(authControllerProvider);
    try {
      if (!_codeSent) {
        await controller.requestPasswordReset(_email.text);
        if (!mounted) return;
        setState(() => _codeSent = true);
        context.showSuccess('We sent a reset code to ${_email.text.trim()}.');
      } else {
        await controller.resetPassword(_email.text, _code.text, _password.text);
        if (mounted) {
          context.showSuccess('Password updated. You are now signed in.');
        }
      }
    } catch (error) {
      if (mounted) context.showError(error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBack: true,
      title: 'Reset password',
      subtitle: _codeSent
          ? 'Enter the code from your email and choose a new password.'
          : 'We will email you a one-time code to reset your password.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _email,
              label: 'Email',
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              enabled: !_codeSent,
              validator: Validators.email,
            ),
            if (_codeSent) ...[
              AppTextField(
                controller: _code,
                label: 'Reset code',
                prefixIcon: Icons.pin_outlined,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) => Validators.required(value, field: 'Code'),
              ),
              PasswordField(
                controller: _password,
                label: 'New password',
                autofillHints: const [AutofillHints.newPassword],
                validator: Validators.password,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: _codeSent ? 'Update password' : 'Send reset code',
              isLoading: _loading,
              onPressed: _submit,
            ),
            if (_codeSent)
              TextButton(
                onPressed: _loading
                    ? null
                    : () => setState(() => _codeSent = false),
                child: const Text('Use a different email'),
              ),
          ],
        ),
      ),
    );
  }
}
