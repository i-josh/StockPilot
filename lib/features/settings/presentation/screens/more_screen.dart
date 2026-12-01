import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/contact_widgets.dart';
import '../../../authentication/presentation/providers/session_providers.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Sign out?',
      message: 'Saved product data will be removed from this device.',
      confirmLabel: 'Sign out',
      destructive: true,
    );
    if (!confirmed) return;
    try {
      await ref.read(authControllerProvider).signOut();
    } catch (error) {
      if (context.mounted) context.showError(error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final business = ref.watch(currentBusinessProvider).value;
    final profile = ref.watch(currentProfileProvider).value;
    final currency = CurrencyFormatter.configFor(business?.currencyCode);

    return Scaffold(
      appBar: AppBar(title: const Text('More')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.pagePadding,
          AppSpacing.sm,
          AppSpacing.pagePadding,
          AppSpacing.xxxl,
        ),
        children: [
          AppCard(
            onTap: () => context.push(Routes.userProfile),
            child: Row(
              children: [
                ContactAvatar(name: profile?.fullName ?? '?', radius: 26),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (profile?.fullName.isEmpty ?? true)
                            ? 'Your profile'
                            : profile!.fullName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        profile?.email ?? '',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _MenuGroup(
            title: 'Business',
            items: [
              _MenuItem(
                Icons.receipt_long_outlined,
                'Sales history',
                () => context.push(Routes.sales),
              ),
              _MenuItem(
                Icons.people_outline_rounded,
                'Customers',
                () => context.push(Routes.customers),
              ),
              _MenuItem(
                Icons.local_shipping_outlined,
                'Suppliers',
                () => context.push(Routes.suppliers),
              ),
              _MenuItem(
                Icons.category_outlined,
                'Categories',
                () => context.push(Routes.categories),
              ),
              _MenuItem(
                Icons.history_rounded,
                'Stock movements',
                () => context.push(Routes.inventoryMovements),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          _MenuGroup(
            title: 'Settings',
            items: [
              _MenuItem(
                Icons.storefront_outlined,
                'Business profile',
                () => context.push(Routes.businessProfile),
                trailing: business?.name,
              ),
              _MenuItem(
                Icons.payments_outlined,
                'Currency',
                null,
                trailing: '${currency.symbol} ${currency.code}',
              ),
              _MenuItem(
                Icons.info_outline_rounded,
                'About StockPilot',
                () => context.push(Routes.about),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger),
            onPressed: () => _signOut(context, ref),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  const _MenuItem(this.icon, this.label, this.onTap, {this.trailing});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final String? trailing;
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.title, required this.items});

  final String title;
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.xs,
            bottom: AppSpacing.sm,
          ),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: AppColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const Divider(indent: 64),
                ListTile(
                  onTap: items[i].onTap,
                  leading: IconBadge(icon: items[i].icon, size: 36),
                  title: Text(items[i].label),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (items[i].trailing != null)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 140),
                          child: Text(
                            items[i].trailing!,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      if (items[i].onTap != null)
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textMuted,
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
