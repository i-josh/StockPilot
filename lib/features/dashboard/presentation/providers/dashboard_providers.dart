import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers.dart';
import '../../../authentication/presentation/providers/session_providers.dart';
import '../../../products/domain/entities/product.dart';
import '../../data/repositories/supabase_dashboard_repository.dart';
import '../../domain/entities/dashboard_summary.dart';
import '../../domain/repositories/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => SupabaseDashboardRepository(ref.watch(supabaseClientProvider)),
);

final dashboardSummaryProvider = FutureProvider.autoDispose<DashboardSummary>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .getSummary(ref.watch(businessIdProvider)),
);

final lowStockProductsProvider = FutureProvider.autoDispose<List<Product>>(
  (ref) => ref
      .watch(dashboardRepositoryProvider)
      .getLowStockProducts(ref.watch(businessIdProvider)),
);
