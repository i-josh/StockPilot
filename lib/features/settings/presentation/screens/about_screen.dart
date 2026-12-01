import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/networking/dio_client.dart';
import '../../../../core/services/connectivity_service.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../authentication/presentation/widgets/auth_scaffold.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backend = ref.watch(backendStatusProvider);
    final online = ref.watch(isOnlineProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        children: [
          const SizedBox(height: AppSpacing.lg),
          const Center(child: BrandMark(dark: true)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Inventory and retail management for growing shops.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.xxl),
          AppCard(
            child: Column(
              children: [
                const InfoRow(label: 'Version', value: AppConstants.appVersion),
                InfoRow(
                  label: 'Network',
                  value: switch (online) {
                    true => 'Connected',
                    false => 'Offline',
                    null => 'Checking…',
                  },
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Server',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                      backend.when(
                        loading: () => const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        error: (_, _) => const StatusBadge(
                          label: 'Unreachable',
                          tone: BadgeTone.danger,
                        ),
                        data: (status) => status == BackendStatus.reachable
                            ? const StatusBadge(
                                label: 'Reachable',
                                tone: BadgeTone.success,
                              )
                            : const StatusBadge(
                                label: 'Unreachable',
                                tone: BadgeTone.danger,
                              ),
                      ),
                      IconButton(
                        tooltip: 'Check again',
                        icon: const Icon(Icons.refresh_rounded, size: 20),
                        onPressed: () => ref.invalidate(backendStatusProvider),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppCard(
            child: Text(
              'This is an early version of StockPilot. Product data you have viewed is '
              'saved on this device for read-only offline access. Creating sales, editing '
              'products and adjusting stock require an internet connection.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
