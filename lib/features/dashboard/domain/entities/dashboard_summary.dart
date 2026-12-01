import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../core/utils/money.dart';

part 'dashboard_summary.freezed.dart';
part 'dashboard_summary.g.dart';

@freezed
abstract class DailySales with _$DailySales {
  const factory DailySales({
    required DateTime day,
    @MoneyConverter() required int total,
  }) = _DailySales;

  factory DailySales.fromJson(Map<String, dynamic> json) =>
      _$DailySalesFromJson(json);
}

/// Aggregates computed by the `dashboard_summary` database function.
@freezed
abstract class DashboardSummary with _$DashboardSummary {
  const DashboardSummary._();

  const factory DashboardSummary({
    @MoneyConverter() required int todaySalesTotal,
    required int todaySalesCount,
    @MoneyConverter() required int totalRevenue,
    required int totalSalesCount,
    required int totalProducts,
    @MoneyConverter() required int inventoryValue,
    required int lowStockCount,
    required int outOfStockCount,
    @Default(<DailySales>[]) List<DailySales> dailySales,
  }) = _DashboardSummary;

  factory DashboardSummary.fromJson(Map<String, dynamic> json) =>
      _$DashboardSummaryFromJson(json);

  int get weekTotal => dailySales.fold(0, (sum, day) => sum + day.total);

  int get attentionCount => lowStockCount + outOfStockCount;
}
