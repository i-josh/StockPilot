import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/routes.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../../../core/widgets/contact_widgets.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/supplier.dart';
import '../providers/supplier_providers.dart';

class SuppliersScreen extends ConsumerStatefulWidget {
  const SuppliersScreen({super.key});

  @override
  ConsumerState<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends ConsumerState<SuppliersScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final suppliers = ref.watch(suppliersProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Suppliers')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.supplierNew),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add supplier'),
      ),
      body: AsyncValueView(
        value: suppliers,
        onRetry: () => ref.invalidate(suppliersProvider),
        data: (items) {
          final filtered = items.search(_query);
          return RefreshIndicator(
            onRefresh: () => ref.refresh(suppliersProvider.future),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pagePadding,
                AppSpacing.sm,
                AppSpacing.pagePadding,
                96,
              ),
              children: [
                SearchField(
                  hint: 'Search suppliers',
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(title: 'Suppliers', count: filtered.length),
                if (filtered.isEmpty)
                  EmptyView(
                    icon: Icons.local_shipping_outlined,
                    title: items.isEmpty ? 'No suppliers yet' : 'No matches',
                    message: items.isEmpty
                        ? 'Add the businesses you buy stock from.'
                        : null,
                  )
                else
                  for (final supplier in filtered) ...[
                    ContactCard(
                      name: supplier.name,
                      subtitle: [
                        supplier.contactPerson,
                        supplier.phone,
                      ].whereType<String>().join(' · '),
                      onTap: () => context.push(Routes.supplier(supplier.id)),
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
