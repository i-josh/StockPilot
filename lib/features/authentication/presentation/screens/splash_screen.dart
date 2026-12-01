import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/state_views.dart';
import '../providers/session_providers.dart';
import '../widgets/auth_scaffold.dart';

/// Shown while the signed-in user's business is being resolved.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final business = ref.watch(currentBusinessProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: business.hasError
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ErrorView(
                      error: business.error!,
                      onRetry: () =>
                          ref.read(currentBusinessProvider.notifier).reload(),
                    ),
                    TextButton(
                      onPressed: () =>
                          ref.read(authControllerProvider).signOut(),
                      child: const Text('Sign out'),
                    ),
                  ],
                )
              : const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BrandMark(dark: true),
                    SizedBox(height: AppSpacing.xxl),
                    SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
