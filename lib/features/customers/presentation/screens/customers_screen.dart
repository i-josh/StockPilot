import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/contact_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/customer.dart';
import '../providers/customer_providers.dart';

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final customers = ref.watch(customersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.customerNew),
        icon: const Icon(Icons.person_add_alt_rounded),
        label: const Text('Add customer'),
      ),
      body: AsyncValueView(
        value: customers,
        onRetry: () => ref.invalidate(customersProvider),
        data: (items) {
          final filtered = items.search(_query);
          return RefreshIndicator(
            onRefresh: () => ref.refresh(customersProvider.future),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                AppSpacing.sm,
                AppSpacing.pagePadding,
                96,
              ),
              children: [
                SearchField(
                  hint: 'Search by name, phone or email',
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: 'Customers', count: filtered.length),
                if (filtered.isEmpty)
                  EmptyView(
                    icon: Icons.people_outline_rounded,
                    title: items.isEmpty ? 'No customers yet' : 'No matches',
                    message: items.isEmpty
                        ? 'Save regular buyers to track their purchases.'
                        : null,
                  )
                else
                  for (final customer in filtered) ...[
                    ContactCard(
                      name: customer.fullName,
                      color: AppColors.emeraldDark,
                      subtitle: [
                        customer.phone,
                        customer.email,
                      ].whereType<String>().join(' · '),
                      onTap: () => context.push(Routes.customer(customer.id)),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}
