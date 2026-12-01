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
import '../../../../core/widgets/state_views.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../products/presentation/widgets/product_widgets.dart';
import '../../../sales/presentation/providers/sales_providers.dart';
import '../../../sales/presentation/widgets/sale_widgets.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../providers/dashboard_providers.dart';
import '../widgets/weekly_sales_chart.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref
      ..invalidate(lowStockProductsProvider)
      ..invalidate(recentSalesProvider);
    ref.invalidate(dashboardSummaryProvider);
    await ref.read(dashboardSummaryProvider.future);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(dashboardSummaryProvider);
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pagePadding,
              AppSpacing.md,
              AppSpacing.pagePadding,
              AppSpacing.xxxl,
            ),
            children: [
              _Header(onRefresh: () => _refresh(ref)),
              const SizedBox(height: AppSpacing.xl),
              summary.when(
                skipLoadingOnRefresh: true,
                loading: () =>
                    const SizedBox(height: 320, child: LoadingView()),
                error: (error, _) => ErrorView(
                  error: error,
                  onRetry: () => ref.invalidate(dashboardSummaryProvider),
                ),
                data: (data) => _SummarySection(summary: data),
              ),
              const SizedBox(height: AppSpacing.xxl),
              const _QuickActions(),
              const SizedBox(height: AppSpacing.xxl),
              const _LowStockSection(),
              const SizedBox(height: AppSpacing.xxl),
              const _RecentSalesSection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.onRefresh});

  final VoidCallback onRefresh;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final business = ref.watch(currentBusinessProvider).value;
    final profile = ref.watch(currentProfileProvider).value;
    final firstName = profile?.fullName.split(' ').first ?? '';
    final name = business?.name ?? 'StockPilot';
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.emeraldGradient,
          ),
          alignment: Alignment.center,
          child: Text(
            name.initials,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_greeting()}${firstName.isEmpty ? '' : ', $firstName'}'
                    .toUpperCase(),
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.8,
                ),
              ),
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
        Material(
          color: AppColors.surface,
          shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
          child: IconButton(
            tooltip: 'Refresh',
            icon: const Icon(
              Icons.refresh_rounded,
              color: AppColors.emeraldDark,
            ),
            onPressed: onRefresh,
          ),
        ),
      ],
    );
  }
}

class _SummarySection extends ConsumerWidget {
  const _SummarySection({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyCodeProvider);
    String money(int value) =>
        CurrencyFormatter.format(value, currencyCode: currency);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _TodayCard(summary: summary, currency: currency),
        const SizedBox(height: AppSpacing.lg),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                icon: Icons.account_balance_wallet_outlined,
                label: 'Total revenue',
                value: money(summary.totalRevenue),
                caption: '${summary.totalSalesCount} sales',
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _MetricTile(
                icon: Icons.warehouse_outlined,
                label: 'Inventory value',
                value: money(summary.inventoryValue),
                caption: 'At cost price',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _MetricTile(
                icon: Icons.inventory_2_outlined,
                label: 'Total products',
                value: '${summary.totalProducts}',
                caption: 'Active catalogue',
                onTap: () => context.go(Routes.products),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _MetricTile(
                icon: Icons.warning_amber_rounded,
                label: 'Low stock',
                value: '${summary.attentionCount}',
                caption: '${summary.outOfStockCount} out of stock',
                tone: summary.attentionCount > 0 ? AppColors.warning : null,
                onTap: () => context.go(Routes.inventory),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        AppCard(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconBadge(icon: Icons.bar_chart_rounded, size: 36),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'Last 7 days',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    money(summary.weekTotal),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              WeeklySalesChart(
                days: summary.dailySales,
                currencyCode: currency,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.summary, required this.currency});

  final DashboardSummary summary;
  final String currency;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: AppColors.navyGradient,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -50,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.emerald.withValues(alpha: 0.25),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xxl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.today_rounded, color: Colors.white, size: 14),
                      SizedBox(width: 6),
                      Text(
                        "Today's sales",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    CurrencyFormatter.format(
                      summary.todaySalesTotal,
                      currencyCode: currency,
                    ),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${summary.todaySalesCount} ${summary.todaySalesCount == 1 ? 'transaction' : 'transactions'} so far today',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.caption,
    this.tone,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final Color? tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = tone ?? AppColors.emeraldDark;
    final textTheme = Theme.of(context).textTheme;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBadge(
            icon: icon,
            size: 36,
            foreground: color,
            background: color.withValues(alpha: 0.1),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(label, style: textTheme.bodySmall),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: textTheme.titleLarge),
          ),
          Text(caption, style: textTheme.bodySmall?.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Quick actions'),
        Row(
          children: [
            _QuickAction(
              icon: Icons.point_of_sale_rounded,
              label: 'New sale',
              onTap: () => context.go(Routes.sell),
            ),
            _QuickAction(
              icon: Icons.add_box_outlined,
              label: 'Add product',
              onTap: () => context.push(Routes.productNew),
            ),
            _QuickAction(
              icon: Icons.move_to_inbox_outlined,
              label: 'Stock in',
              onTap: () => context.go(Routes.inventory),
            ),
            _QuickAction(
              icon: Icons.person_add_alt_outlined,
              label: 'Customer',
              onTap: () => context.push(Routes.customerNew),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: AppColors.border),
                ),
                child: Icon(icon, color: AppColors.navy),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LowStockSection extends ConsumerWidget {
  const _LowStockSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(lowStockProductsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Low stock',
          actionLabel: 'View all',
          onAction: () => context.go(Routes.inventory),
        ),
        products.when(
          skipLoadingOnRefresh: true,
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: LoadingView(),
          ),
          error: (error, _) => ErrorView(
            error: error,
            onRetry: () => ref.invalidate(lowStockProductsProvider),
          ),
          data: (items) => items.isEmpty
              ? const AppCard(
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.emerald,
                      ),
                      SizedBox(width: AppSpacing.md),
                      Expanded(child: Text('All products are well stocked.')),
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (final product in items) ...[
                      ProductCard(
                        product: product,
                        onTap: () => context.push(Routes.product(product.id)),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

class _RecentSalesSection extends ConsumerWidget {
  const _RecentSalesSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sales = ref.watch(recentSalesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Recent transactions',
          actionLabel: 'View all',
          onAction: () => context.push(Routes.sales),
        ),
        sales.when(
          skipLoadingOnRefresh: true,
          loading: () => const Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: LoadingView(),
          ),
          error: (error, _) => ErrorView(
            error: error,
            onRetry: () => ref.invalidate(recentSalesProvider),
          ),
          data: (items) => items.isEmpty
              ? const AppCard(child: Text('No sales recorded yet.'))
              : AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        if (i > 0)
                          const Divider(
                            indent: AppSpacing.lg,
                            endIndent: AppSpacing.lg,
                          ),
                        SaleTile(
                          sale: items[i],
                          onTap: () => context.push(Routes.sale(items[i].id)),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}
