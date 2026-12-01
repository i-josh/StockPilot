import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/contact_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../authentication/domain/entities/user_profile.dart';
import '../../../authentication/presentation/providers/session_providers.dart';

class UserProfileScreen extends ConsumerWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(currentProfileProvider);
    return profile.when(
      loading: () => const Scaffold(body: LoadingView()),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: error,
          onRetry: () => ref.invalidate(currentProfileProvider),
        ),
      ),
      data: (profile) => profile == null
          ? Scaffold(
              appBar: AppBar(),
              body: const EmptyView(title: 'Profile not found'),
            )
          : _ProfileForm(profile: profile),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.profile});

  final UserProfile profile;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.fullName);
  late final _phone = TextEditingController(text: widget.profile.phone);
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(currentProfileProvider.notifier)
          .save(
            widget.profile.copyWith(
              fullName: _name.text.trim(),
              phone: _phone.text.nullIfBlank,
            ),
          );
      if (!mounted) return;
      context.showSuccess('Profile updated');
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
      appBar: AppBar(title: const Text('My profile')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          children: [
            Center(
              child: ContactAvatar(name: widget.profile.fullName, radius: 40),
            ),
            const SizedBox(height: AppSpacing.xxl),
            AppTextField(
              controller: _name,
              label: 'Full name',
              prefixIcon: Icons.person_outline_rounded,
              textCapitalization: TextCapitalization.words,
              validator: (value) =>
                  Validators.required(value, field: 'Full name'),
            ),
            AppTextField(
              controller: _phone,
              label: 'Phone',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: Validators.optionalPhone,
            ),
            InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                helperText: 'Email changes are not supported in this version.',
              ),
              child: Text(widget.profile.email ?? ''),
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
